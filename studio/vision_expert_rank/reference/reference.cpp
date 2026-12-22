// What `vision_expert_rank` computes: for each expert e < elements with c = counts[e] routes, scores[e] is 0 when
// c is 0, else the last route of its list, order[e * stride + c - 1] >> shift, moved up 11 bits, plus c. 32-bit wrap.
// Scores past elements are not written, so they stay zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vision_expert_rank(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: vision_expert_rank takes counts, order, scores, stride and shift, and outputs scores");
  const auto counts=inputs.find(args[0]), order=inputs.find(args[1]);
  if (counts==inputs.end() || order==inputs.end()) return failure("studio: vision_expert_rank needs counts and order as inputs");
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[3],"stride"));
  ZERO_ASSIGN(shift,parse_number<uint32_t>(args[4],"shift"));
  if (shift>=32) return failure("studio: vision_expert_rank shift must be below 32");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t experts=spec.elements;
  if (experts*4>size || experts*4>counts->second.size()) return failure("studio: vision_expert_rank needs elements = experts within counts and scores");
  std::vector<char> out(size,0);
  for (size_t e=0;e<experts;++e) {
    uint32_t c;
    std::memcpy(&c,counts->second.data()+e*4,4);
    if (!c) continue;
    if (c>stride) return failure("studio: vision_expert_rank count exceeds the order stride");
    const size_t at=e*size_t(stride)+c-1;
    if ((at+1)*4>order->second.size()) return failure("studio: vision_expert_rank order is too short for its counts");
    uint32_t last;
    std::memcpy(&last,order->second.data()+at*4,4);
    const uint32_t score=((last>>shift)<<11)+c;
    std::memcpy(out.data()+e*4,&score,4);
  }
  return out;
}
}
