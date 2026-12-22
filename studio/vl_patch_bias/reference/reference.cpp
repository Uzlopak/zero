// What `vl_patch_bias` computes: y[i] = x[i] + bias[i % 1152] for i < count, the rest of y untouched (zero).
// The bias is one row of 1152 channels; a vision patch holds 1152 values per token position.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_patch_bias(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: vl_patch_bias takes input, bias, output, count and outputs output");
  const auto x=inputs.find(args[0]), bias=inputs.find(args[1]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[3],"count"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=size_t(count)*4;
  constexpr size_t channels=1152;
  if (x==inputs.end() || bias==inputs.end() || count!=spec.elements || need>size || need>x->second.size() ||
      bias->second.size()<channels*4)
    return failure("studio: vl_patch_bias needs count = elements values in input and output, and 1152 bias values");
  std::vector<char> out(size,0);
  for (size_t i=0;i<count;++i) {
    float v,b;
    std::memcpy(&v,x->second.data()+i*4,4);
    std::memcpy(&b,bias->second.data()+(i%channels)*4,4);
    const float y=v+b;
    std::memcpy(out.data()+i*4,&y,4);
  }
  return out;
}
}
