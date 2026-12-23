// What `ple_gate` computes, per token t and stream s; norm(x, w) = x * (1 / sqrt(sum(x^2) / width + epsilon)) * w:
//   gated = value * sigmoid(r(norm(key, norm_key) . norm(residual, norm_query) / sqrt(width))),
//   normed = norm(gated, norm_conv), r(x) = sign(x) * sqrt(max(|x|, 1e-6)).
// Every sum follows the kernel's order: 128 chains (value i in chain i % 128, fused multiply-add), sixteen neighbours
// halved as j + 8, 4, 2, 1, then the eight partial sums in order.
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
using Row=std::vector<float>;
float ordered(const Row& a, const Row& b) {
  float chain[128]={};
  for (size_t i=0;i<a.size();++i) chain[i%128]=std::fma(a[i],b[i],chain[i%128]);
  float total=0.f;
  for (size_t g=0;g<8;++g) {
    float x[16];
    std::copy_n(chain+g*16,16,x);
    for (size_t half=8;half>=4;half/=2) for (size_t j=0;j<half;++j) x[j]+=x[j+half];
    total+=(x[0]+x[2])+(x[1]+x[3]);
  }
  return total;
}
void norm(Row& x, const Row& w, float epsilon) {
  const float scale=1.f/std::sqrt(ordered(x,x)/float(x.size())+epsilon);
  for (size_t i=0;i<x.size();++i) x[i]=x[i]*scale*w[i];
}
}

Result<std::vector<char>> studio_reference_ple_gate(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=11 || spec.outputs!=std::vector<std::string>{args[3],args[4]})
    return failure("studio: ple_gate takes 11 arguments and outputs gated, normed");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[8],"width"));
  ZERO_ASSIGN(epsilon,parse_number<float>(args[9],"epsilon"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[10],"streams"));
  size_t sizes[2]={};
  for (const auto& b:spec.buffers) for (size_t i:{0u,1u}) if (b.name==spec.outputs[i]) sizes[i]=b.bytes;
  if (width==0) return std::vector<char>(sizes[0]+sizes[1],0);  // nothing to gate: both stay as they were, zero
  const size_t row=size_t(width)*streams;
  if (width%128 || !streams || !spec.elements || spec.elements%row || spec.elements*4>std::min(sizes[0],sizes[1]))
    return failure("studio: ple_gate needs width a multiple of 128 and elements = tokens * streams * width");
  const size_t tokens=spec.elements/row, needs[8]={spec.elements,spec.elements,tokens*width,0,0,row,row,row};
  const char* data[8]={};
  for (size_t i=0;i<8;++i) {
    if (!needs[i]) continue;
    const auto it=inputs.find(args[i]);
    if (it==inputs.end() || it->second.size()<needs[i]*4) return failure("studio: ple_gate lacks input "+args[i]);
    data[i]=it->second.data();
  }
  const auto read=[&](size_t arg, size_t first) { Row v(width); std::memcpy(v.data(),data[arg]+first*4,size_t(width)*4); return v; };
  std::vector<char> out(sizes[0]+sizes[1],0);
  for (size_t t=0;t<tokens;++t)
    for (size_t s=0;s<streams;++s) {
      const size_t base=(t*streams+s)*width;
      Row key=read(0,base), query=read(1,base), value=read(2,t*width);
      norm(key,read(5,s*width),epsilon); norm(query,read(6,s*width),epsilon);
      const float x=ordered(key,query)/std::sqrt(float(width)), root=std::sqrt(std::fmax(std::fabs(x),1e-6f));
      const float gate=1.f/(1.f+std::exp(x>0.f?-root:x<0.f?root:0.f));
      for (auto& v:value) v*=gate;
      std::memcpy(out.data()+base*4,value.data(),size_t(width)*4);
      norm(value,read(7,s*width),epsilon);
      std::memcpy(out.data()+sizes[0]+base*4,value.data(),size_t(width)*4);
    }
  return out;
}
}
