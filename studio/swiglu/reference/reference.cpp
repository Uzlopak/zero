// What `swiglu` computes: y[i] = SiLU(gate[i]) * up[i] for i < step[1] * n, the rest of y untouched (zero).
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_swiglu(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: swiglu takes gate, up, y, step, n and outputs y");
  const auto gate=inputs.find(args[0]), up=inputs.find(args[1]), step=inputs.find(args[3]);
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (gate==inputs.end() || up==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: swiglu needs gate, up and step as inputs");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(tokens)*n;
  if (live!=spec.elements || live*4>size || live*4>gate->second.size() || live*4>up->second.size())
    return failure("studio: swiglu needs elements = step[1] * n, within its buffers");
  std::vector<char> out(size,0);
  for (size_t i=0;i<live;++i) {
    float g,u;
    std::memcpy(&g,gate->second.data()+i*4,4);
    std::memcpy(&u,up->second.data()+i*4,4);
    const float y=g/(1.f+std::exp(-g))*u;
    std::memcpy(out.data()+i*4,&y,4);
  }
  return out;
}
}
