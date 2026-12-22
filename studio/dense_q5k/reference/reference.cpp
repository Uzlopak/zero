// What `dense_q5k` computes: y[r] = sum over i < k of w[r][i] * x[i] for r < n. A Q5_K row is k/256 blocks of 176 bytes:
// d and dmin (half), 12 bytes of 6-bit scales and minimums, 32 bytes of fifth bits, 128 bytes of nibbles. Value i of
// sub-block j (32 values) is w = d * scale_j * q - dmin * min_j with q = nibble + 16 * fifth bit. The sum follows the
// shipped asm: lane l of eight takes each sub-block's four values from the last to the first (a product, then three
// fused multiply-adds) and adds that dot to its sum, sub-block after sub-block. sub_group_reduce_add halves the lanes:
// a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
// y beyond n stays zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=176;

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
}

Result<std::vector<char>> studio_reference_dense_q5k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: dense_q5k takes x, weights, y, k, n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q5k needs x and weights as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_q5k needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*blocks*kBlock)
    return failure("studio: dense_q5k buffers are too small for k and n");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float lanes[8]={};
    for (uint32_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*blocks+b)*kBlock;
      const float d=half_at(blk), dmin=half_at(blk+2);
      for (uint32_t l=0;l<8;++l) {
        for (uint32_t j=0;j<8;++j) {
          uint32_t scale, minimum;
          scale_min(blk+4,j,scale,minimum);
          const float ds=d*float(scale), dm=dmin*float(minimum);
          float dot=0.f;
          for (uint32_t t=4;t-->0;) {
            const uint32_t idx=4*l+t;
            const unsigned byte=blk[48+32*(j/2)+idx];
            const unsigned nibble=(j&1)?byte>>4:byte&15u;
            const unsigned q=nibble|(((blk[16+idx]>>j)&1u)<<4);
            const float xv=float_at(x->second.data()+(size_t(b)*256+j*32+idx)*4);
            const float value=std::fma(float(q),ds,-dm);
            dot=t==3 ? value*xv : std::fma(value,xv,dot);
          }
          lanes[l]+=dot;
        }
      }
    }
    for (uint32_t i=0;i<4;++i) lanes[i]+=lanes[i+4];
    const float total=(lanes[0]+lanes[2])+(lanes[1]+lanes[3]);
    std::memcpy(out.data()+size_t(r)*4,&total,4);
  }
  return out;
}
}
