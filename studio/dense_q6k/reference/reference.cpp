// What `dense_q6k` computes: y[r] = sum over i < k of w[r][i] * x[i] for r < n. A Q6_K row is k/256 blocks of 212 bytes
// (210 in GGUF, padded): 128 bytes of low nibbles, 64 bytes of top bit pairs, 16 int8 scales, d (half) and 2 bytes of
// padding. Value i = 128h + 32p + e of a block (half h, quarter p, position e) has q = 6-bit value
// (nibble | top two bits << 4), nibble = low (p = 0, 1) or high (p = 2, 3) half of byte 64h + 32(p % 2) + e, top bits
// = bits 2p, 2p + 1 of byte 128 + 32h + e, and w = d * scale[i / 16] * (q - 32).
// The sum follows the shipped kernel: lane l of eight takes positions e = 4l..4l+3 of each quarter, its dot is a product
// of the last value then fused multiply-adds of the earlier ones, and each quarter's dot is multiplied by its scale
// and added with a fused multiply-add, quarter after quarter and block after block. sub_group_reduce_add halves the
// lanes: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
// y beyond n stays zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=212;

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

// The 6-bit value of position (h, p, e) of a block.
int quantized(const unsigned char* blk, unsigned h, unsigned p, unsigned e) {
  const unsigned byte=blk[64*h+32*(p&1)+e];
  const unsigned nibble=p<2 ? byte&15u : byte>>4;
  const unsigned top=(blk[128+32*h+e]>>(2*p))&3u;
  return int(nibble|(top<<4));
}
}

Result<std::vector<char>> studio_reference_dense_q6k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: dense_q6k takes x, weights, y, k, n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q6k needs x and weights as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_q6k needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*blocks*kBlock)
    return failure("studio: dense_q6k buffers are too small for k and n");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float lanes[8]={};
    for (uint32_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*blocks+b)*kBlock;
      const float d=half_at(blk+208);
      for (uint32_t l=0;l<8;++l) {
        for (unsigned h=0;h<2;++h) {
          for (unsigned p=0;p<4;++p) {
            const float scale=d*float(static_cast<signed char>(blk[192+8*h+2*p+l/4]));
            const unsigned quarter=4*h+p;
            float dot=0.f;
            for (uint32_t t=4;t-->0;) {
              const uint32_t e=4*l+t;
              const float c=float(quantized(blk,h,p,e)-32);
              const float xv=float_at(x->second.data()+(size_t(b)*256+32*quarter+e)*4);
              dot=t==3 ? c*xv : std::fma(c,xv,dot);
            }
            lanes[l]=std::fma(dot,scale,lanes[l]);
          }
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
