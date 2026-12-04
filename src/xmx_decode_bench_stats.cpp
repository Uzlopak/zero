#include "xmx_decode_bench_stats.hpp"
#include <algorithm>
#include <cmath>
#include <vector>
namespace zero {
Result<XmxBenchStats> summarize_xmx_bench(std::span<const XmxBenchPair> pairs) {
  if (pairs.empty()) return failure("no complete benchmark pairs");
  std::vector<double> a,b,wa,wb,ratios;
  for (const auto& p:pairs) {
    for (double v:{p.baseline_gpu,p.candidate_gpu,p.baseline_wall,p.candidate_wall})
      if (!std::isfinite(v) || v<=0) return failure("invalid paired benchmark timing");
    a.push_back(p.baseline_gpu);b.push_back(p.candidate_gpu);
    wa.push_back(p.baseline_wall);wb.push_back(p.candidate_wall);
    ratios.push_back(p.candidate_gpu/p.baseline_gpu);
  }
  const auto median=[](std::vector<double>& values) {
    std::ranges::sort(values);
    const size_t middle=values.size()/2;
    return values.size()%2?values[middle]:(values[middle-1]+values[middle])/2;
  };
  XmxBenchStats out{median(a),median(b),median(wa),median(wb),median(ratios)};
  out.q1=ratios[ratios.size()/4];out.q3=ratios[3*ratios.size()/4];
  return out;
}
}
