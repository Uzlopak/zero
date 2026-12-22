// What `hc_mix` computes: for each token t and channel c, the mean over the streams s of
// normed[t][s][c] * sigmoid(gate[t][s][c]). The grid covers elements = tokens * width mixed values, the rest of
// mixed stays zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_hc_mix(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: hc_mix takes normed, gate, mixed, width, streams and outputs mixed");
  const auto normed=inputs.find(args[0]), gate=inputs.find(args[1]);
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[3],"width"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[4],"streams"));
  if (normed==inputs.end() || gate==inputs.end()) return failure("studio: hc_mix needs normed and gate as inputs");
  if (!width || !streams || spec.elements % width) return failure("studio: hc_mix needs elements = tokens * width");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t tokens=spec.elements/width;
  const size_t need=tokens*streams*width*4;
  if (spec.elements*4>size || need>normed->second.size() || need>gate->second.size())
    return failure("studio: hc_mix needs tokens * streams * width floats in normed and gate");
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t)
    for (size_t c=0;c<width;++c) {
      double sum=0;
      for (size_t s=0;s<streams;++s) {
        const size_t at=(t*streams+s)*width+c;
        float n,g;
        std::memcpy(&n,normed->second.data()+at*4,4);
        std::memcpy(&g,gate->second.data()+at*4,4);
        sum+=double(n)*(1.0/(1.0+std::exp(-double(g))));
      }
      const float mean=float(sum/double(streams));
      std::memcpy(out.data()+(t*width+c)*4,&mean,4);
    }
  return out;
}
}
