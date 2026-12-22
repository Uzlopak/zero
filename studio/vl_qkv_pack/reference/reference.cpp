// What `vl_qkv_pack` computes: word i of output is the pair (input[2i], input[2i+1]) rounded to fp16 with
// round-to-nearest-even, the first value in the low half, for i < elements; the rest of output stays zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_qkv_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_qkv_pack takes input, output, words and outputs output");
  const auto input=inputs.find(args[0]);
  ZERO_ASSIGN(words,parse_number<uint32_t>(args[2],"words"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (input==inputs.end() || words!=spec.elements || size_t(words)*4>size || size_t(words)*8>input->second.size())
    return failure("studio: vl_qkv_pack needs words = elements, with 8 input and 4 output bytes each");
  std::vector<char> out(size,0);
  for (size_t i=0;i<words;++i) {
    float pair[2];
    std::memcpy(pair,input->second.data()+i*8,8);
    const _Float16 lo=static_cast<_Float16>(pair[0]), hi=static_cast<_Float16>(pair[1]);
    uint16_t halves[2];
    std::memcpy(&halves[0],&lo,2);
    std::memcpy(&halves[1],&hi,2);
    std::memcpy(out.data()+i*4,halves,4);
  }
  return out;
}
}
