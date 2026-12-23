// What `ple_gate` computes, per token t and stream s, with W = width, S = streams:
//   gated[(t*S+s)*W+i] = value[t*W+i] * sigmoid(r(d / sqrt(W))),  d = sum_i key[(t*S+s)*W+i] * query[(t*S+s)*W+i],
//   r(x) = sign(x) * sqrt(max(|x|, 1e-6)).
// The sum follows the kernel's order: 128 lanes each accumulate i = lane, lane+128, ... with a fused multiply-add,
// each 16-lane subgroup reduces by halves (lane j with j+8, then j+4, then j+2 and j+1 in pairs), and the eight
// subgroup partials are added in order.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float load_float(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return value;
}
}

Result<std::vector<char>> studio_reference_ple_gate(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: ple_gate takes key, query, value, gated, width, streams and outputs gated");
  const auto key=inputs.find(args[0]), query=inputs.find(args[1]), value=inputs.find(args[2]);
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[4],"width"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[5],"streams"));
  if (key==inputs.end() || query==inputs.end() || value==inputs.end())
    return failure("studio: ple_gate needs key, query and value as inputs");
  if (width==0) {  // nothing to gate: gated stays as it was, zero
    for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) return std::vector<char>(buffer.bytes,0);
    return failure("studio: ple_gate has no output buffer");
  }
  if (width%128 || streams==0) return failure("studio: ple_gate needs width a multiple of 128 and streams > 0");
  const size_t row=size_t(width)*streams;
  if (spec.elements==0 || spec.elements%row) return failure("studio: ple_gate needs elements = tokens * streams * width");
  const size_t tokens=spec.elements/row;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=spec.elements;
  if (live*4>size || live*4>key->second.size() || live*4>query->second.size() || tokens*width*4>value->second.size())
    return failure("studio: ple_gate needs elements within its buffers");
  std::vector<char> out(size,0);
  const float scale=std::sqrt(float(width));
  for (size_t t=0;t<tokens;++t) {
    for (size_t s=0;s<streams;++s) {
      const size_t base=(t*streams+s)*width;
      float lane[128];
      for (size_t l=0;l<128;++l) {
        float acc=0.f;
        for (size_t i=l;i<width;i+=128)
          acc=std::fma(load_float(key->second,base+i),load_float(query->second,base+i),acc);
        lane[l]=acc;
      }
      float partial[8];
      for (size_t g=0;g<8;++g) {
        float x[16];
        for (size_t j=0;j<16;++j) x[j]=lane[g*16+j];
        float h8[8], h4[4];
        for (size_t j=0;j<8;++j) h8[j]=x[j]+x[j+8];
        for (size_t j=0;j<4;++j) h4[j]=h8[j]+h8[j+4];
        partial[g]=(h4[0]+h4[2])+(h4[1]+h4[3]);
      }
      float total=0.f;
      for (size_t g=0;g<8;++g) total+=partial[g];
      const float t_value=total/scale;
      const float root=std::sqrt(std::fmax(std::fabs(t_value),1e-6f));
      const float signed_root=t_value>0.f ? root : t_value<0.f ? -root : 0.f;
      const float gate=1.f/(1.f+std::exp(-signed_root));
      for (size_t i=0;i<width;++i) {
        const float y=load_float(value->second,t*width+i)*gate;
        std::memcpy(out.data()+(base+i)*4,&y,4);
      }
    }
  }
  return out;
}
}
