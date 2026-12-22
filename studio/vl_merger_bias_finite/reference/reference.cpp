// What `vl_merger_bias_finite` computes: output[i] = output[i] + bias[i % 2048] for i < elements, and flag ends
// at 0 if any sum is infinite or NaN (the kernel ANDs flag with 0 then), else it keeps its input value. output is
// also an input, so the bytes past the written part keep their input values rather than zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_merger_bias_finite(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=2 || spec.outputs[0]!=args[0] || spec.outputs[1]!=args[3])
    return failure("studio: vl_merger_bias_finite takes output, bias, count, flag and outputs output, flag");
  const auto output=inputs.find(args[0]), bias=inputs.find(args[1]), flag=inputs.find(args[3]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[2],"count"));
  if (output==inputs.end() || bias==inputs.end() || flag==inputs.end() || flag->second.size()<4 || bias->second.size()<2048*4)
    return failure("studio: vl_merger_bias_finite needs output, bias (2048 floats) and flag as inputs");
  if (count!=spec.elements || size_t(count)*4>output->second.size())
    return failure("studio: vl_merger_bias_finite needs elements = count, within output");
  std::vector<char> out(output->second.begin(),output->second.end());
  bool finite=true;
  for (size_t i=0;i<count;++i) {
    float x,b;
    std::memcpy(&x,output->second.data()+i*4,4);
    std::memcpy(&b,bias->second.data()+(i%2048)*4,4);
    const float sum=x+b;
    std::memcpy(out.data()+i*4,&sum,4);
    if (!std::isfinite(sum)) finite=false;
  }
  uint32_t flag_in;
  std::memcpy(&flag_in,flag->second.data(),4);
  const uint32_t flag_out=finite?flag_in:0u;
  char word[4];
  std::memcpy(word,&flag_out,4);
  out.insert(out.end(),word,word+4);
  return out;
}
}
