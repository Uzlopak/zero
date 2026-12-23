// What `gdn_accept` computes: the first step.tokens updates of a deferred gdn run applied to the delta-net memory.
// For each token t in order, value head h, row r and key column c (x is [token][channels], with the key of head
// h at channel 128 * (key_heads + h % key_heads) + c):
//   softplus = alpha[t][h] + dt[h], kept as is above 20, else ln(1 + e^softplus), as the engine's CPU reference has it
//   decay = exp2(softplus * log2 e * a[h])
//   state[h][r][c] = fma(key[t][c], deltas[t][h][r], state[h][r][c] * decay)
// The state is the in-place output: bytes past the heads it covers keep their input values.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float word(const std::vector<char>& bytes, size_t index) {
  float v;
  std::memcpy(&v,bytes.data()+index*4,4);
  return v;
}
}

Result<std::vector<char>> studio_reference_gdn_accept(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1 || spec.outputs[0]!=args[3])
    return failure("studio: gdn_accept takes x, dt, a, state, alpha, deltas, step, heads, key_heads and outputs state");
  const auto x=inputs.find(args[0]), dt=inputs.find(args[1]), a=inputs.find(args[2]), state=inputs.find(args[3]);
  const auto alpha=inputs.find(args[4]), deltas=inputs.find(args[5]), step=inputs.find(args[6]);
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[7],"heads"));
  ZERO_ASSIGN(key_heads,parse_number<uint32_t>(args[8],"key_heads"));
  if (x==inputs.end() || dt==inputs.end() || a==inputs.end() || state==inputs.end() || alpha==inputs.end() ||
      deltas==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: gdn_accept needs x, dt, a, state, alpha, deltas and step as inputs");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  const size_t channels=(2*size_t(key_heads)+heads)*128;
  const size_t state_floats=size_t(heads)*128*128;
  if (heads==0 || key_heads==0 || state->second.size()<state_floats*4 ||
      tokens*channels*4>x->second.size() || tokens*heads*4>alpha->second.size() ||
      tokens*heads*128*4>deltas->second.size() || dt->second.size()<heads*4 || a->second.size()<heads*4)
    return failure("studio: gdn_accept needs buffers sized for heads, key_heads and step[1] tokens");
  std::vector<char> out=state->second;
  for (uint32_t t=0;t<tokens;++t)
    for (uint32_t h=0;h<heads;++h) {
      const float biased=word(alpha->second,size_t(t)*heads+h)+word(dt->second,h);
      // log1p keeps the digits that log(1 + exp(x)) loses for very negative x.
      const float softplus=biased>20.0f?biased:std::log1p(std::exp(biased));
      const float decay=std::exp2(softplus*1.44269504f*word(a->second,h));
      const size_t key=t*channels+size_t(128)*(key_heads+h%key_heads);
      for (uint32_t r=0;r<128;++r) {
        const float delta=word(deltas->second,(size_t(t)*heads+h)*128+r);
        for (uint32_t c=0;c<128;++c) {
          const size_t at=(size_t(h)*128+r)*128+c;
          const float scaled=word(out,at)*decay;
          const float next=std::fma(word(x->second,key+c),delta,scaled);
          std::memcpy(out.data()+at*4,&next,4);
        }
      }
    }
  return out;
}
}
