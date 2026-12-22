// What `vl_merger_input_pack_init` computes: for i < words, output word i packs input floats 2i and 2i+1 as two
// halves rounded to nearest even, the first in the low 16 bits; the flag is set to 1 when words > 0.
// Bytes of output past words, and the flag when words is 0, stay zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
namespace {
uint16_t half_bits(float value) {
  const _Float16 half=static_cast<_Float16>(value);
  uint16_t bits;
  std::memcpy(&bits,&half,2);
  return bits;
}
}

Result<std::vector<char>> studio_reference_vl_merger_input_pack_init(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=2) return failure("studio: vl_merger_input_pack_init takes input, output, words, flag and outputs output, flag");
  const auto input=inputs.find(args[0]);
  ZERO_ASSIGN(words,parse_number<uint32_t>(args[2],"words"));
  size_t output_size=0, flag_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) output_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) flag_size=buffer.bytes;
  }
  if (input==inputs.end() || spec.elements!=words || size_t(words)*8>input->second.size() || size_t(words)*4>output_size || flag_size<4)
    return failure("studio: vl_merger_input_pack_init needs words = elements, 8 bytes of input and 4 of output per word, and a flag");
  std::vector<char> out(output_size,0);
  for (uint32_t i=0;i<words;++i) {
    float x,y;
    std::memcpy(&x,input->second.data()+size_t(i)*8,4);
    std::memcpy(&y,input->second.data()+size_t(i)*8+4,4);
    const uint32_t packed=uint32_t(half_bits(x))|uint32_t(half_bits(y))<<16;
    std::memcpy(out.data()+size_t(i)*4,&packed,4);
  }
  std::vector<char> flag(flag_size,0);
  if (words) flag[0]=1;
  out.insert(out.end(),flag.begin(),flag.end());
  return out;
}
}
