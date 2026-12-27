// What gdn_decode computes: one token of the gated delta rule over 32 value heads of 128 rows and 128 columns,
// with 16 key heads (value head h reads key head h % 16). x holds q (16 heads of 128 floats), then k (16 heads),
// then v (32 heads). Per head: biased = alpha[h] + dt[h], softplus = log(1 + exp(biased)) (biased above 20),
// decay = exp(softplus * a[h]), gate = sigmoid(beta[h]). Each state row S of head h, with its value v[r]:
//   delta = (v - decay * dot(S, k)) * gate,   S = decay * S + delta * k,   y = dot(S, q) / sqrt(128).
// A step of 0 tokens changes nothing; the kernel does one token, so more tokens are refused.
// log and pending = {owed, half, store} are the lazy state writes: this covers a token with nothing owed that stores.
// lazy/check.cpp covers the records.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kHeads=32, kKeyHeads=16, kWidth=128;
constexpr float kScale=0.0883883461f;  // 1 / sqrt(128)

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

Result<std::vector<char>> studio_reference_gdn_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=10 || spec.outputs.size()!=2 || spec.outputs[0]!=args[3] || spec.outputs[1]!=args[4])
    return failure("studio: gdn_decode takes x, dt, a, y, state, alpha, beta, step, log, pending and outputs y, state");
  const auto x=inputs.find(args[0]), dt=inputs.find(args[1]), a=inputs.find(args[2]), state=inputs.find(args[4]),
             alpha=inputs.find(args[5]), beta=inputs.find(args[6]), step=inputs.find(args[7]),
             pending=inputs.find(args[9]);
  if (x==inputs.end() || dt==inputs.end() || a==inputs.end() || state==inputs.end() || alpha==inputs.end() ||
      beta==inputs.end() || step==inputs.end() || step->second.size()<8 || pending==inputs.end() || pending->second.size()<12)
    return failure("studio: gdn_decode needs x, dt, a, state, alpha, beta, step and pending as inputs");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  if (tokens>1) return failure("studio: gdn_decode is the one-token kernel; more tokens go to gdn_prefill");
  uint32_t owed,store;
  std::memcpy(&owed,pending->second.data(),4);
  std::memcpy(&store,pending->second.data()+8,4);
  if (owed || !store) return failure("studio: the gdn_decode reference covers nothing owed and a token that stores");
  size_t y_size=0, state_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) y_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) state_size=buffer.bytes;
  }
  const size_t rows=kHeads*kWidth, state_floats=rows*kWidth, x_floats=(2*kKeyHeads+kHeads)*kWidth;
  if (spec.elements!=rows || y_size<rows*4 || state_size!=state_floats*4 || state->second.size()!=state_size ||
      x->second.size()<x_floats*4 || dt->second.size()<kHeads*4 || a->second.size()<kHeads*4 ||
      alpha->second.size()<kHeads*4 || beta->second.size()<kHeads*4)
    return failure("studio: gdn_decode needs elements = 4096, a 2 MiB state and 32 gates per head");

  std::vector<float> X(x_floats), S(state_floats), Y(rows,0.f);
  for (size_t i=0;i<x_floats;++i) X[i]=load(x->second,i);
  for (size_t i=0;i<state_floats;++i) S[i]=load(state->second,i);
  if (tokens) {
    for (uint32_t h=0;h<kHeads;++h) {
      const float biased=load(alpha->second,h)+load(dt->second,h);
      const float softplus=biased>20.f ? biased : std::log1p(std::exp(biased));
      const float decay=std::exp(softplus*load(a->second,h));
      const float gate=1.f/(1.f+std::exp(-load(beta->second,h)));
      const uint32_t key=h%kKeyHeads;
      std::vector<float> q(kWidth), k(kWidth);
      for (uint32_t c=0;c<kWidth;++c) {
        q[c]=X[key*kWidth+c];
        k[c]=X[kKeyHeads*kWidth+key*kWidth+c];
      }
      for (uint32_t r=0;r<kWidth;++r) {
        float* row=&S[(h*kWidth+r)*kWidth];
        const float value=X[(2*kKeyHeads)*kWidth+h*kWidth+r];
        const float delta=std::fma(-decay,dot(row,k.data()),value)*gate;
        for (uint32_t c=0;c<kWidth;++c) row[c]=std::fma(k[c],delta,row[c]*decay);
        Y[h*kWidth+r]=dot(row,q.data())*kScale;
      }
    }
  }

  std::vector<char> out;
  out.reserve(y_size+state_size);
  std::vector<char> y(y_size,0);
  for (size_t i=0;i<rows;++i) std::memcpy(y.data()+i*4,&Y[i],4);
  std::vector<char> next(state_size);
  std::memcpy(next.data(),S.data(),state_size);
  out.insert(out.end(),y.begin(),y.end());
  out.insert(out.end(),next.begin(),next.end());
  return out;
}
}
