// What `vl_merger_input_pack` computes: for each output word i < words, the two floats input[2i] and input[2i+1]
// are rounded to binary16 (round to nearest, ties to even) and packed as one uint32: input[2i] in the low half.
// Words past `words` stay zero. Inputs are finite and normal-or-zero, as the harness fills them.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
namespace {
uint32_t float_to_half_rne(uint32_t bits) {
  const uint32_t sign=(bits>>16)&0x8000u;
  const int exponent=int((bits>>23)&0xFFu);
  const uint32_t mantissa=bits&0x7FFFFFu;
  if (exponent==0xFF) return sign|(mantissa ? 0x7E00u : 0x7C00u);
  if (exponent==0) return sign;
  const int half_exponent=exponent-127+15;
  if (half_exponent>=31) return sign|0x7C00u;
  if (half_exponent<=0) {
    const int shift=126-exponent;
    if (shift>24) return sign;
    const uint32_t significand=mantissa|0x800000u;
    uint32_t q=significand>>shift;
    const uint32_t rem=significand&((1u<<shift)-1u);
    const uint32_t half=1u<<(shift-1);
    if (rem>half || (rem==half && (q&1u))) ++q;
    return sign|q;
  }
  uint32_t h=uint32_t(half_exponent)<<10|(mantissa>>13);
  const uint32_t rem=mantissa&0x1FFFu;
  if (rem>0x1000u || (rem==0x1000u && (h&1u))) ++h;
  return sign|h;
}
}

Result<std::vector<char>> studio_reference_vl_merger_input_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_merger_input_pack takes input, output, words and outputs output");
  const auto input=inputs.find(args[0]);
  ZERO_ASSIGN(words,parse_number<size_t>(args[2],"words"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (input==inputs.end() || spec.elements!=words || words*4>size || words*8>input->second.size())
    return failure("studio: vl_merger_input_pack needs elements = words, with 8 input bytes and 4 output bytes per word");
  std::vector<char> out(size,0);
  for (size_t i=0;i<words;++i) {
    uint32_t lo,hi;
    std::memcpy(&lo,input->second.data()+(2*i)*4,4);
    std::memcpy(&hi,input->second.data()+(2*i+1)*4,4);
    const uint32_t word=float_to_half_rne(lo)|(float_to_half_rne(hi)<<16);
    std::memcpy(out.data()+i*4,&word,4);
  }
  return out;
}
}
