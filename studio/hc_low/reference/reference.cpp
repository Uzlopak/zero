// What `hc_low` computes, in place: for i < rows, v = low[i] * scale, and low[i] = SiLU(v) = v / (1 + exp(-v))
// when i < rank, else v. Values from rows on keep what they held.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_hc_low(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: hc_low takes low, rows, rank, scale and outputs low");
  const auto low=inputs.find(args[0]);
  ZERO_ASSIGN(rows,parse_number<uint32_t>(args[1],"rows"));
  ZERO_ASSIGN(rank,parse_number<uint32_t>(args[2],"rank"));
  ZERO_ASSIGN(scale,parse_number<float>(args[3],"scale"));
  if (low==inputs.end() || rows!=spec.elements || rows>low->second.size()/4)
    return failure("studio: hc_low needs rows = elements values in low");
  std::vector<char> out=low->second;
  for (size_t i=0;i<rows;++i) {
    float x;
    std::memcpy(&x,out.data()+i*4,4);
    const float v=x*scale;
    const float y=i<rank ? v/(1.f+std::exp(-v)) : v;
    std::memcpy(out.data()+i*4,&y,4);
  }
  return out;
}
}
