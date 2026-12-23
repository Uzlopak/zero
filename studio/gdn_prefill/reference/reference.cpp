// What gdn_prefill computes: the gated delta rule over step[1] tokens, the same per-token update as gdn_decode.
// x holds per token q (16 key heads of 128 floats), then k (16 heads), then v (32 heads of 128). Value head h reads key
// head h % 16. Per token and head: biased = alpha[h] + dt[h], softplus = log(1 + exp(biased)) (biased above 20),
// decay = exp(softplus * a[h]), gate = sigmoid(beta[h]). Each state row S of head h, with its value v[r]:
//   delta = (v - decay * dot(S, k)) * gate,   S = decay * S + delta * k,   y = dot(S, q) / sqrt(128),
// where S is the state after this token's update. The state carries from token to token; 0 tokens change nothing.
// The exponentials use the exact functions in the kernel's operation order (exp(x) is exp2(x * log2(e))).
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kHeads=32, kKeyHeads=16, kWidth=128;
constexpr size_t kXPerToken=8192, kYPerToken=4096, kGatesPerToken=kHeads;
constexpr float kScale=0.0883883461f;  // 1 / sqrt(128)
constexpr float kLog2e=1.44269504f;

float load(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

// Dot product in the kernel's order. Lane l of 8 owns the float4 words l, l+8, l+16, l+24 of the 128 columns;
// it runs one fma chain over its 16 values, word 1 first, then 0, 2, 3, each from w down to x. The lanes then
// combine as ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)).
float dot(const float* row, const float* vec) {
  constexpr uint32_t order[4]={1,0,2,3};
  float lane[8];
  for (uint32_t l=0;l<8;++l) {
    float acc=0;
    for (uint32_t j=0;j<4;++j) {
      const uint32_t word=4*(l+8*order[j]);
      for (int c=3;c>=0;--c) {
        const float p=row[word+size_t(c)], q=vec[word+size_t(c)];
        acc=(j==0 && c==3) ? p*q : std::fma(p,q,acc);
      }
    }
    lane[l]=acc;
  }
  return ((lane[0]+lane[1])+(lane[2]+lane[3]))+((lane[4]+lane[5])+(lane[6]+lane[7]));
}
}

Result<std::vector<char>> studio_reference_gdn_prefill(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.size()!=2 || spec.outputs[0]!=args[3] || spec.outputs[1]!=args[4])
    return failure("studio: gdn_prefill takes x, dt, a, y, state, alpha, beta, step and outputs y, state");
  const auto x=inputs.find(args[0]), dt=inputs.find(args[1]), a=inputs.find(args[2]), state=inputs.find(args[4]),
             alpha=inputs.find(args[5]), beta=inputs.find(args[6]), step=inputs.find(args[7]);
  if (x==inputs.end() || dt==inputs.end() || a==inputs.end() || state==inputs.end() || alpha==inputs.end() ||
      beta==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: gdn_prefill needs x, dt, a, state, alpha, beta and step as inputs");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  size_t y_size=0, state_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) y_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) state_size=buffer.bytes;
  }
  const size_t rows=kHeads*kWidth, state_floats=rows*kWidth;
  const size_t live=size_t(tokens)*kYPerToken;
  if (spec.elements!=live || y_size<live*4 || state_size!=state_floats*4 || state->second.size()!=state_size ||
      x->second.size()<size_t(tokens)*kXPerToken*4 || dt->second.size()<kHeads*4 || a->second.size()<kHeads*4 ||
      alpha->second.size()<size_t(tokens)*kGatesPerToken*4 || beta->second.size()<size_t(tokens)*kGatesPerToken*4)
    return failure("studio: gdn_prefill needs elements = step[1] * 4096, a 2 MiB state and the gates of every token");

  std::vector<float> S(state_floats), Y(live,0.f);
  for (size_t i=0;i<state_floats;++i) S[i]=load(state->second,i);
  for (uint32_t t=0;t<tokens;++t) {
    for (uint32_t h=0;h<kHeads;++h) {
      const size_t base=size_t(t)*kXPerToken, gate_at=size_t(t)*kGatesPerToken+h;
      const float biased=load(alpha->second,gate_at)+load(dt->second,h);
      // log1p keeps the digits that log(1 + exp(x)) loses for very negative x.
      const float softplus=biased>20.f ? biased : std::log1p(std::exp(biased));
      const float decay=std::exp2((softplus*kLog2e)*load(a->second,h));
      const float gate=1.f/(1.f+std::exp2(load(beta->second,gate_at)*-kLog2e));
      const uint32_t key=h%kKeyHeads;
      std::vector<float> q(kWidth), k(kWidth);
      for (uint32_t c=0;c<kWidth;++c) {
        q[c]=load(x->second,base+key*kWidth+c);
        k[c]=load(x->second,base+kKeyHeads*kWidth+key*kWidth+c);
      }
      for (uint32_t r=0;r<kWidth;++r) {
        float* row=&S[(h*kWidth+r)*kWidth];
        const float value=load(x->second,base+(2*kKeyHeads)*kWidth+h*kWidth+r);
        const float delta=std::fma(-decay,dot(row,k.data()),value)*gate;
        for (uint32_t c=0;c<kWidth;++c) row[c]=std::fma(k[c],delta,row[c]*decay);
        Y[size_t(t)*kYPerToken+h*kWidth+r]=dot(row,q.data())*kScale;
      }
    }
  }

  std::vector<char> y(y_size,0);
  for (size_t i=0;i<live;++i) std::memcpy(y.data()+i*4,&Y[i],4);
  std::vector<char> next(state_size);
  std::memcpy(next.data(),S.data(),state_size);
  std::vector<char> out;
  out.reserve(y_size+state_size);
  out.insert(out.end(),y.begin(),y.end());
  out.insert(out.end(),next.begin(),next.end());
  return out;
}
}
