// What `hc_norm` computes: for each group g < elements / width (one stream of a token), with s = g % streams,
// y[g][i] = x[g][i] * scale_g * w[s][i] for i < width, where scale_g = 1 / sqrt(sum(x[g]^2) / width + epsilon).
// The rest of y stays zero. The sum follows the kernel's order: 128 lanes each add their values i = lane, lane + 128, ...
// with fused multiply-adds; each subgroup of 16 lanes reduces as a butterfly (offsets 8, 4, 2, 1); the 8 subgroup
// partials add in order. The GPU's rsqrt is approximate; this reference uses the correctly rounded square root.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_hc_norm(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: hc_norm takes x, w, y, width, epsilon, streams and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  if (x==inputs.end() || w==inputs.end()) return failure("studio: hc_norm needs x and w as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[3],"width"));
  ZERO_ASSIGN(epsilon,parse_number<float>(args[4],"epsilon"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[5],"streams"));
  if (width==0) {  // nothing to norm: y stays as it was, zero
    for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) return std::vector<char>(buffer.bytes,0);
    return failure("studio: hc_norm has no output buffer");
  }
  if (width%128!=0 || streams==0) return failure("studio: hc_norm needs width a multiple of 128 and streams > 0");
  if (spec.elements==0 || spec.elements%width!=0) return failure("studio: hc_norm needs elements = groups * width");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t groups=spec.elements/width, live=spec.elements;
  if (live*4>size || live*4>x->second.size() || size_t(streams)*width*4>w->second.size())
    return failure("studio: hc_norm needs elements within x and y, and streams * width within w");
  const auto load=[](const std::vector<char>& bytes, size_t index) {
    float value;
    std::memcpy(&value,bytes.data()+index*4,4);
    return value;
  };
  std::vector<char> out(size,0);
  for (size_t g=0;g<groups;++g) {
    const size_t base=g*width, weights=(g%streams)*width;
    float lane[128];
    for (size_t l=0;l<128;++l) {
      float square=0.f;
      for (size_t i=l;i<width;i+=128) {
        const float v=load(x->second,base+i);
        square=std::fma(v,v,square);
      }
      lane[l]=square;
    }
    float partial[8];
    for (size_t s=0;s<8;++s) {
      const float* k=lane+16*s;
      float sum[8], half[4];
      for (size_t j=0;j<8;++j) sum[j]=k[j]+k[j+8];
      for (size_t j=0;j<4;++j) half[j]=sum[j]+sum[j+4];
      partial[s]=(half[0]+half[2])+(half[1]+half[3]);
    }
    float total=0.f;
    for (size_t s=0;s<8;++s) total+=partial[s];
    const float scale=1.f/std::sqrt(total/float(width)+epsilon);
    for (size_t i=0;i<width;++i) {
      const float y=load(x->second,base+i)*scale*load(w->second,weights+i);
      std::memcpy(out.data()+(base+i)*4,&y,4);
    }
  }
  return out;
}
}
