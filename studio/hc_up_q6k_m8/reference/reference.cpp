// What `hc_up_q6k_m8` computes for m tokens: gate[t][s][c] is the dot product of token t's first 256 x values
// (rows of xstride floats in x) with Q6_K row s * width + c, and mixed[t][c] = (sum over s of
// residual[t][s][c] * norms[t][s] * w[s][c] / (1 + exp(-gate))) / 4, the sum taken for s = 0 .. 3 in order.
// A Q6_K block is 212 bytes: 128 of low nibbles, 64 of high bit pairs, 16 int8 scales, d (half) at 208. Value
// j * 32 + b of half h (b = 4 * lane + k, lane < 8, k < 4) is the low nibble of byte 64h + 32j + b for j < 2 and the
// high nibble of byte 64h + 32(j - 2) + b for j >= 2; its high bits are bits 2j, 2j+1 of byte 128 + 32h + b.
// The scale is scale[8h + 2j + (lane >= 4)] times d. The sum follows the shipped asm: lane l of eight takes each
// part's four values as a product of component 3 and three fused multiply-adds, then adds fma(dot, scale, sum)
// for parts 0, 2, 1, 3 of half 0 and then of half 1. sub_group_reduce_add halves the lanes: a_i = l_i + l_(i+4),
// then (a0 + a2) + (a1 + a3). The GPU's exp and reciprocal are approximate; this reference uses the exact ones.
// Outputs beyond m * width stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr size_t kBlock=212, kStreams=4, kValues=256;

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

// Row `blk` against token x (256 values), in the order of the subgroup.
float gate(const unsigned char* blk, const char* x) {
  const float d=half_at(blk+208);
  float lanes[8]={};
  for (uint32_t l=0;l<8;++l) {
    for (uint32_t h=0;h<2;++h) {
      for (uint32_t j : {0u,2u,1u,3u}) {
        const float scale=d*float(static_cast<int8_t>(blk[192+8*h+2*j+(l>=4)]));
        float dot=0.f;
        for (uint32_t k=4;k-->0;) {
          const uint32_t b=4*l+k;
          const unsigned byte=j<2 ? blk[64*h+32*j+b] & 15u : blk[64*h+32*(j-2)+b] >> 4;
          const unsigned q=byte|(((blk[128+32*h+b]>>(2*j))&3u)<<4);
          const float v=float(int(q)-32);
          const float xv=float_at(x+(h*128+j*32+b)*4);
          dot=k==3 ? v*xv : std::fma(v,xv,dot);
        }
        lanes[l]=std::fma(dot,scale,lanes[l]);
      }
    }
  }
  for (uint32_t i=0;i<4;++i) lanes[i]+=lanes[i+4];
  return (lanes[0]+lanes[2])+(lanes[1]+lanes[3]);
}
}

Result<std::vector<char>> studio_reference_hc_up_q6k_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: hc_up_q6k_m8 takes x, weights, residual, w, norms, mixed, width, xstride, m and outputs mixed");
  const auto x=inputs.find(args[0]), weights=inputs.find(args[1]), residual=inputs.find(args[2]),
             w=inputs.find(args[3]), norms=inputs.find(args[4]);
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[6],"width"));
  ZERO_ASSIGN(xstride,parse_number<uint32_t>(args[7],"xstride"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[8],"m"));
  if (x==inputs.end() || weights==inputs.end() || residual==inputs.end() || w==inputs.end() || norms==inputs.end())
    return failure("studio: hc_up_q6k_m8 needs x, weights, residual, w and norms as inputs");
  if (!width || width%32 || !m || xstride<kValues || spec.elements!=size_t(m)*width)
    return failure("studio: hc_up_q6k_m8 needs width a multiple of 32, xstride >= 256, and elements = m * width");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t rows=kStreams*size_t(width);
  if (size<size_t(m)*width*4 || x->second.size()<size_t(m)*xstride*4 || weights->second.size()<rows*kBlock ||
      residual->second.size()<size_t(m)*rows*4 || w->second.size()<rows*4 || norms->second.size()<size_t(m)*kStreams*4)
    return failure("studio: hc_up_q6k_m8 buffers are too small for width and m");
  std::vector<char> out(size,0);
  const auto* blocks=reinterpret_cast<const unsigned char*>(weights->second.data());
  for (uint32_t t=0;t<m;++t) {
    const char* xt=x->second.data()+size_t(t)*xstride*4;
    for (uint32_t c=0;c<width;++c) {
      float sum=0.f;
      for (uint32_t s=0;s<kStreams;++s) {
        const size_t r=s*size_t(width)+c;
        const float g=gate(blocks+r*kBlock,xt);
        const float res=float_at(residual->second.data()+(size_t(t)*rows+r)*4);
        const float nrm=float_at(norms->second.data()+(size_t(t)*kStreams+s)*4);
        const float wt=float_at(w->second.data()+r*4);
        sum+=res*nrm*wt/(1.0f+std::exp(-g));
      }
      const float mixed=sum/float(kStreams);
      std::memcpy(out.data()+(size_t(t)*width+c)*4,&mixed,4);
    }
  }
  return out;
}
}
