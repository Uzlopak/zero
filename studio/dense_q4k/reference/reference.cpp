// What `dense_q4k` computes: y[r] = sum over i < k of w[r][i] * x[i] for r < n, with w a Q4_K matrix. A block is 256
// weights in 144 bytes: d and dmin (FP16), 12 bytes of 6-bit scales and mins, 128 bytes of 4-bit quants. Sub-block j
// (0..7) has scale sc and minimum m (Q4_K's packing), and its weight e (0..31) is d * sc * q - dmin * m, where q is the
// low nibble of byte 32(j / 2) + e for even j and the high nibble for odd j.
// The sum follows the shipped kernel: lane l of 16 takes words l and l + 16 of each block (word w holds quant bytes
// 4w..4w+3), in four pieces per block (even then odd sub-block, for word l and then l + 16). A piece's weights are
// fused multiply-adds of quant * (d * sc) - dmin * m, its dot with x is a product of the last element then fused
// multiply-adds of the earlier ones, and the lane adds each dot to its sum. sub_group_reduce_add halves the lanes:
// a_i = s_i + s_(i+8), then b_i = a_i + a_(i+4), then (b0 + b2) + (b1 + b3). y beyond n stays zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=144;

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

// Q4_K's 6-bit scale and minimum of sub-block j, from the 12 packed bytes q.
void scale_min(const unsigned char* q, unsigned j, unsigned& scale, unsigned& minimum) {
  if (j<4) {
    scale=q[j]&63u;
    minimum=q[j+4]&63u;
  } else {
    scale=(q[j+4]&15u)|((q[j-4]>>6)<<4);
    minimum=(q[j+4]>>4)|((q[j]>>6)<<4);
  }
}
}

Result<std::vector<char>> studio_reference_dense_q4k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: dense_q4k takes x, weights, y, k, n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q4k needs x and weights as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_q4k needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256, row_bytes=blocks*kBlock;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*row_bytes)
    return failure("studio: dense_q4k buffers are too small for k and n");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  const char* xs=x->second.data();
  for (uint32_t r=0;r<n;++r) {
    float lanes[16]={};
    for (uint32_t b=0;b<blocks;++b) {
      const unsigned char* blk=weights+size_t(r)*row_bytes+size_t(b)*kBlock;
      const float d=half_at(blk), dmin=half_at(blk+2);
      for (unsigned lane=0;lane<16;++lane)
        for (unsigned half=0;half<2;++half) {
          const unsigned word=lane+16*half;
          for (unsigned odd=0;odd<2;++odd) {
            const unsigned j=2*(word/8)+odd;
            unsigned sc, mn;
            scale_min(blk+4,j,sc,mn);
            const float ds=d*float(sc), dm=dmin*float(mn);
            const size_t xat=size_t(b)*256+size_t(j)*32+4*(word%8);
            float v[4], xv[4];
            for (unsigned i=0;i<4;++i) {
              const unsigned byte=blk[16+4*word+i];
              const unsigned q=odd ? byte>>4 : byte&15u;
              v[i]=std::fma(float(q),ds,-dm);
              xv[i]=float_at(xs+(xat+i)*4);
            }
            float dot=v[3]*xv[3];
            dot=std::fma(v[2],xv[2],dot);
            dot=std::fma(v[1],xv[1],dot);
            dot=std::fma(v[0],xv[0],dot);
            lanes[lane]+=dot;
          }
        }
    }
    float a[8], c[4];
    for (unsigned i=0;i<8;++i) a[i]=lanes[i]+lanes[i+8];
    for (unsigned i=0;i<4;++i) c[i]=a[i]+a[i+4];
    const float total=(c[0]+c[2])+(c[1]+c[3]);
    std::memcpy(out.data()+size_t(r)*4,&total,4);
  }
  return out;
}
}
