#include "layers/dense.hpp"
#include "format/qwen4_decode.hpp"

#include <cstring>

namespace zero {
namespace {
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
  ZERO_ASSIGN(bytes,qwen4_row_bytes(type,256));
  return (bytes+3)/4*4;
}

Status qwen4_ze_pack(GgufType type, std::span<const uint8_t> raw, std::span<uint8_t> packed) {
  ZERO_ASSIGN(to,qwen4_ze_block_bytes(type));
  ZERO_ASSIGN(from,qwen4_row_bytes(type,256));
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
  if (!interleave_shape(raw,rows,width,144,out)) return failure("Qwen4: unsupported Q4_K interleave shape");
  for (size_t group=0;group<rows/8;++group)
    for (size_t b=0;b<blocks;++b) {
      uint8_t* to=out.data()+(group*blocks+b)*1152;
      for (size_t lane=0;lane<8;++lane) {
        const uint8_t* from=raw.data()+((group*8+lane)*blocks+b)*144;
        std::memcpy(to+2*lane,from,2);          // d
        std::memcpy(to+16+2*lane,from+2,2);     // dmin
        for (size_t w=0;w<3;++w) std::memcpy(to+32+32*w+4*lane,from+4+4*w,4);
        for (size_t w=0;w<32;++w) std::memcpy(to+128+32*w+4*lane,from+16+4*w,4);
      }
    }
  return {};
}

Status qwen4_ze_interleave_iq4xs(std::span<const uint8_t> raw, size_t rows, size_t width, std::span<uint8_t> out) {
  const size_t blocks=width/256;
  if (!interleave_shape(raw,rows,width,136,out)) return failure("Qwen4: unsupported IQ4_XS interleave shape");
  for (size_t group=0;group<rows/8;++group)
    for (size_t b=0;b<blocks;++b) {
      uint8_t* to=out.data()+(group*blocks+b)*1088;
      for (size_t lane=0;lane<8;++lane) {
        const uint8_t* from=raw.data()+((group*8+lane)*blocks+b)*136;
        std::memcpy(to+2*lane,from,2);        // d
        std::memcpy(to+16+2*lane,from+2,2);   // high scale bits
        std::memcpy(to+32+4*lane,from+4,4);   // low scale nibbles
        for (size_t w=0;w<32;++w) std::memcpy(to+64+32*w+4*lane,from+8+4*w,4);
      }
    }
  return {};
}

Result<const char*> qwen4_ze_kernel(GgufType type) {
  switch (type) {
    case GgufType::IQ4_XS: return "dense_iq4xs";
    case GgufType::Q4_K: return "dense_q4k";
    case GgufType::Q5_K: return "dense_q5k";
    case GgufType::Q6_K: return "dense_q6k";
    default: return failure("Qwen4: no Level Zero kernel for this format",ErrorCode::unsupported);
  }
}

Status qwen4_ze_dense(ZeBatch& batch, const ZeKernel& kernel, const ZeArg& x, const ZeArg& weights, const ZeArg& y,
                      uint32_t k, uint32_t n) {
  if (!k || k%256 || !n) return failure("Qwen4: matrix width must be a multiple of 256");
  // One subgroup per row: sixteen of 8 per workgroup for dense_q5k and dense_q6k, eight of 16 for the others.
  const std::string& name=kernel.info().name;
  const bool wide=name=="dense_q5k" || name=="dense_q6k";
  if (!wide && name!="dense_q4k" && name!="dense_iq4xs") return failure("Qwen4: "+name+" is not a dense kernel");
  const uint32_t rows=wide?16:8;
  return batch.add(name,kernel,{(n+rows-1)/rows,1,1},{128,1,1},{x,weights,y,ZeArg::u32(k),ZeArg::u32(n)});
}
}
