// What `moe_top` computes: for each token t < elements, the `used` largest of its `experts` logits (row t of
// logits), largest first, the lower index winning a tie. routes[t * 2 * used + k] is the k-th index and
// routes[t * 2 * used + used + k] its softmax weight over the chosen ones: exp(v_k - v_0) / sum_j exp(v_j - v_0),
// the sum taken in rank order. Bytes past the written part stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <numeric>
#include <vector>

namespace zero {
Result<std::vector<char>> studio_reference_moe_top(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1) return failure("studio: moe_top takes logits, routes, experts, used and outputs routes");
  const auto logits=inputs.find(args[0]);
  ZERO_ASSIGN(experts,parse_number<uint32_t>(args[2],"experts"));
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[3],"used"));
  if (logits==inputs.end()) return failure("studio: moe_top needs logits as an input");
  if (experts==0 || experts>256 || used==0 || used>16 || used>experts)
    return failure("studio: moe_top needs 1 <= used <= 16 and used <= experts <= 256");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t tokens=spec.elements;
  if (tokens*2*used*4>size || tokens*experts*4>logits->second.size())
    return failure("studio: moe_top needs elements tokens of logits and of routes");
  std::vector<char> out(size,0);
  std::vector<float> row(experts);
  std::vector<uint32_t> order(experts);
  std::vector<float> weight(used);
  for (size_t t=0;t<tokens;++t) {
    std::memcpy(row.data(),logits->second.data()+t*experts*4,experts*4);
    std::iota(order.begin(),order.end(),0u);
    std::partial_sort(order.begin(),order.begin()+used,order.end(),[&](uint32_t a,uint32_t b) {
      return row[a]>row[b] || (row[a]==row[b] && a<b);
    });
    const float top=row[order[0]];
    float total=0.f;
    for (uint32_t k=0;k<used;++k) {
      weight[k]=std::exp(row[order[k]]-top);
      total+=weight[k];
    }
    for (uint32_t k=0;k<used;++k) {
      const float w=weight[k]/total;
      const uint32_t index=order[k];
      std::memcpy(out.data()+(t*2*used+k)*4,&index,4);
      std::memcpy(out.data()+(t*2*used+used+k)*4,&w,4);
    }
  }
  return out;
}
}
