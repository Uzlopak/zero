// What `hc_down_verify` computes: hc_down_decode for m <= 8 tokens. With k = 4 * width and streams s of `width` values,
// token t and row j < n: r[t][s] = 1 / sqrt(sum of x^2 over stream s / width + epsilon), the stream dot products of
// the int8 row (scaled per 32 values) with x * w, weighted by r and summed over the streams, then times `scale`,
// through SiLU when j < rank. norms holds r[t][s] at (t * 4 + s); bytes past the live part of each output stay zero.
// The order of the sums and the fused operations follow the kernel's .asm (see dot4, reduce8 and the lane loops).
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kStreams=4, kParts=16, kLanes=8, kChunk=128, kSpan=16, kTokens=8;

float float_at(const std::vector<char>& bytes, size_t index) {
  float x;
  std::memcpy(&x, bytes.data()+index*4, 4);
  return x;
}
// The FP16 scale at index, exact as a float.
float half_at(const std::vector<char>& bytes, size_t index) {
  uint16_t bits;
  std::memcpy(&bits, bytes.data()+index*2, 2);
  return float(std::bit_cast<std::float16_t>(bits));
}
// Four products: the last one, then fused multiply-adds from value 2 down to value 0.
float dot4(const float* a, const float* b) {
  float t=a[3]*b[3];
  t=std::fma(a[2],b[2],t);
  t=std::fma(a[1],b[1],t);
  return std::fma(a[0],b[0],t);
}
// The sub-group sum over 8 lanes: lanes i and i + 4 first, then (0 + 2) and (1 + 3), then those two.
float reduce8(const float* lane) {
  const float a0=lane[0]+lane[4], a1=lane[1]+lane[5], a2=lane[2]+lane[6], a3=lane[3]+lane[7];
  return (a0+a2)+(a1+a3);
}
// Lane l of part p in stream s: the squares of its values in the chunks p, p + 16, ... of x (one token's row).
float lane_square(const float* x, size_t width, uint32_t s, uint32_t p, uint32_t l) {
  float total=0;
  for (size_t c=p; c<width/kChunk; c+=kParts) {
    const float* v=x+s*width+c*kChunk+size_t(l)*kSpan;
    const float d1=dot4(v,v), d2=dot4(v+4,v+4), d3=dot4(v+8,v+8), d4=dot4(v+12,v+12);
    total+=((d1+d2)+d3)+d4;
  }
  return total;
}
// Lane l of part p in stream s for row j: per chunk, the four int8 dot products of the row with a = x * w, summed
// in order and scaled by the chunk's FP16 scale (one per 32 values); the chunk sums are fused into the lane sum.
float lane_dot(const float* a, const std::vector<char>& words, const std::vector<char>& scales, size_t width,
               size_t row, uint32_t s, uint32_t p, uint32_t l) {
  const size_t k=size_t(kStreams)*width;
  float total=0;
  for (size_t c=p; c<width/kChunk; c+=kParts) {
    const size_t at=s*width+c*kChunk+size_t(l)*kSpan;
    float q[kSpan];
    for (size_t i=0;i<kSpan;++i) q[i]=float(int8_t(words[row*k+at+i]));
    const float sum=((dot4(a+at,q)+dot4(a+at+4,q+4))+dot4(a+at+8,q+8))+dot4(a+at+12,q+12);
    total=std::fma(sum,half_at(scales,row*(k/32)+at/32),total);
  }
  return total;
}
}

Result<std::vector<char>> studio_reference_hc_down_verify(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=12 || spec.outputs.empty() || spec.outputs.size()>2)
    return failure("studio: hc_down_verify takes x, w, words, scales, y, norms, width, n, rank, scale, epsilon, m and outputs y, norms");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), words=inputs.find(args[2]), scales=inputs.find(args[3]);
  if (x==inputs.end() || w==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: hc_down_verify needs x, w, words and scales as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[6],"width"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(rank,parse_number<uint32_t>(args[8],"rank"));
  ZERO_ASSIGN(scale,parse_number<float>(args[9],"scale"));
  ZERO_ASSIGN(epsilon,parse_number<float>(args[10],"epsilon"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[11],"m"));
  if (!width || width%kChunk || !n || !m || m>kTokens)
    return failure("studio: hc_down_verify needs width a multiple of 128, n >= 1 and 1 <= m <= 8");
  if (spec.elements!=size_t(m)*n) return failure("studio: hc_down_verify needs elements = m * n");
  const size_t k=size_t(kStreams)*width;
  if (x->second.size()<size_t(m)*k*4 || w->second.size()<k*4 || words->second.size()<size_t(n)*k ||
      scales->second.size()<size_t(n)*k/16)
    return failure("studio: hc_down_verify inputs are too small for width, n and m");
  size_t y_size=0, norms_size=0;
  for (const auto& output:spec.outputs) {
    if (output!="y" && output!="norms") return failure("studio: hc_down_verify outputs are y and norms");
  }
  for (const auto& buffer:spec.buffers) {
    if (buffer.name=="y") y_size=buffer.bytes;
    if (buffer.name=="norms") norms_size=buffer.bytes;
  }
  if (y_size<size_t(m)*n*4 || norms_size<size_t(m)*kStreams*4)
    return failure("studio: hc_down_verify outputs are too small for m and n");
  std::vector<char> y(y_size,0), norms(norms_size,0);
  for (uint32_t t=0;t<m;++t) {
    std::vector<float> xt(k), a(k);
    for (size_t i=0;i<k;++i) {
      xt[i]=float_at(x->second,size_t(t)*k+i);
      a[i]=xt[i]*float_at(w->second,i);
    }
    float r[kStreams];
    for (uint32_t s=0;s<kStreams;++s) {
      float lanes[kLanes], parts[kParts];
      for (uint32_t p=0;p<kParts;++p) {
        for (uint32_t l=0;l<kLanes;++l) lanes[l]=lane_square(xt.data(),width,s,p,l);
        parts[p]=reduce8(lanes);
      }
      float square=0;
      for (uint32_t p=0;p<kParts;++p) square+=parts[p];
      r[s]=1.f/std::sqrt(square/float(width)+epsilon);
      std::memcpy(norms.data()+(size_t(t)*kStreams+s)*4,&r[s],4);
    }
    for (uint32_t j=0;j<n;++j) {
      float total=0;
      for (uint32_t s=0;s<kStreams;++s) {
        float lanes[kLanes];
        float dot=0;
        for (uint32_t p=0;p<kParts;++p) {
          for (uint32_t l=0;l<kLanes;++l) lanes[l]=lane_dot(a.data(),words->second,scales->second,width,j,s,p,l);
          dot+=reduce8(lanes);
        }
        total=std::fma(dot,r[s],total);
      }
      const float v=total*scale;
      const float out=j<rank ? v/(1.f+std::exp(-v)) : v;
      std::memcpy(y.data()+(size_t(t)*n+j)*4,&out,4);
    }
  }
  std::vector<char> out;
  for (const auto& output:spec.outputs) {
    const auto& part=output=="y" ? y : norms;
    out.insert(out.end(),part.begin(),part.end());
  }
  return out;
}
}
