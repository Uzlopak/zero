// What `route_log` computes: log[offset + i] = routes[i] for i < words, the rest of log untouched (zero).
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_route_log(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: route_log takes routes, log, words, offset and outputs log");
  const auto routes=inputs.find(args[0]);
  ZERO_ASSIGN(words,parse_number<uint32_t>(args[2],"words"));
  ZERO_ASSIGN(offset,parse_number<uint32_t>(args[3],"offset"));
  if (routes==inputs.end()) return failure("studio: route_log needs routes as an input");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t first=size_t(offset)*4, need=size_t(words)*4;
  if (spec.elements!=words || first+need>size || need>routes->second.size())
    return failure("studio: route_log needs elements = words, with words inside routes and offset + words inside log");
  std::vector<char> out(size,0);
  if (need) std::memcpy(out.data()+first,routes->second.data(),need);
  return out;
}
}
