#pragma once
// --trace prefill and decode: one turn's GPU time per dispatch name, the costliest first.
#include <algorithm>
#include <format>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace zero {
// `profile` maps a dispatch name to its summed GPU time (ms) and the weight bytes it read (weight_bytes).
template <class Profile>
std::string trace_report(std::string_view phase, const Profile& profile, size_t tokens, double seconds,
                         std::string_view unit="token") {
  std::vector<std::pair<std::string_view,typename Profile::mapped_type>> rows(profile.begin(),profile.end());
  std::ranges::sort(rows,std::greater{},[](const auto& row) { return row.second.ms; });
  double gpu=0;
  for (const auto& row:rows) gpu+=row.second.ms;
  std::string out=std::format("trace {}: {} {}s, {:.3f} s wall, {:.3f} s GPU\n        ms  ms/{}      %   weight MB  dispatch\n",
      phase,tokens,unit,seconds,gpu/1000,unit);
  for (const auto& [name,cost]:rows)
    out+=std::format("{:10.2f}{:10.3f}{:7.1f}{:12.1f}  {}\n",cost.ms,tokens?cost.ms/double(tokens):0.0,gpu>0?100*cost.ms/gpu:0.0,
        double(cost.weight_bytes)/1e6,name);
  return out;
}
}
