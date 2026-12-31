// What `dense_iq4xs` computes: y[r] = sum over i < k of w[r][i] * x[i] for r < n. An IQ4_XS row is k/256 blocks of
// 136 bytes: an FP16 d, 16 high scale bits, 4 bytes of low scale nibbles and 128 bytes of codebook indices. Sub-block j
// (32 values) has the 6-bit scale ls = low nibble | high pair << 4, and value p of it (p < 16) is
// d * (ls - 32) * codebook[low nibble of qs[16j + p]], value 16 + p is d * (ls - 32) * codebook[high nibble of it].
// The sum follows the shipped asm: lane l of sixteen takes words l and l + 16 of each block, where word w is the
// four index bytes qs[16j + at .. +3] with j = w / 4 and at = 4 * (w % 4). Per word it forms the two dot products
// (low nibbles with x[16j + ...] and high nibbles with the values 16 higher), each as the product of the last component
// then fused multiply-adds of components 2, 1, 0, adds them, and sums fma(step, dot, sum). sub_group_reduce_add halves
// the lanes: a_i = l_i + l_(i+8), then ((a0 + a4) + (a2 + a6)) + ((a1 + a5) + (a3 + a7)).
// y beyond n stays zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=136;
constexpr int8_t kCodebook[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};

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

// u . x with the products taken from the last component back to the first.
float dot4(const float* u, const float* x) {
  float acc=u[3]*x[3];
  acc=std::fma(u[2],x[2],acc);
  acc=std::fma(u[1],x[1],acc);
  return std::fma(u[0],x[0],acc);
}
}

Result<std::vector<char>> studio_reference_dense_iq4xs(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: dense_iq4xs takes x, weights, y, k, n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_iq4xs needs x and weights as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_iq4xs needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*blocks*kBlock)
    return failure("studio: dense_iq4xs buffers are too small for k and n");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float lanes[16]={};
    for (uint32_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*blocks+b)*kBlock;
      const float d=half_at(blk);
      uint16_t high;
      uint32_t low;
      std::memcpy(&high,blk+2,2);
      std::memcpy(&low,blk+4,4);
      for (uint32_t h=0;h<2;++h) {
        for (uint32_t l=0;l<16;++l) {
          const uint32_t word=l+16*h, j=word/4, at=4*(word%4);
          const uint32_t scale=((low>>(4*j))&15u)|(((uint32_t(high)>>(2*j))&3u)<<4);
          const float step=d*float(int(scale)-32);
          const unsigned char* qs=blk+8+16*j;
          const size_t base=size_t(b)*256+size_t(j)*32;
          float u[4], v[4], first[4], second[4];
          for (uint32_t i=0;i<4;++i) {
            const unsigned byte=qs[at+i];
            u[i]=float(kCodebook[byte&15u]);
            v[i]=float(kCodebook[byte>>4]);
            first[i]=float_at(x->second.data()+(base+at+i)*4);
            second[i]=float_at(x->second.data()+(base+16+at+i)*4);
          }
          const float dot=dot4(u,first)+dot4(v,second);
          lanes[l]=std::fma(step,dot,lanes[l]);
        }
      }
    }
    float a[8], bsum[4];
    for (uint32_t i=0;i<8;++i) a[i]=lanes[i]+lanes[i+8];
    for (uint32_t i=0;i<4;++i) bsum[i]=a[i]+a[i+4];
    const float total=(bsum[0]+bsum[2])+(bsum[1]+bsum[3]);
    std::memcpy(out.data()+size_t(r)*4,&total,4);
  }
  return out;
}
}
