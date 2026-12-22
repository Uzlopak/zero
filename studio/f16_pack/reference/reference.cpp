// What `f16_pack` computes, for each pair p < elements: words[p] holds FP16(a) in its low half and FP16(b) in its high
// half, where (a, b) is x[p] or, with flags bit 0, SiLU(x[p]) * up[p]. With flags bit 1, low[p] holds the same packing of
// each value's rounding error, a - FP16(a). Bytes past the pairs, and low without bit 1, stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
uint32_t pack_halves(float a, float b) {
  const std::float16_t ha=static_cast<std::float16_t>(a), hb=static_cast<std::float16_t>(b);
  uint16_t la, lb;
  std::memcpy(&la, &ha, 2);
  std::memcpy(&lb, &hb, 2);
  return uint32_t(la) | uint32_t(lb) << 16;
}
}  // namespace

Result<std::vector<char>> studio_reference_f16_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=2) return failure("studio: f16_pack takes x, up, words, low, flags and outputs words, low");
  const auto x=inputs.find(args[0]), up=inputs.find(args[1]);
  ZERO_ASSIGN(flags,parse_number<uint32_t>(args[4],"flags"));
  if (x==inputs.end() || up==inputs.end()) return failure("studio: f16_pack needs x and up as inputs");
  size_t words_size=0, low_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) words_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) low_size=buffer.bytes;
  }
  const size_t pairs=spec.elements;
  if (pairs*4>words_size || pairs*4>low_size || pairs*8>x->second.size() || pairs*8>up->second.size())
    return failure("studio: f16_pack needs elements pairs in x, up, words and low");
  std::vector<char> words(words_size,0), low(low_size,0);
  for (size_t p=0;p<pairs;++p) {
    float v[2], u[2];
    std::memcpy(v,x->second.data()+p*8,8);
    std::memcpy(u,up->second.data()+p*8,8);
    if (flags&1)
      for (int k=0;k<2;++k) v[k]=v[k]/(1.f+std::exp(-v[k]))*u[k];
    const uint32_t pair=pack_halves(v[0],v[1]);
    std::memcpy(words.data()+p*4,&pair,4);
    if (flags&2) {
      const float e0=v[0]-static_cast<float>(static_cast<std::float16_t>(v[0]));
      const float e1=v[1]-static_cast<float>(static_cast<std::float16_t>(v[1]));
      const uint32_t error=pack_halves(e0,e1);
      std::memcpy(low.data()+p*4,&error,4);
    }
  }
  std::vector<char> out=std::move(words);
  out.insert(out.end(),low.begin(),low.end());
  return out;
}
}  // namespace zero
