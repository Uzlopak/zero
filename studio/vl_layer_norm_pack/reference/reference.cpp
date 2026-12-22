// What `vl_layer_norm_pack` computes: for each row r < elements, a LayerNorm over its 1152 fp32 values x,
// y[c] = fp16((x[c] - mean) / sqrt(var + 1e-6) * scale[c] + bias[c]), with mean = sum / 1152 and
// var = sum of squares / 1152 - mean^2. The sums are taken in the kernel's order: each of 1024 lanes adds
// columns lane and lane+1024 (squares with fma), the 16-lane blocks combine lane pairs (lane, lane+8) and then
// a butterfly over 4, 2, 1, and the 64 block totals are folded by lane modulo 16 the same way.
// Bytes past the rows written stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kColumns=1152, kThreads=1024, kBlocks=kThreads/16;

float load(const char* p) { float v; std::memcpy(&v,p,4); return v; }

// Butterfly over eight values in the order 4, 2, 1: pairs (i, i^4), then (i, i^2), then (i, i^1).
float octet(const float v[8]) {
  const float w0=v[0]+v[4], w1=v[1]+v[5], w2=v[2]+v[6], w3=v[3]+v[7];
  return ((w0+w2)+(w1+w3));
}

// One row's mean and variance, in the kernel's association order.
void moments(const char* row, float& mean, float& var) {
  float s[kThreads], q[kThreads];
  for (size_t t=0;t<kThreads;++t) {
    float sum=0.f, sq=0.f;
    for (size_t c=t;c<kColumns;c+=kThreads) { const float x=load(row+c*4); sum+=x; sq=std::fma(x,x,sq); }
    s[t]=sum; q[t]=sq;
  }
  float block_s[kBlocks], block_q[kBlocks];
  for (size_t k=0;k<kBlocks;++k) {
    float as[8], aq[8];
    for (size_t i=0;i<8;++i) {
      const size_t lo=16*k+i, hi=16*k+(i+8);
      as[i]=s[lo]+s[hi]; aq[i]=q[lo]+q[hi];
    }
    block_s[k]=octet(as); block_q[k]=octet(aq);
  }
  float ts[16], tq[16];
  for (size_t l=0;l<16;++l) {
    float sum=0.f, sq=0.f;
    for (size_t i=0;i<4;++i) { sum+=block_s[l+16*i]; sq+=block_q[l+16*i]; }
    ts[l]=sum; tq[l]=sq;
  }
  float es[8], eq[8];
  for (size_t i=0;i<8;++i) { es[i]=ts[i]+ts[i+8]; eq[i]=tq[i]+tq[i+8]; }
  const float total_s=octet(es), total_q=octet(eq);
  mean=total_s/float(kColumns);
  var=total_q/float(kColumns)-mean*mean;
}
}

Result<std::vector<char>> studio_reference_vl_layer_norm_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: vl_layer_norm_pack takes input, scale, bias, output and outputs output");
  const auto input=inputs.find(args[0]), scale=inputs.find(args[1]), bias=inputs.find(args[2]);
  if (input==inputs.end() || scale==inputs.end() || bias==inputs.end())
    return failure("studio: vl_layer_norm_pack needs input, scale and bias as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t rows=spec.elements;
  if (rows==0 || rows*kColumns*4>input->second.size() || rows*kColumns*2>size ||
      kColumns*4>scale->second.size() || kColumns*4>bias->second.size())
    return failure("studio: vl_layer_norm_pack needs elements = rows, with 1152 fp32 inputs and fp16 outputs per row");
  std::vector<char> out(size,0);
  const char* in=input->second.data();
  for (size_t r=0;r<rows;++r) {
    const char* row=in+r*kColumns*4;
    float mean, var;
    moments(row,mean,var);
    const float inv=1.f/std::sqrt(var+0.000001f);
    for (size_t c=0;c<kColumns;++c) {
      const float v=(load(row+c*4)-mean)*inv;
      const float scaled=v*load(scale->second.data()+c*4);
      const _Float16 y=static_cast<_Float16>(scaled+load(bias->second.data()+c*4));
      std::memcpy(out.data()+(r*kColumns+c)*2,&y,2);
    }
  }
  return out;
}
}
