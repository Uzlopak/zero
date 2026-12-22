// What `vl_merger_finite` computes: flag = 1 iff the first `count` floats of rows are all finite, else 0.
// The flag is one 32-bit word; the rest of the buffer stays zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_merger_finite(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=3 || spec.outputs.size()!=1) return failure("studio: vl_merger_finite takes rows, flag, count and outputs flag");
  const auto rows=inputs.find(args[0]);
  if (rows==inputs.end()) return failure("studio: vl_merger_finite needs rows as an input");
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[2],"count"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (count!=spec.elements || size<4 || size_t(count)*4>rows->second.size())
    return failure("studio: vl_merger_finite needs elements = count, within rows, and a flag of 4 bytes or more");
  uint32_t finite=1;
  for (size_t i=0;i<count;++i) {
    float value;
    std::memcpy(&value,rows->second.data()+i*4,4);
    if (!std::isfinite(value)) finite=0;
  }
  std::vector<char> out(size,0);
  std::memcpy(out.data(),&finite,4);
  return out;
}
}
