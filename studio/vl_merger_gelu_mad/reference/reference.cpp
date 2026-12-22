// What `vl_merger_gelu_mad` computes: y[i] = GELU(x[i]) in its tanh form, 0.5 x (1 + tanh(sqrt(2/pi) (x + 0.044715 x^3)))
// for i < count, the rest of y untouched (zero). The argument count is the element count.
// The inner product is taken in the kernel's order, with std::fma where the kernel fuses multiply and add.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_merger_gelu_mad(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_merger_gelu_mad takes input, output, count and outputs output");
  const auto x=inputs.find(args[0]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[2],"count"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=size_t(count)*4;
  if (x==inputs.end() || count!=spec.elements || need>size || need>x->second.size())
    return failure("studio: vl_merger_gelu_mad needs count = elements values in input and output");
  constexpr float sqrt_2_over_pi=0.79788456080286535588f;
  constexpr float cubic=0.044715f;
  std::vector<char> out(size,0);
  for (size_t i=0;i<count;++i) {
    float v;
    std::memcpy(&v,x->second.data()+i*4,4);
    const float inner=(sqrt_2_over_pi*v)*std::fma(v*v,cubic,1.0f);
    const float y=(0.5f*v)*(1.0f+std::tanh(inner));
    std::memcpy(out.data()+i*4,&y,4);
  }
  return out;
}
}
