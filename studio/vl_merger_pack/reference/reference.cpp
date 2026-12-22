// What `vl_merger_pack` computes: for each word i < words, the channel pair (2i, 2i+1) of input plus bias
// (bias pairs repeat every 2304 words), passed through the tanh form of GELU in the kernel's order, and packed
// as two fp16 values with the first in the low half. Words the kernel does not reach stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr uint32_t kPairsPerRow=2304;  // 4608 channels of the merger, two per word
constexpr size_t kBiasBytes=4608*4;
}

Result<std::vector<char>> studio_reference_vl_merger_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: vl_merger_pack takes input, bias, output, words and outputs output");
  const auto input=inputs.find(args[0]), bias=inputs.find(args[1]);
  ZERO_ASSIGN(words,parse_number<uint32_t>(args[3],"words"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (input==inputs.end() || bias==inputs.end() || bias->second.size()<kBiasBytes)
    return failure("studio: vl_merger_pack needs input and a 4608-float bias");
  if (spec.elements!=words || size_t(words)*4>size || size_t(words)*8>input->second.size())
    return failure("studio: vl_merger_pack needs elements = words, within its buffers");
  std::vector<char> out(size,0);
  for (uint32_t i=0;i<words;++i) {
    const size_t channel=size_t(i%kPairsPerRow)*2;
    float x[2];
    for (size_t k=0;k<2;++k) {
      float value,offset;
      std::memcpy(&value,input->second.data()+(size_t(i)*2+k)*4,4);
      std::memcpy(&offset,bias->second.data()+(channel+k)*4,4);
      x[k]=value+offset;
    }
    std::float16_t half[2];
    for (size_t k=0;k<2;++k) {
      const float v=x[k];
      const float z=(0.79788456080286535588f*v)*std::fma(v*v,0.044715f,1.0f);
      const float y=(0.5f*v)*(1.0f+std::tanh(z));
      half[k]=static_cast<std::float16_t>(y);
    }
    const uint16_t lo=std::bit_cast<uint16_t>(half[0]), hi=std::bit_cast<uint16_t>(half[1]);
    const uint32_t word=uint32_t(lo)|uint32_t(hi)<<16;
    std::memcpy(out.data()+size_t(i)*4,&word,4);
  }
  return out;
}
}
