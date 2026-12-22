// What `hc_up_q6k` computes, for one token. Row s * width + c of the Q6_K matrix (one 256-value block of 212 bytes:
// 128 bytes of low nibbles, 64 of high bit pairs, 16 int8 scales, d as fp16 at byte 208) gives
// gate[s][c] = dot(row, x) with x the 256 floats of `x`. Value v = 128h + 32p + l (half h, part p, l < 32) has
// the low four bits of ql[64h + 32(p mod 2) + l] (the low nibble for p < 2, the high nibble for p >= 2), its
// bits 2p and 2p+1 from qh[128 + 32h + l], and the scale int8 sc[8h + 2p + l/16] times d. The output is
// mixed[c] = (sum over s of residual[s][c] * norms[s] * w[s][c] / (1 + exp(-gate[s][c]))) / 4.
// The sums follow the kernel's order (see hc_up_q6k.cl): per 32-value part a float4 dot taken as
// fma(q2, x2, fma(q1, x1, fma(q0, x0, q3 * x3))), added with fma(dot, d * sc, sum), lane sums of the 8 lanes
// of a subgroup combined as sub_group_reduce_add does, and the streams added in order 0 to 3.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlock=212;
constexpr uint32_t kStreams=4;

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

// gate of row `row` (a block index) against the 256 values of x.
float gate_of(const char* block, const float* x) {
  const auto* ql=reinterpret_cast<const unsigned char*>(block);
  const auto* scales=reinterpret_cast<const signed char*>(block+192);
  uint16_t d_bits;
  std::memcpy(&d_bits,block+208,2);
  const float d=static_cast<float>(std::bit_cast<std::float16_t>(d_bits));
  // The eight lanes of a subgroup each hold 4 values of every 32-value part; lane L owns values 4L .. 4L + 3.
  float lane_sum[8];
  for (uint32_t lane=0;lane<8;++lane) {
    float sum=0.f;
    for (uint32_t h=0;h<2;++h)
      for (uint32_t p:{0u,2u,1u,3u}) {
        const float scale=d*static_cast<float>(scales[8*h+2*p+lane/4]);
        float q[4], a[4];
        for (uint32_t k=0;k<4;++k) {
          const uint32_t l=4*lane+k;
          const unsigned char byte=ql[64*h+32*(p&1)+l];
          const unsigned nibble=p<2 ? (byte&0x0Fu) : (byte>>4);
          const unsigned high=(ql[128+32*h+l]>>(2*p))&3u;
          q[k]=static_cast<float>(int(nibble|(high<<4))-32);
          a[k]=x[h*128+p*32+l];
        }
        float dot=q[3]*a[3];
        dot=std::fma(q[2],a[2],dot);
        dot=std::fma(q[1],a[1],dot);
        dot=std::fma(q[0],a[0],dot);
        sum=std::fma(dot,scale,sum);
      }
    lane_sum[lane]=sum;
  }
  // sub_group_reduce_add over 8 lanes: halves, then (a0 + a2) + (a1 + a3).
  float b[4];
  for (uint32_t i=0;i<4;++i) b[i]=lane_sum[i]+lane_sum[i+4];
  return (b[0]+b[2])+(b[1]+b[3]);
}
}

Result<std::vector<char>> studio_reference_hc_up_q6k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1)
    return failure("studio: hc_up_q6k takes x, weights, residual, w, norms, mixed and width, and outputs mixed");
  const auto find=[&](size_t i) -> const std::vector<char>* {
    const auto it=inputs.find(args[i]);
    return it==inputs.end() ? nullptr : &it->second;
  };
  const auto x=find(0), weights=find(1), residual=find(2), w=find(3), norms=find(4);
  if (!x || !weights || !residual || !w || !norms) return failure("studio: hc_up_q6k needs its inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[6],"width"));
  if (width==0 || spec.elements!=width) return failure("studio: hc_up_q6k needs elements = width");
  size_t mixed_bytes=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) mixed_bytes=buffer.bytes;
  const size_t rows=size_t(kStreams)*width;
  if (x->size()<256*4 || weights->size()<rows*kBlock || residual->size()<rows*4 || w->size()<rows*4 ||
      norms->size()<kStreams*4 || mixed_bytes<size_t(width)*4)
    return failure("studio: hc_up_q6k: buffers too small for width");
  std::vector<float> xs(256);
  for (size_t i=0;i<256;++i) xs[i]=float_at(*x,i);
  std::vector<char> out(mixed_bytes,0);
  for (uint32_t c=0;c<width;++c) {
    float sum=0.f;
    for (uint32_t s=0;s<kStreams;++s) {
      const size_t at=size_t(s)*width+c;
      const float gate=gate_of(weights->data()+at*kBlock,xs.data());
      const float r=float_at(*residual,at), n=float_at(*norms,s), wv=float_at(*w,at);
      sum+=r*n*wv/(1.0f+std::exp(-gate));
    }
    const float mixed=sum/static_cast<float>(kStreams);
    std::memcpy(out.data()+size_t(c)*4,&mixed,4);
  }
  return out;
}
}
