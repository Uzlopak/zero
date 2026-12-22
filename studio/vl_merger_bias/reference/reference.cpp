// What `vl_merger_bias` computes: output[i] = input[i] + bias[i % width] for i < count, the rest of output untouched (zero).
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_merger_bias(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: vl_merger_bias takes input, bias, output, count, width and outputs output");
  const auto input=inputs.find(args[0]), bias=inputs.find(args[1]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[3],"count"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[4],"width"));
  if (input==inputs.end() || bias==inputs.end()) return failure("studio: vl_merger_bias needs input and bias as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=size_t(count)*4;
  if (width==0 || count!=spec.elements || need>size || need>input->second.size() || size_t(width)*4>bias->second.size())
    return failure("studio: vl_merger_bias needs elements = count, width > 0, and count floats in input and output");
  std::vector<char> out(size,0);
  for (size_t i=0;i<count;++i) {
    float x,b;
    std::memcpy(&x,input->second.data()+i*4,4);
    std::memcpy(&b,bias->second.data()+(i%width)*4,4);
    const float sum=x+b;
    std::memcpy(out.data()+i*4,&sum,4);
  }
  return out;
}
}
