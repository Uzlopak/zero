#include "layers/dense.hpp"
#include "format/gguf_decode.hpp"

#include <algorithm>
#include <cstring>
#include <immintrin.h>

namespace zero {
namespace {
// Each dense kernel, with the rows of one workgroup: one subgroup per row, sixteen of 8 for dense_q5k and
// dense_q6k, eight of 16 for the others.
struct DenseKernel { GgufType type; const char* name; uint32_t rows; };
constexpr DenseKernel dense_kernels[]={{GgufType::IQ4_XS,"dense_iq4xs",8},{GgufType::Q4_K,"dense_q4k",8},
    {GgufType::Q5_K,"dense_q5k",16},{GgufType::Q6_K,"dense_q6k",16}};
// The word transposes below are AVX2.
[[nodiscard]] Status need_avx2() {
  if (!__builtin_cpu_supports("avx2")) return failure("Qwen4: this CPU has no AVX2",ErrorCode::unsupported);
  return {};
}
// Four 8x8 transposes. Each panel contains eight words per row, stored at
// panel + 32*word + 4*lane so a SIMD8 block read gets one word from each row.
template<bool pair_indices=false>
__attribute__((target("avx2"))) void interleave_words(const uint8_t* rows, size_t stride, uint8_t* to,
                                                      size_t panel_stride=256) {
  for (size_t k=0;k<4;++k) {
    __m256i r[8], p[8], q[8];
    for (size_t lane=0;lane<8;++lane) {
      r[lane]=_mm256_loadu_si256(reinterpret_cast<const __m256i*>(rows+lane*stride+32*k));
      if constexpr (pair_indices) {
        // Swap the middle nibbles of each u16. Each byte now indexes two adjacent channels.
        const auto v=r[lane];
        const auto swap=_mm256_and_si256(_mm256_xor_si256(v,_mm256_srli_epi16(v,4)),_mm256_set1_epi16(0xf0));
        r[lane]=_mm256_xor_si256(v,_mm256_or_si256(swap,_mm256_slli_epi16(swap,4)));
      }
    }
    for (size_t i=0;i<8;i+=2) {
      p[i]=_mm256_unpacklo_epi32(r[i],r[i+1]);
      p[i+1]=_mm256_unpackhi_epi32(r[i],r[i+1]);
    }
    for (size_t i=0;i<8;i+=4)
      for (size_t j=0;j<2;++j) {
        q[i+2*j]=_mm256_unpacklo_epi64(p[i+j],p[i+j+2]);
        q[i+2*j+1]=_mm256_unpackhi_epi64(p[i+j],p[i+j+2]);
      }
    for (size_t w=0;w<4;++w) {
      auto* out=reinterpret_cast<__m256i*>(to+panel_stride*k+32*w);
      _mm256_storeu_si256(out,_mm256_permute2x128_si256(q[w],q[w+4],0x20));
      _mm256_storeu_si256(out+4,_mm256_permute2x128_si256(q[w],q[w+4],0x31));
    }
  }
}
// The layouts move bytes between rows and lanes, so no byte may be both read and written.
bool overlaps(std::span<const uint8_t> a, std::span<const uint8_t> b) {
  const auto from=reinterpret_cast<uintptr_t>(a.data()), to=reinterpret_cast<uintptr_t>(b.data());
  return !a.empty() && !b.empty() && from<to+b.size() && to<from+a.size();
}
// rows * blocks * block_bytes bytes in and out, apart; divided, so no row count wraps into a match.
bool interleave_shape(std::span<const uint8_t> raw, size_t rows, size_t width, size_t block_bytes,
                      std::span<const uint8_t> out) {
  const size_t row_bytes=width/256*block_bytes;
  return rows && !(rows%8) && row_bytes && !(width%256) && !(raw.size()%row_bytes) && raw.size()/row_bytes==rows &&
         out.size()==raw.size() && !overlaps(raw,out);
}
}
Result<size_t> qwen4_ze_block_bytes(GgufType type) {
  if (type!=GgufType::IQ4_XS && type!=GgufType::Q4_K && type!=GgufType::Q5_K && type!=GgufType::Q6_K)
    return failure("Qwen4: no Level Zero kernel for this format",ErrorCode::unsupported);
  ZERO_ASSIGN(bytes,gguf_row_bytes(type,256));
  return (bytes+3)/4*4;
}

Status qwen4_ze_pack(GgufType type, std::span<const uint8_t> raw, std::span<uint8_t> packed) {
  ZERO_ASSIGN(to,qwen4_ze_block_bytes(type));
  ZERO_ASSIGN(from,gguf_row_bytes(type,256));
  if (raw.empty() || raw.size()%from || packed.size()!=raw.size()/from*to || overlaps(raw,packed))
    return failure("Qwen4: packed weight size mismatch or shared buffer");
  for (size_t block=0;block<raw.size()/from;++block) {
    std::memcpy(packed.data()+block*to,raw.data()+block*from,from);
    std::memset(packed.data()+block*to+from,0,to-from);
  }
  return {};
}

Status qwen4_ze_interleave_q4k(std::span<const uint8_t> raw, size_t rows, size_t width, std::span<uint8_t> out) {
  const size_t blocks=width/256;
  ZERO_ASSIGN(block,gguf_row_bytes(GgufType::Q4_K,256));
  if (!interleave_shape(raw,rows,width,block,out)) return failure("Qwen4: unsupported Q4_K interleave shape");
  ZERO_CHECK(need_avx2());
  for (size_t group=0;group<rows/8;++group)
    for (size_t b=0;b<blocks;++b) {
      uint8_t* to=out.data()+(group*blocks+b)*8*block;
      for (size_t lane=0;lane<8;++lane) {
        const uint8_t* from=raw.data()+((group*8+lane)*blocks+b)*block;
        std::memcpy(to+2*lane,from,2);          // d
        std::memcpy(to+16+2*lane,from+2,2);     // dmin
        for (size_t w=0;w<3;++w) std::memcpy(to+32+32*w+4*lane,from+4+4*w,4);
      }
      interleave_words(raw.data()+(group*8*blocks+b)*block+16,blocks*block,to+128);
    }
  return {};
}

Status qwen4_ze_interleave_q5k(std::span<const uint8_t> raw, size_t rows, size_t width, std::span<uint8_t> out) {
  const size_t blocks=width/256;
  ZERO_ASSIGN(block,gguf_row_bytes(GgufType::Q5_K,256));
  if (!interleave_shape(raw,rows,width,block,out)) return failure("Qwen4: unsupported Q5_K interleave shape");
  for (size_t row=0;row<rows;++row)
    for (size_t b=0;b<blocks;++b) {
      const size_t lane=row%8;
      const uint8_t* from=raw.data()+(row*blocks+b)*block;
      uint8_t* to=out.data()+(row/8*blocks+b)*8*block;
      std::memcpy(to+16*lane,from,16);
      std::memcpy(to+128+32*lane,from+16,32);
      for (size_t piece=0;piece<4;++piece) std::memcpy(to+384+256*piece+32*lane,from+48+32*piece,32);
    }
  return {};
}

Status qwen4_ze_interleave_iq4xs(std::span<const uint8_t> raw, size_t rows, size_t width, std::span<uint8_t> out) {
  if (out.size()!=raw.size()) return failure("Qwen4: IQ4_XS size mismatch");
  return qwen4_ze_iq4xs_slice(raw,rows,width,0,out);
}

Status qwen4_ze_iq4xs_slice(std::span<const uint8_t> raw, size_t rows, size_t width,
                           size_t offset, std::span<uint8_t> out) {
  const size_t blocks=width/256;
  ZERO_ASSIGN(block,gguf_row_bytes(GgufType::IQ4_XS,256));
  if (!rows || rows%8 || !blocks || width%256 || raw.size()%rows || raw.size()/rows!=blocks*block ||
      offset%1088 || out.empty() || out.size()%1088 || offset>raw.size() || out.size()>raw.size()-offset ||
      overlaps(raw,out)) return failure("Qwen4: unsupported IQ4_XS interleave slice");
  ZERO_CHECK(need_avx2());
  while (!out.empty()) {
    const size_t index=offset/1088, strip=index/(4*blocks)*4;
    const size_t groups=std::min(size_t(4),rows/8-strip), local=index-strip*blocks;
    const size_t b=local/groups, skip=local%groups*1088;
    const size_t count=std::min(out.size(),groups*1088-skip);
    // A small staging slot can cut through a block. Only its boundary needs a temporary.
    uint8_t partial[4352];
    auto* dst=count==groups*1088?out.data():partial;
    for (size_t h=0;h<groups;++h) {
      const size_t group=strip+h;
      uint8_t* to=dst+64*h;
      for (size_t lane=0;lane<8;++lane) {
        const uint8_t* from=raw.data()+((group*8+lane)*blocks+b)*block;
        std::memcpy(to+2*lane,from,2);        // d
        std::memcpy(to+16+2*lane,from+2,2);   // high scale bits
        std::memcpy(to+32+4*lane,from+4,4);   // low scale nibbles
      }
      interleave_words<true>(raw.data()+(group*8*blocks+b)*block+8,blocks*block,dst+64*groups+256*h,256*groups);
    }
    if (dst==partial) std::memcpy(out.data(),partial+skip,count);
    offset+=count;
    out=out.subspan(count);
  }
  return {};
}

Result<const char*> qwen4_ze_kernel(GgufType type) {
  for (const auto& dense:dense_kernels)
    if (dense.type==type) return dense.name;
  return failure("Qwen4: no Level Zero kernel for this format",ErrorCode::unsupported);
}

Status qwen4_ze_dense(ZeBatch& batch, const ZeKernel& kernel, const ZeArg& x, const ZeArg& weights, const ZeArg& y,
                      uint32_t k, uint32_t n) {
  if (!k || k%256 || !n) return failure("Qwen4: matrix width must be a multiple of 256");
  const std::string& name=kernel.info().name;
  for (const auto& dense:dense_kernels)
    if (name==dense.name)
      return batch.add(name,kernel,{(n-1)/dense.rows+1,1,1},{128,1,1},{x,weights,y,ZeArg::u32(k),ZeArg::u32(n)});
  return failure("Qwen4: "+name+" is not a dense kernel");
}
}
