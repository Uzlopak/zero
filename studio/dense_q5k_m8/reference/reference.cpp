// What `dense_q5k_m8` computes: for each token t < m, y[t][r] = sum over i < k of w[r][i] * x[t][i] for rows r < split,
// and z[t][r - split] for the rows from split to n. A Q5_K row is k/256 blocks of 176 bytes: d and dmin (half), 12 bytes
// of 6-bit scales and minimums, 32 bytes of fifth bits, 128 bytes of nibbles. Value i of sub-block j (32 values) is
// w = d * scale_j * q - dmin * min_j with q = nibble + 16 * fifth bit. The sum follows the shipped asm: each lane of
// eight takes each sub-block's four values from the last to the first (a product, then three fused multiply-adds)
// and adds that dot to its sum, sub-block after sub-block. sub_group_reduce_add halves the lanes: a_i = l_i + l_(i+4),
// then (a0 + a2) + (a1 + a3). Bit 31 of m shares the first half of the blocks among all tokens: token t > 0 uses
// token 0's activations there. Output bytes past what the kernel writes stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr size_t kBlock=176;
constexpr uint32_t kTokens=8;

float half_at(const unsigned char* p) {
  uint16_t bits;
  std::memcpy(&bits,p,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

float float_at(const char* p) {
  float v;
  std::memcpy(&v,p,4);
  return v;
}

// The 6-bit scale and minimum of sub-block j from the 12 packed bytes.
void scale_min(const unsigned char* s, unsigned j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
  } else {
    scale=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    minimum=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
}

size_t buffer_bytes(const StudioCase& spec, const std::string& name) {
  for (const auto& buffer:spec.buffers) if (buffer.name==name) return buffer.bytes;
  return 0;
}
}

Result<std::vector<char>> studio_reference_dense_q5k_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.size()!=2 || spec.outputs[0]!=args[2] || spec.outputs[1]!=args[3])
    return failure("studio: dense_q5k_m8 takes x, weights, y, z, k, n, split, m and outputs y, z");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q5k_m8 needs x and weights as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(split,parse_number<uint32_t>(args[6],"split"));
  ZERO_ASSIGN(mflags,parse_number<uint32_t>(args[7],"m"));
  const bool shared=mflags>>31;
  const uint32_t m=mflags&0x7fffffffu;
  if (!k || k%256 || !n || split>n || spec.elements!=n || !m || m>kTokens)
    return failure("studio: dense_q5k_m8 needs k a multiple of 256, elements = n, split <= n and 1 <= m <= 8");
  const size_t blocks=k/256;
  const size_t shared_blocks=shared ? blocks/2 : 0;
  const size_t y_size=buffer_bytes(spec,args[2]), z_size=buffer_bytes(spec,args[3]);
  if (y_size<size_t(m)*split*4 || z_size<size_t(m)*(n-split)*4)
    return failure("studio: dense_q5k_m8 output buffers are too small for m, n and split");
  if (x->second.size()<size_t(m)*k*4 || w->second.size()<size_t(n)*blocks*kBlock)
    return failure("studio: dense_q5k_m8 input buffers are too small for m, k and n");
  std::vector<char> y(y_size,0), z(z_size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float lanes[kTokens][8]={};
    for (size_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*blocks+b)*kBlock;
      const float d=half_at(blk), dmin=half_at(blk+2);
      for (uint32_t l=0;l<8;++l) {
        for (uint32_t j=0;j<8;++j) {
          uint32_t scale, minimum;
          scale_min(blk+4,j,scale,minimum);
          const float ds=d*float(scale), dm=dmin*float(minimum);
          float value[4];
          for (uint32_t i=0;i<4;++i) {
            const uint32_t idx=4*l+i;
            const unsigned byte=blk[48+32*(j/2)+idx];
            const unsigned nibble=(j&1)?byte>>4:byte&15u;
            const unsigned q=nibble|(((blk[16+idx]>>j)&1u)<<4);
            value[i]=std::fma(float(q),ds,-dm);
          }
          for (uint32_t t=0;t<m;++t) {
            const size_t xt=(shared && b<shared_blocks) ? 0 : t;
            const char* xs=x->second.data()+(xt*k+b*256+j*32)*4;
            float dot=0.f;
            for (uint32_t i=4;i-->0;) {
              const float xv=float_at(xs+(4*l+i)*4);
              dot=i==3 ? value[i]*xv : std::fma(value[i],xv,dot);
            }
            lanes[t][l]+=dot;
          }
        }
      }
    }
    for (uint32_t t=0;t<m;++t) {
      float* a=lanes[t];
      for (uint32_t i=0;i<4;++i) a[i]+=a[i+4];
      const float total=(a[0]+a[2])+(a[1]+a[3]);
      if (r<split) std::memcpy(y.data()+(size_t(t)*split+r)*4,&total,4);
      else std::memcpy(z.data()+(size_t(t)*(n-split)+(r-split))*4,&total,4);
    }
  }
  std::vector<char> out;
  out.reserve(y_size+z_size);
  out.insert(out.end(),y.begin(),y.end());
  out.insert(out.end(),z.begin(),z.end());
  return out;
}
}
