// What `expert_lists` computes, on the plan that expert_plan and the tiling pass leave. Each expert e < n with
// plan[e] = p (p in 1..n, all distinct) moves to list slot d = n + p - 1: counts[d] and starts[d] take its count
// and start, its first counts[e] rows of order are copied to row d, and counts[e] becomes zero. counts[d+n] takes
// the count too, or counts[d+2n] when plan[256+e] marks the expert as being loaded. Experts with
// plan[e] = 0 stay where they are. Counts in [n, 4n) are zeroed before the moves; every other word keeps its input.
#include "studio/reference.hpp"
#include <cstring>
#include <vector>

namespace zero {
namespace {
std::vector<uint32_t> words_of(const std::vector<char>& bytes) {
  std::vector<uint32_t> out(bytes.size()/4);
  std::memcpy(out.data(),bytes.data(),out.size()*4);
  return out;
}
}

Result<std::vector<char>> studio_reference_expert_lists(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || args[6]!="0" || spec.outputs.size()!=3 || spec.outputs[0]!=args[1] || spec.outputs[1]!=args[2] ||
      spec.outputs[2]!=args[3])
    return failure("studio: expert_lists takes plan, counts, starts, order, n, rows, pooled 0 and outputs counts, starts, order");
  const auto plan_in=inputs.find(args[0]), counts_in=inputs.find(args[1]);
  const auto starts_in=inputs.find(args[2]), order_in=inputs.find(args[3]);
  if (plan_in==inputs.end() || counts_in==inputs.end() || starts_in==inputs.end() || order_in==inputs.end())
    return failure("studio: expert_lists needs plan, counts, starts and order as inputs");
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  ZERO_ASSIGN(rows,parse_number<uint32_t>(args[5],"rows"));
  if (spec.elements!=n) return failure("studio: expert_lists needs elements = n");
  const auto plan=words_of(plan_in->second), counts0=words_of(counts_in->second);
  const auto starts0=words_of(starts_in->second), order0=words_of(order_in->second);
  if (plan.size()<256+size_t(n) || counts0.size()<size_t(4)*n || starts0.size()<size_t(2)*n ||
      order0.size()<size_t(2)*n*rows)
    return failure("studio: expert_lists buffers are too small for n and rows");

  auto counts=counts0, starts=starts0, order=order0;
  for (uint32_t d=n;d<4*n;++d) counts[d]=0;
  std::vector<bool> taken(n,false);
  for (uint32_t e=0;e<n;++e) {
    const uint32_t p=plan[e];
    if (!p) continue;
    if (p>n || taken[p-1]) return failure("studio: expert_lists plan slots must be distinct and in 1..n");
    taken[p-1]=true;
    const uint32_t count=counts0[e];
    if (count>rows) return failure("studio: expert_lists count exceeds rows");
    const size_t d=n+p-1;
    counts[d]=count;
    counts[d+(plan[256+e]?2*n:n)]=count;
    counts[e]=0;
    starts[d]=starts0[e];
    for (uint32_t j=0;j<count;++j) order[d*rows+j]=order0[size_t(e)*rows+j];
  }

  std::vector<char> out;
  for (const auto& id:spec.outputs) {
    const auto& words=id==args[1]?counts:id==args[2]?starts:order;
    const auto* bytes=reinterpret_cast<const char*>(words.data());
    out.insert(out.end(),bytes,bytes+words.size()*4);
  }
  return out;
}
}
