// What `moe_sum` computes, per token t and column i < n: y = shared * sigmoid(gate[16t]) + sum over the used
// routes s of weight[t][s] * experts[t][s][i], where weight[t][s] is the float at routes[2*used*t + used + s].
// The sum starts from the shared term scaled by the reciprocal of 1 + exp(-gate), as the kernel does with math.inv,
// and fuses each route as a multiply-add, in route order.
// Bytes of y outside the written tokens * n floats stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_moe_sum(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: moe_sum takes shared, gate, experts, routes, y, n, used and outputs y");
  const auto shared=inputs.find(args[0]), gate=inputs.find(args[1]), experts=inputs.find(args[2]), routes=inputs.find(args[3]);
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[6],"used"));
  if (shared==inputs.end() || gate==inputs.end() || experts==inputs.end() || routes==inputs.end() || !n || !used)
    return failure("studio: moe_sum needs shared, gate, experts and routes as inputs");
  if (spec.elements % n) return failure("studio: moe_sum needs elements = tokens * n");
  const size_t tokens=spec.elements/n;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=spec.elements;
  if (live*4>size || live*4>shared->second.size() || tokens*16*4>gate->second.size()
      || live*used*4>experts->second.size() || tokens*2*used*4>routes->second.size())
    return failure("studio: moe_sum buffers are too small for "+std::to_string(tokens)+" tokens");
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t) {
    float g;
    std::memcpy(&g,gate->second.data()+t*16*4,4);
    const float reciprocal=1.f/(1.f+std::exp(-g));
    for (uint32_t i=0;i<n;++i) {
      const size_t at=t*n+i;
      float sum;
      std::memcpy(&sum,shared->second.data()+at*4,4);
      sum=reciprocal*sum;
      for (uint32_t s=0;s<used;++s) {
        float w,e;
        std::memcpy(&w,routes->second.data()+(t*2*used+used+s)*4,4);
        std::memcpy(&e,experts->second.data()+((t*used+s)*n+i)*4,4);
        sum=std::fma(w,e,sum);
      }
      std::memcpy(out.data()+at*4,&sum,4);
    }
  }
  return out;
}
}
