// What `synthetic_accept` computes: for each position i < count, a 24-bit uniform draw u(i) comes from a
// 32-bit hash of i + seed_low, folded with seed_high. The accepted length L(i) counts the thresholds above u(i),
// and output row i (eight bytes) holds min(j, L(i)) in byte j: the legal prefix for offering j drafts.
// Rows from count on stay zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
namespace {
uint32_t hash32(uint32_t x) {
  x^=x>>16;
  x*=0x7feb352du;
  x^=x>>15;
  x*=0x846ca68bu;
  x^=x>>16;
  return x;
}
}

Result<std::vector<char>> studio_reference_synthetic_accept(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: synthetic_accept takes thresholds, output, count, seed_low, seed_high");
  const auto thresholds=inputs.find(args[0]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[2],"count"));
  ZERO_ASSIGN(seed_low,parse_number<uint32_t>(args[3],"seed_low"));
  ZERO_ASSIGN(seed_high,parse_number<uint32_t>(args[4],"seed_high"));
  if (thresholds==inputs.end() || thresholds->second.size()<7*4)
    return failure("studio: synthetic_accept needs seven thresholds as input");
  if (count!=spec.elements) return failure("studio: synthetic_accept needs elements = count");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (size_t(count)*8>size) return failure("studio: synthetic_accept output is too small for count rows");
  uint32_t limit[7];
  std::memcpy(limit,thresholds->second.data(),sizeof(limit));
  std::vector<char> out(size,0);
  for (uint32_t i=0;i<count;++i) {
    const uint32_t draw=(hash32(i+seed_low)^seed_high)>>8;
    uint32_t length=0;
    for (const auto t:limit) length+=draw<t;
    for (uint32_t j=0;j<8;++j) out[size_t(i)*8+j]=char(j<length?j:length);
  }
  return out;
}
}
