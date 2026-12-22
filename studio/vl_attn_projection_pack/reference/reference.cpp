// What `vl_attn_projection_pack` computes: output word i packs the floats input[2i] and input[2i+1], each rounded to
// half precision (nearest, ties to even), input[2i] in the low 16 bits; words past `words` stay zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_attn_projection_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_attn_projection_pack takes input, output, words and outputs output");
  const auto input=inputs.find(args[0]);
  ZERO_ASSIGN(words,parse_number<uint32_t>(args[2],"words"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=size_t(words)*8;
  if (input==inputs.end() || spec.elements!=words || need>input->second.size() || size_t(words)*4>size)
    return failure("studio: vl_attn_projection_pack needs elements = words, 8 bytes of input and 4 bytes of output per word");
  std::vector<char> out(size,0);
  for (size_t i=0;i<words;++i) {
    float pair[2];
    std::memcpy(pair,input->second.data()+i*8,8);
    const _Float16 lo=_Float16(pair[0]), hi=_Float16(pair[1]);
    uint16_t lo_bits, hi_bits;
    std::memcpy(&lo_bits,&lo,2);
    std::memcpy(&hi_bits,&hi,2);
    const uint32_t word=uint32_t(lo_bits)|uint32_t(hi_bits)<<16;
    std::memcpy(out.data()+i*4,&word,4);
  }
  return out;
}
}
