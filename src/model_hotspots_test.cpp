#include "model_hotspots.hpp"
#include "non_moe_gpu.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_weights.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>

namespace zero {
namespace {
using namespace hotspots;
void check(bool passed, std::string_view description) { test_require(passed, description); }
bool near(double a, double b) { return std::abs(a - b) < 1e-9; }

void test_attribution() {
  KernelBatch::Times timing{{5,3}, {1,2}, 10};
  check(near(test_value(timing.idle_ms()), 5), "non-MoE benchmark counts overlapping intervals only once");
  // Out of order: a lone span, two that overlap by 1 ms, and a nested one.
  const std::array<Interval, 4> spans{{{7, 2}, {0, 2}, {3, 2}, {4, 2}}};
  const auto result = test_value(attribute(spans, 10));
  check(near(result.ms[1], 2) && near(result.ms[0], 2) && near(result.ms[2], 1.5) &&
        near(result.ms[3], 1.5), "overlapped time is shared once");
  check(near(result.gap_ms, 3) && near(result.overlap_ms, 1), "gaps and overlap");
  double sum = result.gap_ms;
  for (double ms : result.ms) sum += ms;
  check(near(sum, 10), "attribution accounts for the whole submission");
  const auto nested = test_value(attribute(std::array<Interval, 3>{{{0, 6}, {1, 2}, {2, 2}}}, 6));
  check(near(nested.ms[0] + nested.ms[1] + nested.ms[2], 6) && near(nested.gap_ms, 0), "nested spans");
  check(near(test_value(attribute({}, 4)).gap_ms, 4), "an idle submission is all gap");
  check(!attribute(std::array<Interval, 1>{{{3, 2}}}, 4) &&
        !attribute(std::array<Interval, 1>{{{-1, 2}}}, 4), "spans outside the submission rejected");
}

void test_families() {
  for (const auto& [name, expected] : std::initializer_list<std::pair<const char*, const char*>>{
       {"embedding_norm", "Embedding + RMSNorm"}, {"rms", "Embedding + RMSNorm"},
       {"attention_projections", "Attention projections"}, {"qkv_post", "QKV post (ShortConv, clip, QK-RMS)"},
       {"gqa_decode", "GQA + O-proj + attention boundary"}, {"gqa_partials", "GQA + O-proj + attention boundary"},
       {"gqa_merge_output", "GQA + O-proj + attention boundary"},
       {"attention_project", "GQA + O-proj + attention boundary"},
       {"attention_boundary", "GQA + O-proj + attention boundary"},
       {"depth_mix_pair", "Rank-64 loop gates"}, {"loop_down_qkv", "Rank-64 loop gates"},
       {"loop_qkv_gate_norm", "Rank-64 loop gates"}, {"loop_down", "Rank-64 loop gates"},
       {"loop_gate_blend", "Rank-64 loop gates"}, {"loop_qkv_gate_blend", "Rank-64 loop gates"},
       {"loop_gate_norm", "Rank-64 loop gates"}, {"depth_mix", "Depth mix (outside the pairs)"},
       {"depth_mix_norm", "Depth mix (outside the pairs)"}, {"moe router+route", "MoE route"},
       {"moe router", "MoE route"}, {"moe route", "MoE route"}, {"moe compact", "MoE route"}, {"moe_gate_up", "MoE Gate/Up"}, {"xmx gate and up", "MoE Gate/Up"},
       {"split expert input", "MoE Gate/Up"}, {"compact gate fallback", "MoE Gate/Up"},
       {"moe_down_reduce_post_residual", "MoE Down"}, {"xmx down", "MoE Down"}, {"moe_down", "MoE Down"},
       {"split expert handoff", "MoE Down"}, {"compact down fallback", "MoE Down"},
       {"moe_reduce_post_residual", "MoE Down"}, {"lm_head_softcap_argmax", "LM head + softcap/greedy"},
       {"greedy merge", "LM head + softcap/greedy"}, {"last_prompt_row", "LM head + softcap/greedy"},
       {"key_dynamic_taps", "Other"}})
    check(family(name) == expected, std::string("family of ") + name);
}

void test_traffic() {
  DispatchGraph graph;
  graph.scopes = {{"b0", 0, -1, 0}, {"b1", 1, -1, 1}};
  const auto add = [&](std::string name, std::string shader, uint32_t scope,
                       std::vector<DispatchBufferUse> buffers, uint32_t indirect = 0) {
    graph.dispatches.push_back({std::move(name), std::move(shader), scope, 8, {1, 1, 1}, std::move(buffers), indirect, 0});
  };
  Traffic t;
  t.batch = 1; t.position = 9; t.hidden = 64; t.window = 4; t.taps = 4; t.routes_per_token = 8;
  t.sliding = {true, false}; t.kv_values = {32, 32}; t.unique_experts_per_layer = 12;
  constexpr uint64_t frames = 4 - 1 + 64;
  // Rebound placeholders count once.
  add("depth_mix", "fused_depth", 0, {{1, 0, 100, false}, {1, 1, 100, false}, {2, 7, 40, true}});
  // 3 embedding rows: one is read, with its Q8 scales.
  add("embedding_norm", "embedding_norm", 0, {{3, 1, 3 * 64, false}, {4, 2, 3 * 4, false}, {5, 3, 256, true}});
  // Sliding layer: 4 cached positions; global layer: all 10.
  add("gqa_decode", "fused_gqa_decode", 0, {{6, 4, 4096, true}, {7, 5, 4096, true}});
  add("gqa_decode", "fused_gqa_decode", 1, {{6, 4, 4096, true}, {7, 5, 4096, true}});
  add("gqa_merge_output", "fused_gqa_output", 0, {{6, 4, 4096, true}, {7, 5, 4096, true}});
  // A ring reads three old frames and writes one; an alias does not count again.
  add("qkv_post", "fused_qkv_post", 0, {{8, 4, frames * 128, true}, {8, 11, frames * 128, false}});
  add("moe_gate_up", "inkling_moe_gate", 0, {{9, 1, 5000, false}, {10, 2, 5000, false}, {11, 0, 256, false}});
  const auto bytes = [&](uint32_t i, uint64_t recorded = 0) { return test_value(traffic_bytes(graph, i, recorded, t)); };
  check(bytes(0) == 140, "unique bound bytes");
  check(bytes(1) == 64 + 4 + 256, "one embedding row");
  check(bytes(2) == 2 * 4 * 32 * 4 && bytes(3) == 2 * 10 * 32 * 4, "KV window and global history");
  check(bytes(4) == 2 * 1 * 32 * 4, "merge writes one new position");
  check(bytes(5) == 4 * 128, "live ShortConv frames");
  graph.dispatches[5].shader = "fused_qkv_post_decode";
  check(bytes(5) == 4 * 128, "decode QKV counts only live ShortConv frames");
  check(bytes(6, 800) == 800 + 256, "selected expert weights replace the banks");
  // Batched XMX: Gate/Up loads shared experts on XMX and one per direct row;
  // Down loads every selected expert, and its idle row fallback nothing.
  t.batch = 4;
  t.shared_experts_per_layer = 7;
  t.direct_rows_per_layer = 5;
  add("xmx gate and up", "inkling_moe_xmx_gate", 0, {{9, 1, 5000, false}, {11, 0, 1024, false}}, 12);
  add("moe_gate_up", "inkling_moe_gate", 0, {{9, 1, 5000, false}, {11, 0, 1024, false}}, 13);
  add("xmx down", "inkling_moe_xmx_down", 0, {{9, 1, 5000, false}, {11, 0, 1024, false}}, 12);
  add("moe_down", "inkling_moe_down", 0, {{9, 1, 5000, false}, {11, 0, 1024, false}}, 13);
  check(bytes(7, 0) == 1024, "XMX weights come from the fallback's per-expert size");
  check(bytes(8, 100 * 32) == 1024 + 5 * 100, "direct Gate/Up rows load one expert each");
  check(bytes(7, 100 * 32) == 1024 + 7 * 100, "XMX Gate/Up loads the shared experts");
  check(bytes(9, 100 * 32) == 1024 + 12 * 100, "XMX Down loads every selected expert");
  check(bytes(10, 100 * 32) == 0, "an idle Down fallback has no traffic");
  check(!traffic_bytes(graph, 99, 0, t), "unknown dispatch rejected");
  check(row_label(graph.dispatches[8]) == "moe_gate_up [indirect rows]" &&
        row_label(graph.dispatches[6]) == "moe_gate_up" && row_label(graph.dispatches[7]) == "xmx gate and up" &&
        family("moe_gate_up [indirect rows]") == "MoE Gate/Up", "indirect row launches are labelled apart");
}

// A real graph must be fully classified and add up to the profiled total.
void test_measure() {
  using namespace model_runner_test;
  const auto file = open_fixture(32);
  const auto config = test_value(ModelConfig::create(file));
  auto runner = test_value(ModelRunner::create(file, 32, ModelRunner::Speculation::ngram, 4,
                          ModelRunner::DraftRouting::top_two, unpadded_vocab));
  const std::array<uint32_t, 8> prompt{7, 13, 4, 19, 2, 23, 7, 28};
  test_value(runner.prefill(prompt));
  for (uint32_t batch : {1u, 4u}) {
    const auto start = runner.position();
    const auto report = test_value(measure(runner, config, batch, 3, 1, [&]() -> Status {
      if (batch == 1) { ZERO_CHECK(runner.forward(3)); return {}; }
      const std::array<uint32_t, 4> proposal{3, 5, 9, 11};
      const auto position = runner.position();
      ZERO_CHECK(runner.verify(proposal));
      return runner.rewind(position);
    }));
    check(report.steps == 3 && report.batch == batch && report.first_position >= start &&
          report.wall_ms > 0 && report.gpu_ms > 0 && report.profiled_gpu_ms > 0, "measurement summary");
    check(batch == 1 ? runner.position() == start + 8 : runner.position() == start, "measured step count");
    double kernels = report.gap_ms, families = report.gap_ms;
    for (const auto& row : report.kernels) { kernels += row.ms; check(row.registers > 0, "register count"); }
    for (const auto& row : report.families) {
      families += row.ms;
      check(row.name != "Other" || row.detail.find("taps") != std::string::npos, "unclassified: " + row.detail);
    }
    check(std::abs(kernels - report.profiled_gpu_ms) < 1e-6 &&
          std::abs(families - report.profiled_gpu_ms) < 1e-6, "rows plus gap equal the GPU time");
    check(std::ranges::is_sorted(report.kernels, std::ranges::greater{}, &Row::ms) &&
          std::ranges::is_sorted(report.families, std::ranges::greater{}, &Row::ms), "slowest first");
    check(report.unique_experts_per_layer > 0 && report.unique_experts_per_layer <= experts,
          "unique experts per layer");
    check(report.host_max_ms >= report.host_median_ms, "host time distribution");
    const auto text = render(report);
    check(text.find("M=" + std::to_string(batch)) != text.npos && text.find("gap") != text.npos &&
          text.find("GRF") != text.npos, "rendered report");
  }
  check(!measure(runner, config, 2, 3, 1, []() -> Status { return {}; }) &&
        !measure(runner, config, 1, 0, 1, []() -> Status { return {}; }), "invalid measurements rejected");
}
}

bool run_model_hotspots_tests() {
  test_attribution();
  test_families();
  test_traffic();
  test_measure();
  std::cout << "PASS model_hotspots attribution, families, traffic model and measured M=1/M=4 graphs\n";
  return true;
}
}
