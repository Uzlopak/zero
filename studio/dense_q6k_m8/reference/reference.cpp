// What `dense_q6k_m8` computes: y[t][r] = sum over i < k of w[r][i] * x[t][i] for each token t < m and row r < n, stored
// as y[t * n + r]. A Q6_K row is k/256 blocks of 212 bytes: 128 bytes of low nibbles, 64 bytes of top bit pairs, 16 int8
// scales, d (half) and 2 bytes of padding. Value e of quarter p (32 values) of half h in a block has q = nibble | top << 4,
// with nibble = low (p = 0, 1) or high (p = 2, 3) half of byte 64h + 32(p % 2) + e, and top = bits 2p, 2p + 1 of byte
// 128 + 32h + e; w = d * scale[8h + 2p + e / 16] * (q - 32). The sum follows the shipped asm for every token alike: lane l of
// eight takes positions e = 4l..4l+3 of each quarter, its dot is a product of the last value then fused multiply-adds of
// the earlier ones, and each quarter's dot is multiplied by its scale and added with a fused multiply-add, quarter after
// quarter, half after half, block after block. sub_group_reduce_add halves the lanes: a_i = l_i + l_(i+4), then
// (a0 + a2) + (a1 + a3). Output bytes past m * n stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=212;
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

// The signed 6-bit value (q - 32) at position e of quarter p in half h of a block.
float weight(const unsigned char* blk, unsigned h, unsigned p, unsigned e) {
  const unsigned byte=blk[64*h+32*(p&1)+e];
  const unsigned nibble=p<2 ? byte&15u : byte>>4;
  const unsigned top=(blk[128+32*h+e]>>(2*p))&3u;
  return float(int(nibble|(top<<4))-32);
}
}

Result<std::vector<char>> studio_reference_dense_q6k_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1 || spec.outputs[0]!=args[2])
    return failure("studio: dense_q6k_m8 takes x, weights, y, k, n, m, best and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q6k_m8 needs x and weights as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[5],"m"));
  if (!k || k%256 || !n || spec.elements!=n || !m || m>kTokens)
    return failure("studio: dense_q6k_m8 needs k a multiple of 256, elements = n and 1 <= m <= 8");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(m)*n*4 || x->second.size()<size_t(m)*k*4 || w->second.size()<size_t(n)*blocks*kBlock)
    return failure("studio: dense_q6k_m8 buffers are too small for k, n and m");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float lanes[kTokens][8]={};
    for (uint32_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*blocks+b)*kBlock;
      const float d=half_at(blk+208);
      for (uint32_t l=0;l<8;++l) {
        for (unsigned h=0;h<2;++h) {
          for (unsigned p=0;p<4;++p) {
            const float scale=d*float(static_cast<signed char>(blk[192+8*h+2*p+l/4]));
            const float c[4]={weight(blk,h,p,4*l),weight(blk,h,p,4*l+1),weight(blk,h,p,4*l+2),weight(blk,h,p,4*l+3)};
            for (uint32_t t=0;t<m;++t) {
              const char* xs=x->second.data()+(size_t(t)*k+size_t(b)*256+32*(4*h+p)+4*l)*4;
              float dot=c[3]*float_at(xs+12);
              for (uint32_t e=3;e-->0;) dot=std::fma(c[e],float_at(xs+4*e),dot);
              lanes[t][l]=std::fma(dot,scale,lanes[t][l]);
            }
          }
        }
      }
    }
    for (uint32_t t=0;t<m;++t) {
      float* a=lanes[t];
      for (uint32_t i=0;i<4;++i) a[i]+=a[i+4];
      const float total=(a[0]+a[2])+(a[1]+a[3]);
      std::memcpy(out.data()+(size_t(t)*n+r)*4,&total,4);
    }
  }
  return out;
}
}
