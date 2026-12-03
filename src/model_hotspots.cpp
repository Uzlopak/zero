#include "model_hotspots.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <map>
#include <set>

namespace zero::hotspots {
Result<Attribution> attribute(std::span<const Interval> spans, double total_ms) {
  constexpr double slack = 1e-6;
  std::vector<double> edges{0.0, total_ms};
  edges.reserve(2 * spans.size() + 2);
  for (const auto& s : spans) {
    if (!(s.start_ms >= -slack && s.duration_ms >= 0 && s.start_ms + s.duration_ms <= total_ms + slack))
      return failure("dispatch timestamps fall outside their submission", ErrorCode::validation);
    edges.push_back(s.start_ms);
    edges.push_back(s.start_ms + s.duration_ms);
  }
  std::ranges::sort(edges);
  Attribution result;
  result.ms.resize(spans.size());
  std::vector<size_t> active;
  for (size_t e = 0; e + 1 < edges.size(); ++e) {
    const double from = edges[e], width = edges[e + 1] - from;
    if (!(width > 0)) continue;
    const double middle = from + width / 2;
    active.clear();
    for (size_t i = 0; i < spans.size(); ++i)
      if (spans[i].start_ms < middle && middle < spans[i].start_ms + spans[i].duration_ms) active.push_back(i);
    if (active.empty()) result.gap_ms += width;
    else {
      for (const size_t i : active) result.ms[i] += width / double(active.size());
      result.overlap_ms += width * double(active.size() - 1);
    }
  }
  return result;
}

std::string row_label(const RecordedDispatch& d) {
  const bool bank = d.shader == "inkling_moe_gate" || d.shader == "inkling_moe_gate_virtual16" || d.shader == "inkling_moe_down";
  return bank && d.indirect_buffer ? d.name + " [indirect rows]" : d.name;
}

std::string_view family(std::string_view name) {
  name = name.substr(0, name.find(" ["));
  using Entry = std::pair<std::string_view, std::string_view>;
  constexpr std::string_view embedding = "Embedding + RMSNorm", projections = "Attention projections",
      post = "QKV post (ShortConv, clip, QK-RMS)", attention = "GQA + O-proj + attention boundary",
      loop = "Rank-64 loop gates", mix = "Depth mix (outside the pairs)", route = "MoE route",
      gate = "MoE Gate/Up", down = "MoE Down", head = "LM head + softcap/greedy";
  static constexpr std::array table{
      Entry{"embedding_norm", embedding}, Entry{"embedding", embedding}, Entry{"rms", embedding},
      Entry{"attention_projections", projections}, Entry{"qkv_post", post},
      Entry{"gqa_decode", attention}, Entry{"gqa_partials", attention}, Entry{"gqa_merge_output", attention},
      Entry{"gqa", attention}, Entry{"kv_append", attention}, Entry{"attention_project", attention},
      Entry{"attention_boundary", attention},
      Entry{"depth_mix_pair", loop}, Entry{"loop_down_qkv", loop}, Entry{"loop_qkv_gate_norm", loop},
      Entry{"loop_down", loop}, Entry{"loop_gate_blend", loop}, Entry{"loop_qkv_gate_blend", loop}, Entry{"loop_gate_norm", loop},
      Entry{"depth_mix", mix}, Entry{"depth_mix_norm", mix},
      Entry{"moe router+route", route}, Entry{"moe router", route}, Entry{"moe route", route}, Entry{"moe compact", route},
      Entry{"moe_gate_up", gate}, Entry{"xmx gate and up", gate}, Entry{"split expert input", gate},
      Entry{"compact gate fallback", gate},
      Entry{"moe_down_reduce_post_residual", down}, Entry{"moe_down_reduce", down}, Entry{"moe_down", down},
      Entry{"xmx down", down}, Entry{"split expert handoff", down}, Entry{"compact down fallback", down},
      Entry{"moe_reduce_post_residual", down}, Entry{"moe_reduce", down},
      Entry{"lm_head_softcap_argmax", head}, Entry{"lm_head_softcap", head}, Entry{"greedy merge", head},
      Entry{"last_prompt_row", head}, Entry{"select_row", head}};
  const auto found = std::ranges::find(table, name, &Entry::first);
  return found == table.end() ? std::string_view("Other") : found->second;
}

Result<uint64_t> traffic_bytes(const DispatchGraph& graph, uint32_t index, uint64_t recorded,
                              const Traffic& t) {
  if (index >= graph.dispatches.size()) return failure("unknown profiled dispatch");
  const auto& d = graph.dispatches[index];
  if (d.scope >= graph.scopes.size()) return failure("unknown dispatch scope");
  const bool xmx = d.name == "xmx gate and up" || d.name == "xmx down";
  const bool bank = d.shader == "inkling_moe_gate" || d.shader == "inkling_moe_gate_decode" || d.shader == "inkling_moe_down" ||
                    d.shader == "inkling_moe_down_decode" || d.shader == "inkling_moe_down_output" || d.shader == "inkling_moe_gate_virtual16" ||
                    d.shader == "inkling_moe_down_output_virtual16";
  // Indirect row launches of a batched XMX graph: Gate/Up computes its listed
  // rows, while the Down fallback launches no groups in normal use.
  const bool indirect_rows = bank && d.indirect_buffer;
  if (indirect_rows && d.shader != "inkling_moe_gate" && d.shader != "inkling_moe_gate_virtual16") return uint64_t{0};
  const auto block = graph.scopes[d.scope].block;
  const uint64_t m = t.batch, frames = uint64_t(t.taps) + INKLING_EXPERT_PREFILL_BATCH - 1;
  uint64_t embedding_rows = 0;
  if (d.shader == "embedding_norm")
    for (const auto& use : d.buffers)
      if (use.binding == 1 && t.hidden) embedding_rows = use.bytes / t.hidden;
  // Live bytes of a binding that holds more than one submission touches.
  const auto live = [&](const DispatchBufferUse& use) -> Result<std::optional<uint64_t>> {
    const auto b = use.binding;
    const bool cache = (b == 4 || b == 5) &&
        (d.shader == "fused_gqa_decode" || d.shader == "fused_gqa_output" || d.shader == "shortconv_gqa");
    if (cache) {
      if (block < 0 || size_t(block) >= t.sliding.size() || size_t(block) >= t.kv_values.size())
        return failure("attention dispatch lacks a model block");
      const bool writes_only = d.shader == "fused_gqa_output" || d.name == "kv_append";
      const uint64_t history = uint64_t(t.position) + m;
      const uint64_t entries = writes_only ? m : t.sliding[size_t(block)] ? std::min<uint64_t>(history, t.window) : history;
      return std::optional<uint64_t>{entries * t.kv_values[size_t(block)] * sizeof(float)};
    }
    const bool ring = ((d.shader == "fused_qkv_post" || d.shader == "fused_qkv_post_decode") && (b == 4 || b == 5)) ||
        ((d.shader == "fused_attention_boundary" || d.shader == "fused_attention_boundary_prefill" ||
          d.shader == "fused_attention_boundary_prefill_staged") && b == 13) ||
        ((d.shader == "inkling_moe_down_decode" || d.shader == "inkling_moe_down_output" || d.shader == "inkling_moe_down_output_virtual16") && b == 12) ||
        (d.shader == "fused_moe_output" && b == 4);
    if (ring) return std::optional<uint64_t>{use.bytes / frames * (t.taps - 1 + m)};
    if (embedding_rows && (b == 1 || b == 2)) return std::optional<uint64_t>{use.bytes / embedding_rows * m};
    return std::optional<uint64_t>{};
  };
  std::set<uint32_t> weights;
  std::map<uint32_t, std::pair<uint64_t, bool>> buffers;  // bytes, narrowed
  for (const auto& use : d.buffers) {
    if ((bank && use.binding >= 1 && use.binding <= 4) || (xmx && use.binding == 1)) {
      weights.insert(use.buffer);
      continue;
    }
    ZERO_ASSIGN(narrowed, live(use));
    auto [slot, added] = buffers.try_emplace(use.buffer, narrowed.value_or(use.bytes), narrowed.has_value());
    // A narrowed view wins over a placeholder alias of the same buffer.
    if (!added && narrowed && !slot->second.second) slot->second = {*narrowed, true};
  }
  uint64_t total = 0;
  for (const auto& [buffer, entry] : buffers)
    if (!weights.contains(buffer)) total += entry.first;
  // recorded counts one expert's weights per routed row.
  const uint64_t expert = m && t.routes_per_token ? recorded / (m * t.routes_per_token) : 0;
  if (bank) total += indirect_rows ? uint64_t(t.direct_rows_per_layer * double(expert)) : recorded;
  if (d.name == "xmx gate and up") total += uint64_t(t.shared_experts_per_layer * double(expert));
  if (d.name == "xmx down") total += uint64_t(t.unique_experts_per_layer * double(expert));
  return total;
}
}
