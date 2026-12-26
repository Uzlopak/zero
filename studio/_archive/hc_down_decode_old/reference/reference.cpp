// What `hc_down_decode` computes (studio/hc_down_decode/hc_down_decode.cl), in the order of its compiled assembly. Per token,
// each stream s has r_s = 1 / sqrt(sum(x[s]^2) * (1 / width) + epsilon), the squares summed per lane, per 8-lane subgroup
// and then across subgroups in order. Row y[row] = sum over s of r_s * dot(row segment s, x[s] * w[s]): products of 16
// values per lane, a float4 dot as the last product then fused multiply-adds of components 2, 1, 0, the per-block
// fp16 scale fused into the running sum, then the 8-lane subgroup reduction. Then scale, and SiLU below rank as
// v times the reciprocal of 1 + exp(-v) (the assembly takes the reciprocal, then multiplies by v).
// Rows past n are not written; norms holds r_s.
#include "studio/reference.hpp"
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t streams=4, parts=16, lanes=8;

float float_at(const char* at) {
  float value;
  std::memcpy(&value,at,4);
  return value;
}

float half_at(const char* at) {
  uint16_t bits;
  std::memcpy(&bits,at,2);
  const int exponent=bits>>10&31, mantissa=bits&1023;
  const float magnitude=exponent ? std::ldexp(float(1024+mantissa),exponent-25) : std::ldexp(float(mantissa),-24);
  return bits>>15 ? -magnitude : magnitude;
}

// A float4 dot: the product of component 3, then fused multiply-adds of components 2, 1, 0.
float dot4(const float* a, const float* b) {
  float t=a[3]*b[3];
  t=std::fma(a[2],b[2],t);
  t=std::fma(a[1],b[1],t);
  return std::fma(a[0],b[0],t);
}

// sub_group_reduce_add over eight lanes: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
float reduce8(const float* l) {
  const float a0=l[0]+l[4], a1=l[1]+l[5], a2=l[2]+l[6], a3=l[3]+l[7];
  return (a0+a2)+(a1+a3);
}
}  // namespace

Result<std::vector<char>> studio_reference_hc_down_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=11 || spec.outputs.size()!=2 || spec.outputs[0]!=args[4] || spec.outputs[1]!=args[5])
    return failure("studio: hc_down_decode takes x, w, words, scales, y, norms, width, n, rank, scale, epsilon and outputs y, norms");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), words=inputs.find(args[2]), scales=inputs.find(args[3]);
  if (x==inputs.end() || w==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: hc_down_decode needs x, w, words and scales as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[6],"width"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(rank,parse_number<uint32_t>(args[8],"rank"));
  ZERO_ASSIGN(scale,parse_number<float>(args[9],"scale"));
  ZERO_ASSIGN(epsilon,parse_number<float>(args[10],"epsilon"));
  if (!width || width%128) return failure("studio: hc_down_decode needs width a multiple of 128");
  size_t y_size=0, norms_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) y_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) norms_size=buffer.bytes;
  }
  const size_t k=size_t(streams)*width;
  if (spec.elements!=n || size_t(n)*4>y_size || norms_size<streams*4 || x->second.size()<k*4 || w->second.size()<k*4 ||
      words->second.size()<size_t(n)*k || scales->second.size()<size_t(n)*k/16)
    return failure("studio: hc_down_decode needs elements = n, y for n values, norms for 4 and inputs covering n rows");

  const float inverse_width=1.0f/float(width);
  float rstd[streams];
  for (uint32_t s=0;s<streams;++s) {
    float partial[parts];
    for (uint32_t p=0;p<parts;++p) {
      float lane[lanes]={};
      for (uint32_t c=p;c<width/128;c+=parts)
        for (uint32_t l=0;l<lanes;++l) {
          const size_t at=size_t(s)*width+size_t(c)*128+size_t(l)*16;
          float v[16];
          for (uint32_t j=0;j<16;++j) v[j]=float_at(x->second.data()+(at+j)*4);
          const float square=((dot4(v,v)+dot4(v+4,v+4))+dot4(v+8,v+8))+dot4(v+12,v+12);
          lane[l]+=square;
        }
      partial[p]=reduce8(lane);
    }
    float sum=0.0f;
    for (uint32_t p=0;p<parts;++p) sum+=partial[p];
    rstd[s]=1.0f/std::sqrt(sum*inverse_width+epsilon);
  }

  std::vector<char> out(y_size+norms_size,0);
  for (uint32_t row=0;row<n;++row) {
    float total=0.0f;
    for (uint32_t s=0;s<streams;++s) {
      float partial[parts];
      for (uint32_t p=0;p<parts;++p) {
        float lane[lanes]={};
        for (uint32_t c=p;c<width/128;c+=parts)
          for (uint32_t l=0;l<lanes;++l) {
            const size_t at=size_t(s)*width+size_t(c)*128+size_t(l)*16;
            float a[16];
            for (uint32_t j=0;j<16;++j)
              a[j]=float_at(x->second.data()+(at+j)*4)*float_at(w->second.data()+(at+j)*4);
            float sum_dot=0.0f;
            for (uint32_t t=0;t<4;++t) {
              uint32_t word;
              std::memcpy(&word,words->second.data()+(size_t(row)*(k/4)+at/4+t)*4,4);
              float q[4];
              for (uint32_t i=0;i<4;++i) q[i]=float(int8_t(word>>(8*i)));
              const float dot=dot4(q,a+4*t);
              sum_dot=t ? sum_dot+dot : dot;
            }
            const float d=half_at(scales->second.data()+(size_t(row)*(k/32)+at/32)*2);
            lane[l]=std::fma(sum_dot,d,lane[l]);
          }
        partial[p]=reduce8(lane);
      }
      float sum=0.0f;
      for (uint32_t p=0;p<parts;++p) sum+=partial[p];
      total=std::fma(sum,rstd[s],total);
    }
    const float v=total*scale;
    const float y=row<rank ? v*(1.0f/(1.0f+std::exp(-v))) : v;
    std::memcpy(out.data()+size_t(row)*4,&y,4);
  }
  for (uint32_t s=0;s<streams;++s) std::memcpy(out.data()+y_size+s*4,&rstd[s],4);
  return out;
}
}  // namespace zero
