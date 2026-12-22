// What `vl_mlp_gelu_pack` computes: for each word i < elements, the GELU (tanh form) of input floats x0 = in[2i] and
// x1 = in[2i+1], each rounded to FP16 (round to nearest even), packed as out[i] = half(y0) | half(y1) << 16.
// GELU(x) = 0.5 x (1 + tanh(sqrt(2/pi) x (1 + 0.044715 x^2))). Words past elements stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
uint32_t gelu_pack_pair(float x0, float x1) {
  const auto gelu=[](float x) {
    const float z=(0.79788456080286535588f*x)*std::fma(x*x,0.044715f,1.0f);
    return (0.5f*x)*(1.0f+std::tanh(z));
  };
  const std::float16_t h0=static_cast<std::float16_t>(gelu(x0)), h1=static_cast<std::float16_t>(gelu(x1));
  uint16_t l0, l1;
  std::memcpy(&l0,&h0,2);
  std::memcpy(&l1,&h1,2);
  return uint32_t(l0) | uint32_t(l1) << 16;
}
}  // namespace

Result<std::vector<char>> studio_reference_vl_mlp_gelu_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_mlp_gelu_pack takes input, output, words and outputs output");
  const auto in=inputs.find(args[0]);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=spec.elements*4;
  if (in==inputs.end() || need>size || spec.elements*8>in->second.size())
    return failure("studio: vl_mlp_gelu_pack needs elements words in output and 8 bytes of input each");
  std::vector<char> out(size,0);
  for (size_t i=0;i<spec.elements;++i) {
    float x0,x1;
    std::memcpy(&x0,in->second.data()+i*8,4);
    std::memcpy(&x1,in->second.data()+i*8+4,4);
    const uint32_t word=gelu_pack_pair(x0,x1);
    std::memcpy(out.data()+i*4,&word,4);
  }
  return out;
}
}  // namespace zero
