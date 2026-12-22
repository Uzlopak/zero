// What `add` computes: c[i] = a[i] + b[i] for i < elements, the rest of c untouched (zero).
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_add(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.stages.front().args.size()!=3 || spec.outputs.size()!=1) return failure("studio: add takes a, b, c and outputs c");
  const auto& args=spec.stages.front().args;
  const auto a=inputs.find(args[0]), b=inputs.find(args[1]);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t need=spec.elements*4;
  if (a==inputs.end() || b==inputs.end() || need>size || need>a->second.size() || need>b->second.size())
    return failure("studio: add needs "+std::to_string(spec.elements)+" elements in a, b and c");
  std::vector<char> out(size,0);
  for (size_t i=0;i<spec.elements;++i) {
    float x,y;
    std::memcpy(&x,a->second.data()+i*4,4);
    std::memcpy(&y,b->second.data()+i*4,4);
    const float sum=x+y;
    std::memcpy(out.data()+i*4,&sum,4);
  }
  return out;
}
}
