#include "dispatch_analytics_mermaid.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <iomanip>
#include <numeric>

namespace zero {
namespace {
std::string number(double v) { std::ostringstream o; o << std::fixed << std::setprecision(3) << v; return o.str(); }
std::string summary(const TimingStats& s) {
  return "mean="+number(s.mean)+" median="+number(s.median)+" p95="+number(s.p95)+" n="+std::to_string(s.samples);
}
std::string xyz(const std::array<uint32_t,3>& v) {
  return "("+std::to_string(v[0])+","+std::to_string(v[1])+","+std::to_string(v[2])+")";
}
std::string traffic_label(const DispatchAnalytics& a) {
  std::string s;
  if(a.traffic) s+="<br/>modeled_bytes_read="+std::to_string(a.traffic->bytes_read)+
      " modeled_bytes_written="+std::to_string(a.traffic->bytes_written)+
      "<br/>traffic model: "+mermaid_escape(a.traffic->provenance);
  if(a.modeled_effective_gbs) s+="<br/>modeled_effective_gbs="+number(*a.modeled_effective_gbs)+" (not DRAM counter)";
  return s;
}
}
std::string mermaid_escape(std::string_view value) {
  std::string out;
  for (char c : value) {
    switch (c) {
      case '&': out += "&amp;"; break;
      case '"': out += "&quot;"; break;
      case '<': out += "&lt;"; break;
      case '>': out += "&gt;"; break;
      case '\n': case '\r': out += "<br/>"; break;
      default: out += c;
    }
  }
  return out;
}
std::string timing_label(const TimingRow& r) {
  if (!r.us.samples) return {};
  return "<br/>dispatch_us "+summary(r.us)+(r.pct_gpu ? "<br/>pct_gpu="+number(*r.pct_gpu) : "");
}
std::string geometry_label(const RecordedDispatch& d, const DispatchAnalytics* a, const AnalyticsOptions& options) {
  std::string s;
  if (d.shader.ends_with("_q8_pack") ||
      ((d.shader=="inkling_moe_gate" || d.shader=="inkling_moe_gate_pack" ||
        d.shader=="inkling_moe_down" || d.shader=="inkling_moe_down_output") &&
       (d.specialization[4]&uint32_t(INKLING_MOE_Q8_FORMAT))))
    s += "expert_weights=Q8_0; INT8 payload and FP16 scales retained<br/>";
  if (d.indirect_buffer) {
    s += "vkCmdDispatchIndirect: indirect B"+std::to_string(d.indirect_buffer)+"+"+std::to_string(d.indirect_offset);
    if (a && !a->runtime_grids.empty()) {
      s += "<br/>runtime grid=";
      for (auto grid : a->runtime_grids) s += xyz(grid)+" ";
      s += " available_samples="+std::to_string(a->runtime_grid_samples)+"/"+std::to_string(a->timing.us.samples);
    } else s += "<br/>runtime grid=unavailable";
  } else s += "vkCmdDispatch grid="+xyz(d.grid);
  const auto grids = d.indirect_buffer && a ? a->runtime_grids : std::vector<std::array<uint32_t,3>>{d.grid};
  if (!d.indirect_buffer || (a && !a->runtime_grids.empty())) {
    s += "<br/>workgroups=";
    for (auto grid : grids) s += std::to_string(uint64_t(grid[0])*grid[1]*grid[2])+" ";
  }
  if (d.workgroup[0] && d.workgroup[1] && d.workgroup[2])
    s += "<br/>wg="+xyz(d.workgroup)+" threads_per_workgroup="+
         std::to_string(uint64_t(d.workgroup[0])*d.workgroup[1]*d.workgroup[2]);
  else s += "<br/>wg=unavailable";
  if (d.subgroup) s += " subgroup="+std::to_string(*d.subgroup)+" (compiler)";
  else if (d.requested_subgroup) s += " subgroup="+std::to_string(*d.requested_subgroup)+" (requested)";
  else s += " subgroup=unavailable";
  const auto grfs = d.grfs ? d.grfs : d.registers ? std::optional(d.registers) : std::nullopt;
  s += "<br/>GRF="+(grfs ? std::to_string(*grfs) : "unavailable");
  s += " SLM_bytes="+(d.slm_bytes ? std::to_string(*d.slm_bytes) : "unavailable");
  s += " spills="+(d.spills ? std::to_string(*d.spills) : "unavailable");
  s += " fills="+(d.fills ? std::to_string(*d.fills) : "unavailable");
  if ((d.spills && *d.spills) || (d.fills && *d.fills)) s += "<br/>WARNING compiler spill/fill counts";
  if (grfs && *grfs > options.register_budget) s += "<br/>WARNING register budget exceeded";
  if (a) {
    s += timing_label(a->timing);
    if (a->timing.us.samples)
      s += "<br/>start_us median="+number(a->start_us.median)+" end_us median="+number(a->end_us.median)+" (within submission)";
    s += traffic_label(*a);
    s += cache_counter_label(*a);
  }
  return s;
}
std::string gap_label(const GraphAnalytics* a, uint32_t command) {
  if (!a || !a->available) return {};
  for (const auto& gap : a->gaps) if (gap.barrier_command == command && gap.us.sum > 0)
    return "<br/>inter_dispatch_gap_us "+summary(gap.us)+"<br/>D"+std::to_string(gap.producer)+" to D"+
        std::to_string(gap.consumer)+" boundary (not isolated barrier cost)";
  return {};
}
void timing_color(std::ostream& out, std::string_view id, const TimingRow& row, const HeatThresholds& options) {
  if (!row.pct_gpu) return;
  out << "    class " << id << ' ' << (*row.pct_gpu >= options.hot_pct ? "timeHot" :
      *row.pct_gpu >= options.warm_pct ? "timeWarm" : "timeCool") << '\n';
}
void analytics_header(std::ostream& out, const GraphAnalytics& a) {
  const auto& m = a.metadata;
  out << "  classDef timeHot fill:#f8a18b\n  classDef timeWarm fill:#ffdc97\n  classDef timeCool fill:#e4f1f5\n"
      << "  capture[\"revision=" << mermaid_escape(m.revision) << " tree=" << mermaid_escape(m.working_tree)
      << "<br/>device=" << mermaid_escape(m.device) << "<br/>mode=" << mermaid_escape(m.mode)
      << " prompt_tokens=" << m.prompt_tokens << " context=" << m.context_begin << ".." << m.context_end
      << "<br/>active_batches=";
  for (auto n : m.active_batches) out << n << ' ';
  out << "<br/>hardware reference=" << mermaid_escape(m.hardware_reference)
      << "<br/>workload=" << mermaid_escape(m.workload_id) << " graph=" << a.graph_id
      << "<br/>scope=" << mermaid_escape(m.timing_scope) << " warmup_excluded=" << m.warmup_samples;
  if (a.available) {
    auto gpu = a.gpu_pass_us; gpu.mean/=1000; gpu.median/=1000; gpu.p95/=1000;
    out << "<br/>gpu_pass_ms " << summary(gpu)
        << "<br/>" << (m.mode == "decode" ? "decode_wall_ms " : "prefill_wall_ms ") << summary(a.wall_ms)
        << "<br/>summed_dispatch_us " << summary(a.dispatch_sum_us)
        << "<br/>observed_positive_gaps_us " << summary(a.positive_gaps_us)
        << "<br/>overlapping_interval_us " << summary(a.overlap_us);
    if (a.wall_tokens_per_second) out << "<br/>wall_tok/s=" << number(*a.wall_tokens_per_second);
    out << "<br/>dispatch_us: instrumented timestamp intervals; pct_gpu=sum(dispatch_us)/sum(gpu_pass_us)*100"
        << "<br/>GPU pass sum excludes host time between submissions; gaps are within submissions";
  } else out << "<br/>timestamps unavailable; static export submits no inference";
  if (a.available) out << "<br/>heat thresholds pct_gpu: dispatch hot=" << number(a.heat.dispatch.hot_pct)
      << " warm=" << number(a.heat.dispatch.warm_pct) << "; block hot=" << number(a.heat.block.hot_pct)
      << " warm=" << number(a.heat.block.warm_pct) << "; shader hot=" << number(a.heat.shader.hot_pct)
      << " warm=" << number(a.heat.shader.warm_pct) << "; mode-aware defaults or explicit overrides; "
      << mermaid_escape(a.options.threshold_provenance)
      << "<br/>modeled_effective_gbs: algorithmic tensor traffic, not a hardware DRAM counter";
  out << "<br/>compiler resources are not runtime occupancy; traffic/counters omitted unless available\"]\n";
  cache_counter_header(out,a);
}
void analytics_extras(std::ostream& out, const DispatchGraph& g, const GraphAnalytics& a) {
  if (!a.available) return;
  out << "  subgraph shader_totals[\"Shader totals - aggregate each complete sample before statistics\"]\n";
  std::vector<std::pair<std::string,TimingRow>> shaders(a.shaders.begin(),a.shaders.end());
  std::ranges::stable_sort(shaders,{},[](const auto& s){return -s.second.us.sum;});
  for (size_t i = 0; i < shaders.size(); ++i) {
    out << "    shader" << i << "[\"" << mermaid_escape(shaders[i].first) << " invocations=" << shaders[i].second.invocations
        << " invocations/sample=" << shaders[i].second.invocations/shaders[i].second.us.samples
        << timing_label(shaders[i].second) << "\"]\n";
    timing_color(out,"shader"+std::to_string(i),shaders[i].second,a.heat.shader);
    if (i) out << "    shader" << i-1 << " ~~~ shader" << i << '\n';
  }
  out << "  end\n  subgraph block_totals[\"Logical block totals across all captured chunks\"]\n";
  int32_t previous = -1;
  for (const auto& [logical,row] : a.logical_blocks) {
    out << "    logical" << logical << "[\"logical " << logical << " invocations=" << row.invocations
        << " invocations/sample=" << row.invocations/row.us.samples << timing_label(row) << "\"]\n";
    if (previous >= 0) out << "    logical" << previous << " ~~~ logical" << logical << '\n';
    previous = logical;
    timing_color(out,"logical"+std::to_string(logical),row,a.heat.block);
  }
  out << "  end\n  subgraph top_consumers[\"Top dispatch contributors and observed gaps\"]\n";
  std::vector<uint32_t> ids;
  for (uint32_t i = 0; i < a.dispatches.size(); ++i) if (a.dispatches[i].timing.us.samples) ids.push_back(i);
  std::ranges::stable_sort(ids,{},[&](auto i){return -a.dispatches[i].timing.us.sum;});
  for (size_t i = 0; i < std::min<size_t>(5,ids.size()); ++i) {
    const auto id = ids[i];
    out << "    top" << i << "[\"D" << id << ' ' << mermaid_escape(g.dispatches[id].name)
        << "<br/>" << mermaid_escape(g.dispatches[id].shader) << timing_label(a.dispatches[id].timing)
        << traffic_label(a.dispatches[id]) << cache_counter_label(a.dispatches[id]) << "\"]\n";
    timing_color(out,"top"+std::to_string(i),a.dispatches[id].timing,a.heat.dispatch);
    if (i) out << "    top" << i-1 << " ~~~ top" << i << '\n';
  }
  auto gaps = a.gaps;
  std::ranges::stable_sort(gaps,{},[](const auto& gap){return -gap.us.sum;});
  for (size_t i = 0; i < std::min<size_t>(3,gaps.size()); ++i) if (gaps[i].us.sum > 0) {
    out << "    gap" << i << "[\"D" << gaps[i].producer << " to D" << gaps[i].consumer
        << "<br/>inter_dispatch_gap_us " << summary(gaps[i].us) << "<br/>observed boundary gap\"]\n";
    if (i) out << "    gap" << i-1 << " ~~~ gap" << i << '\n';
    else if (!ids.empty()) out << "    top" << std::min<size_t>(5,ids.size())-1 << " ~~~ gap0\n";
  }
  out << "  end\n";
}
}
