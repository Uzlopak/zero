#include "test_support.hpp"
#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_sampling.hpp"
#include "model_speculative.hpp"
#include "dispatch_graph.hpp"

#include "block_reference.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>
#include <numeric>
#include <unordered_map>
#include <utility>

namespace zero {
namespace {
using namespace model_runner_test;
using Vector = std::vector<float>;
using Floats = std::span<const float>;

constexpr uint32_t kv_width = head_dim * kv_heads;
constexpr float tolerance = 1e-2f;
constexpr std::array<uint32_t, 8> tokens{7, 13, 4, 19, 2, 23, 7, 28};
static_assert(tokens.size() == context);

float dot(Floats x, Floats y) {
  return std::inner_product(x.begin(), x.end(), y.begin(), 0.0f);
}

Vector project(Floats weights, Floats x) {
  Vector out(weights.size() / x.size());
  for (size_t row = 0; row < out.size(); ++row)
    out[row] = dot(weights.subspan(row * x.size(), x.size()), x);
  return out;
}

void rms(std::span<float> x, Floats gain = {}) {
  const float inverse = 1.0f / std::sqrt(dot(x, x) / float(x.size()) + epsilon);
  for (size_t i = 0; i < x.size(); ++i) x[i] *= inverse * (gain.empty() ? 1.0f : gain[i]);
}

void clip_heads(Vector& x, uint32_t width, float maximum, float position_scale, Floats gain = {}) {
  for (size_t first = 0; first < x.size(); first += width) {
    auto head = std::span(x).subspan(first, width);
    if (!gain.empty())
      for (size_t i = 0; i < width; ++i) head[i] *= gain[first + i];
    const float scale = position_scale * maximum / std::max(maximum, std::sqrt(dot(head, head)));
    for (auto& value : head) value *= scale;
  }
}

float sigmoid(float x) { return 1.0f / (1.0f + std::exp(-x)); }

void add(Vector& x, Floats y) {
  for (size_t i = 0; i < x.size(); ++i) x[i] += y[i];
}

Vector depth_mix(Floats cur, const std::vector<Vector>& blocks, Floats queries) {
  auto states = blocks;
  states.emplace_back(cur.begin(), cur.end());
  for (auto& x : states) rms(x);

  Vector out(queries.size());
  for (size_t first = 0; first < queries.size(); first += hidden) {
    const auto query = queries.subspan(first, hidden);
    Vector scores;
    scores.reserve(states.size());
    for (const auto& x : states) scores.push_back(dot(query, x) / std::sqrt(float(hidden)));
    const float max = *std::ranges::max_element(scores);
    for (float& score : scores) score = std::exp(score - max);
    const float total = std::accumulate(scores.begin(), scores.end(), 0.0f);
    for (size_t i = 0; i < states.size(); ++i)
      for (size_t channel = 0; channel < hidden; ++channel)
        out[first + channel] += (scores[i] / total) * states[i][channel];
  }
  return out;
}

Vector short_conv(Floats input, Floats weights, Vector& history, Floats dynamic = {}) {
  Vector output(input.size()), next(history.size());
  test_ok(shortconv_reference(1, uint32_t(input.size()), taps, input, weights, history, output, next,
                      dynamic.empty() ? 0u : kv_heads, dynamic));
  history = std::move(next);
  return output;
}

enum Conv { Key, Value, Attention, FeedForward };

struct Slot {
  // Store full chronological histories so the oracle's layout is independent of SWA rings.
  Vector keys, values;
  std::array<Vector, 4> conv{Vector((taps - 1) * kv_width), Vector((taps - 1) * kv_width),
                             Vector((taps - 1) * hidden), Vector((taps - 1) * hidden)};
};

class Oracle {
 public:
  explicit Oracle(const GgufFile& file, uint32_t positions = context) {
    for (const auto& tensor : file.tensors())
      weights_.emplace(tensor.name, decode_fixture_tensor(file, tensor));
    for (auto& slot : state_) {
      slot.keys.resize(size_t(positions) * kv_width);
      slot.values.resize(slot.keys.size());
    }
  }

  Vector forward(uint32_t token, uint32_t position) {
    const auto row = tensor("token_embd.weight").subspan(token * hidden, hidden);
    Vector current(row.begin(), row.end());
    rms(current, tensor("token_embd_norm.weight"));

    std::vector<Vector> blocks;
    for (uint32_t layer = 0; layer < loop_start; ++layer)
      current = layer_step(layer, layer, position, std::move(current), blocks);

    const auto prelude = current;
    const auto prelude_blocks = blocks;
    for (uint32_t pass = 0; pass < passes; ++pass) {
      Vector bank_output;
      std::vector<Vector> bank_blocks;
      if (pass > 0) {
        // Exclude the first core boundary because it is the shared prelude.
        bank_blocks.assign(blocks.begin() + prelude_blocks.size() + 1, blocks.end());
        bank_output = std::move(current);
        current = prelude;
        blocks = prelude_blocks;
      }
      for (uint32_t layer = loop_start; layer < loop_end; ++layer) {
        const uint32_t slot = pass == 0 ? layer :
            layers + (pass - 1) * (loop_end - loop_start) + layer - loop_start;
        const auto messages = pass == 0 ? Vector{} :
            depth_mix(bank_output, bank_blocks, weight(layer, "loop_msg_query"));
        current = layer_step(layer, slot, position, std::move(current), blocks, messages);
      }
    }

    for (uint32_t layer = loop_end; layer < layers; ++layer)
      current = layer_step(layer, layer, position, std::move(current), blocks);

    auto output = depth_mix(current, blocks, tensor("output_res_query.weight"));
    rms(output, tensor("output_norm.weight"));
    auto logits = project(tensor("output.weight"), output);
    logits.resize(unpadded_vocab);
    for (float& logit : logits) logit = logit_cap * std::tanh(logit / logit_cap);
    return logits;
  }

 private:
  Floats tensor(const std::string& name) const {
    const auto found = weights_.find(name);
    test_require(found != weights_.end(), "Missing oracle tensor " + name);
    return found->second;
  }

  static std::string layer_tensor(uint32_t layer, std::string_view name, std::string_view suffix) {
    return "blk." + std::to_string(layer) + '.' + std::string(name) + '.' + std::string(suffix);
  }

  Floats weight(uint32_t layer, std::string_view name, std::string_view suffix = "weight") const {
    return tensor(layer_tensor(layer, name, suffix));
  }

  Floats expert_scales(uint32_t layer, std::string_view name) const {
    static constexpr auto unit_scales = [] {
      std::array<float, experts> values;
      values.fill(1.0f);
      return values;
    }();
    const auto found = weights_.find(layer_tensor(layer, name, "scale"));
    return found == weights_.end() ? Floats(unit_scales) : Floats(found->second);
  }

  void control(uint32_t layer, std::string_view branch, Floats message, Vector& input) const {
    const auto prefix = "loop_" + std::string(branch) + "_ctrl_";
    Vector combined = input;
    rms(combined);
    Vector normalized_message(message.begin(), message.end());
    rms(normalized_message);
    combined.insert(combined.end(), normalized_message.begin(), normalized_message.end());
    const auto compressed = project(weight(layer, prefix + "down"), combined);
    const auto gain = project(weight(layer, prefix + "gain"), compressed);
    const auto forget = project(weight(layer, prefix + "forget"), compressed);
    for (size_t i = 0; i < hidden; ++i)
      input[i] = (1.0f - std::tanh(forget[i])) * input[i] + std::tanh(gain[i]) * message[i];
  }

  Vector moe(uint32_t layer, Floats input) const {
    auto probabilities = project(weight(layer, "ffn_gate_inp"), input);
    for (float& p : probabilities) p = sigmoid(p);
    Vector scores = probabilities;
    add(scores, weight(layer, "exp_probs_b", "bias"));
    std::array<uint32_t, experts> order;
    std::iota(order.begin(), order.end(), 0u);
    std::ranges::sort(order, [&](uint32_t a, uint32_t b) {
      return scores[a] == scores[b] ? a < b : scores[a] > scores[b];
    });
    const auto selected = std::span(order).first<top>();
    float total = 0.0f;
    for (auto expert : selected) total += probabilities[expert];
    const auto gate_up = weight(layer, "ffn_gate_up_exps");
    const auto down = weight(layer, "ffn_down_exps");
    const auto gate_up_scale = expert_scales(layer, "ffn_gate_up_exps");
    const auto down_scale = expert_scales(layer, "ffn_down_exps");

    Vector out(hidden);
    for (auto expert : selected) {
      const size_t gate_up_stride = 2 * intermediate * hidden;
      const auto projected = project(gate_up.subspan(expert * gate_up_stride, gate_up_stride), input);
      std::array<float, intermediate> activated;
      for (size_t i = 0; i < intermediate; ++i) {
        const float gate = projected[i] * gate_up_scale[expert];
        const float up = projected[intermediate + i] * gate_up_scale[expert];
        activated[i] = situ_beta * std::tanh(gate / situ_beta) * sigmoid(gate) *
                       situ_linear_beta * std::tanh(up / situ_linear_beta);
      }
      const size_t down_stride = hidden * intermediate;
      const auto output = project(down.subspan(expert * down_stride, down_stride), activated);
      const float scale = down_scale[expert] * expert_scale * probabilities[expert] / total;
      for (size_t i = 0; i < hidden; ++i) out[i] += scale * output[i];
    }
    return out;
  }

  Vector attend(uint32_t layer, uint32_t position, bool sliding, Slot& slot,
                const std::array<Vector, 3>& input) const {
    auto w = [&](std::string_view name) { return weight(layer, name); };
    auto q = project(w("attn_q"), input[0]);
    auto k = short_conv(project(w("attn_k"), input[1]), w("attn_k_conv"), slot.conv[Key],
                        sliding ? Vector{} : project(w("attn_k_conv_proj"), input[1]));
    auto v = short_conv(project(w("attn_v"), input[2]), w("attn_v_conv"), slot.conv[Value],
                        sliding ? Vector{} : project(w("attn_v_conv_proj"), input[2]));
    auto relative = project(w("attn_rel"), input[0]);
    const float tau = sliding ? 1.0f :
        1.0f + log_alpha * std::log(std::max(1.0f, float(position + 1) / log_floor));
    clip_heads(q, head_dim, qk_clip, tau, w("attn_q_clip"));
    clip_heads(k, head_dim, qk_clip, 1.0f);
    clip_heads(relative, relative_width, relative_clip, tau, w("attn_rel_clip"));
    for (size_t first = 0; first < v.size(); first += head_dim)
      rms(std::span(v).subspan(first, head_dim));

    const auto sink = project(w("attn_sink_proj"), input[0]);
    Vector out(q.size());
    const auto capacity = uint32_t(slot.keys.size() / kv_width);
    test_ok(gqa_reference(1, head_dim, heads, kv_heads, position, capacity, sliding ? window : 0,
                  relative_width, sliding ? window : relative_extent, q, k, v, out,
                  slot.keys, slot.values, relative, w("attn_rel_bias"), sink));
    std::ranges::copy(k, slot.keys.begin() + position * kv_width);
    std::ranges::copy(v, slot.values.begin() + position * kv_width);

    const auto gate = project(w("attn_gate"), input[0]);
    for (size_t i = 0; i < out.size(); ++i) out[i] *= sigmoid(gate[i]);
    return short_conv(project(w("attn_output"), out), w("attn_post_conv"), slot.conv[Attention]);
  }

  Vector layer_step(uint32_t layer, uint32_t slot_index, uint32_t position, Vector current,
                    std::vector<Vector>& blocks, Floats messages = {}) {
    const bool sliding = layer % block_size != block_size - 1;
    auto& slot = state_[slot_index];
    const auto mixed = layer == 0 ? current :
        depth_mix(current, blocks, weight(layer, "attn_res_query"));
    constexpr std::array branches{"q", "k", "v"};
    std::array<Vector, 3> input;
    for (size_t i = 0; i < input.size(); ++i) {
      const auto row = Floats(mixed).subspan(sliding ? 0 : i * hidden, hidden);
      input[i].assign(row.begin(), row.end());
      if (!messages.empty()) control(layer, branches[i], messages.subspan(i * hidden, hidden), input[i]);
      const std::string norm = sliding ? "attn_norm" : std::string("attn_") + branches[i] + "_inp_norm";
      rms(input[i], weight(layer, norm));
    }

    auto attention = attend(layer, position, sliding, slot, input);
    if (layer % block_size == 0) blocks.push_back(std::move(current));
    else add(attention, current);

    auto ffn = depth_mix(attention, blocks, weight(layer, "ffn_res_query"));
    if (!messages.empty()) control(layer, "ffn", messages.subspan(3 * hidden, hidden), ffn);
    rms(ffn, weight(layer, "ffn_norm"));
    auto output = short_conv(moe(layer, ffn), weight(layer, "ffn_post_conv"), slot.conv[FeedForward]);
    add(attention, output);
    return attention;
  }

  std::unordered_map<std::string, Vector> weights_;
  std::array<Slot, slots> state_;
};

void check_position(const ModelRunner& runner, uint32_t expected, std::string_view scenario) {
  if (runner.position() != expected)
    test_require(false, std::string(scenario) + " position=" +
                             std::to_string(runner.position()) + " expected=" + std::to_string(expected));
}

template<class Submit>
void check_rejected(const ModelRunner& runner, Submit submit, std::string_view scenario) {
  const auto position = runner.position();
  const auto result = submit();
  test_require(!result && result.error().code == ErrorCode::invalid_argument,
               std::string(scenario) + " was accepted");
  check_position(runner, position, scenario);
}

float check_logits(Floats actual, Floats expected, std::string_view scenario) {
  if (actual.size() != expected.size())
    test_require(false, std::string(scenario) + " logits=" + std::to_string(actual.size()) +
                             " expected=" + std::to_string(expected.size()));
  float max_error = 0.0f;
  for (size_t i = 0; i < actual.size(); ++i) {
    const float error = std::abs(actual[i] - expected[i]);
    if (!std::isfinite(error) || error >= tolerance)
      test_require(false, std::string(scenario) + " logit[" + std::to_string(i) + "]=" +
                               std::to_string(actual[i]) + " expected=" + std::to_string(expected[i]) +
                               " abs_error=" + std::to_string(error));
    max_error = std::max(max_error, error);
  }
  return max_error;
}

struct StepLogits {
  Vector cpu, m1;
};
using Baseline = std::array<StepLogits, tokens.size()>;

double check_routes(const ModelRunner& runner, std::string_view scenario) {
  const double active = runner.mean_active_experts();
  if (active != top)
    test_require(false, std::string(scenario) + " mean_active_experts=" + std::to_string(active) +
                             " expected=" + std::to_string(top));
  return active;
}

Baseline check_forward(const GgufFile& file) {
  Oracle oracle(file);
  auto runner = test_value(ModelRunner::create(file, context));
  runner.enable_profile();
  if (runner.state_slots() != slots)
    test_require(false, "forward initial slots=" + std::to_string(runner.state_slots()) +
                             " expected=" + std::to_string(slots));
  check_position(runner, 0, "forward initial state");

  Baseline baseline;
  float max_error = 0.0f;
  for (uint32_t position = 0; position < tokens.size(); ++position) {
    if (position == 3)
      check_rejected(runner, [&] { return runner.forward(unpadded_vocab); }, "forward token in vocabulary padding");
    const bool want_logits = position != 1 && position != 4;
    auto& step = baseline[position];
    step.cpu = oracle.forward(tokens[position], position);
    const auto actual = want_logits ? test_value(runner.forward(tokens[position])) : test_value(runner.forward(tokens[position], false));
    const auto scenario = "forward token=" + std::to_string(tokens[position]) +
                          " at position=" + std::to_string(position);
    check_position(runner, position + 1, scenario);
    const Floats expected = want_logits ? Floats(step.cpu) : Floats{};
    max_error = std::max(max_error, check_logits(actual, expected, scenario));
    if (want_logits) step.m1.assign(actual.begin(), actual.end());
  }
  check_rejected(runner, [&] { return runner.forward(tokens.back()); }, "forward token beyond full context");
  const auto active = check_routes(runner, "forward");
  const auto profile = runner.profile();
  if (profile.entries.empty() || !profile_timestamps_sane(profile))
    test_require(false, "GPU profile timestamps are not monotonic or do not fit the total pass");
  std::cout << "PASS model_runner timestamp sanity entries=" << profile.entries.size()
            << " total_gpu_ms=" << profile.total_ms << '\n';
  std::cout << "PASS model_runner forward slots=" << runner.state_slots() << " tokens=" << tokens.size()
            << " mean_active_experts=" << active << " max_abs_err=" << max_error << '\n';
  return baseline;
}

void check_logit_parity(Floats actual, const StepLogits& expected, std::string_view scenario) {
  check_logits(actual, expected.cpu, std::string(scenario) + " vs CPU");
  check_logits(actual, expected.m1, std::string(scenario) + " vs M=1");
}

void check_step(const ModelRunner& runner, Floats actual, uint32_t next_position,
                std::span<const StepLogits> baseline, std::string_view scenario) {
  check_position(runner, next_position, scenario);
  check_logit_parity(actual, baseline[next_position - 1], scenario);
}

size_t greedy_token(Floats logits) {
  return std::ranges::max_element(logits) - logits.begin();
}

void check_full_prefill(const GgufFile& file, const Baseline& baseline) {
  auto runner = test_value(ModelRunner::create(file, context));
  const auto actual = test_value(runner.prefill(tokens));
  check_step(runner, actual, context, baseline, "eight-token prefill");
  const auto greedy = greedy_token(actual);
  const auto cpu = greedy_token(baseline.back().cpu);
  const auto m1 = greedy_token(baseline.back().m1);
  if (greedy != cpu || greedy != m1)
    test_require(false, "eight-token prefill greedy token=" + std::to_string(greedy) +
                             " CPU=" + std::to_string(cpu) + " M=1=" + std::to_string(m1));
  check_routes(runner, "eight-token prefill");
}

void check_partial_prefill(const GgufFile& file, const Baseline& baseline) {
  auto runner = test_value(ModelRunner::create(file, context));
  const std::span input(tokens);
  check_step(runner, test_value(runner.forward(input[0])), 1, baseline, "decode before prefill");
  check_rejected(runner, [&] { return runner.prefill({}); }, "empty prefill");
  const std::array invalid{input.back(), unpadded_vocab};
  check_rejected(runner, [&] { return runner.prefill(invalid); }, "prefill with a padded token after a valid token");

  // Positions 1–3 cross the SWA and ShortConv history boundaries with state from forward().
  const auto prefix = test_value(runner.prefill(input.subspan(1, 3), false));
  check_position(runner, 4, "prefill without logits");
  check_logits(prefix, {}, "prefill without logits");
  check_step(runner, test_value(runner.prefill(input.subspan(4, 2))), 6, baseline, "prefill from wrapped history");

  check_step(runner, test_value(runner.forward(input[6])), 7, baseline, "decode after prefill");
  check_rejected(runner, [&] { return runner.prefill(input.last<2>()); }, "prefill beyond remaining context");
  check_step(runner, test_value(runner.forward(input[7])), 8, baseline, "decode after rejected prefill");
  check_routes(runner, "mixed prefill and decode");
}

constexpr uint32_t speculative_context = 13;

void check_failed_submission() {
  const auto file=open_fixture(32);
  auto runner=test_value(ModelRunner::create(file,32,ModelRunner::Speculation::batched));
  test_value(runner.verify(tokens));
  runner.on_submit([]()->Status { return failure("injected target callback failure",ErrorCode::validation); });
  auto failed=runner.verify(tokens);
  test_require(!failed && failed.error().message=="injected target callback failure","callback error was not returned");
  runner.on_submit({});
  test_require(runner.position()==8,"failed target call committed a logical position");
  test_require(!runner.rewind(0),"failed target execution retained a stale rewind permission");
  test_require(!runner.forward(tokens[0]) && !runner.verify(tokens) && !runner.prefill(tokens),
               "faulted target runner allowed inference on mutated cache history");
  test_require(runner.greedy_tokens(vocab).empty(),"faulted runner published stale greedy IDs");

  auto draft=test_value(ModelRunner::create(file,32,ModelRunner::Speculation::batched));
  test_ok(draft.draft_prefill(tokens));
  test_ok(draft.draft_prefill(tokens));
  draft.on_submit([]()->Status { return failure("injected draft callback failure",ErrorCode::validation); });
  auto draft_failed=draft.draft_forward(tokens[0]);
  test_require(!draft_failed,"draft callback error was not returned");
  draft.on_submit({});
  test_require(!draft.rewind_draft(8) && !draft.draft_forward(tokens[0]) && !draft.draft_prefill(tokens),
               "faulted draft runner reused overwritten rolling history");
  test_require(!draft.forward(tokens[0]),"failed draft execution allowed target reuse");
}

std::vector<StepLogits> speculative_baseline(const GgufFile& file, std::span<const uint32_t> input) {
  Oracle oracle(file, speculative_context);
  auto control = test_value(ModelRunner::create(file, speculative_context));
  std::vector<StepLogits> baseline;
  baseline.reserve(input.size());
  for (uint32_t position = 0; position < input.size(); ++position) {
    auto cpu = oracle.forward(input[position], position);
    const auto m1 = test_value(control.forward(input[position]));
    check_logits(m1, cpu, "speculative M=1 control at position=" + std::to_string(position));
    baseline.push_back({std::move(cpu), Vector(m1.begin(), m1.end())});
  }
  return baseline;
}

void check_verify_rows(ModelRunner& runner, std::span<const uint32_t> input,
                       std::span<const StepLogits> baseline, std::string_view scenario) {
  const auto start = runner.position();
  const auto actual = test_value(runner.verify(input));
  check_position(runner, start + uint32_t(input.size()), scenario);
  const auto stride = runner.logits_stride();
  if (stride != vocab || actual.size() != input.size() * stride)
    test_require(false, std::string(scenario) + " logits=" + std::to_string(actual.size()) +
                             " stride=" + std::to_string(stride) + " expected " +
                             std::to_string(input.size()) + " rows of " + std::to_string(vocab));
  for (size_t row = 0; row < input.size(); ++row)
    check_logit_parity(actual.subspan(row * stride, unpadded_vocab), baseline[start + row],
                       std::string(scenario) + " at position=" + std::to_string(start + row));
}

void check_speculative_rollback(const GgufFile& file) {
  constexpr std::array<uint32_t, speculative_context> committed{7, 13, 4, 19, 2, 23, 7, 28, 16, 9, 25, 1, 14};
  constexpr uint32_t prefix = 5, accepted = 7;
  constexpr std::array<uint32_t, 6> rejected{3, 24, 12, 6, 21, 11};
  auto tentative = committed;
  std::ranges::copy(rejected, tentative.begin() + accepted);
  const std::span input(committed);
  const auto committed_baseline = speculative_baseline(file, committed);
  const auto tentative_baseline = speculative_baseline(file, tentative);

  auto runner = test_value(ModelRunner::create(file, speculative_context, ModelRunner::Speculation::batched));
  test_ok(runner.warmup(27));
  check_position(runner, 0, "warmup on an empty sequence");
  check_step(runner, test_value(runner.prefill(input.first<prefix>())), prefix, committed_baseline, "speculative prefix");
  // Positions 5–12 cross both retained rings. A full rewind must retain the prefix.
  const auto proposal = std::span(tentative).subspan(prefix);
  check_verify_rows(runner, proposal, tentative_baseline, "M=8 verify");
  check_rejected(runner, [&] { return runner.rewind(prefix - 1); }, "rewind by nine positions");
  test_ok(runner.rewind(prefix));
  check_position(runner, prefix, "rewind by eight positions");
  check_verify_rows(runner, proposal, tentative_baseline, "M=8 verify after full rollback");

  test_ok(runner.rewind(accepted));
  check_position(runner, accepted, "accept two tentative tokens");
  check_verify_rows(runner, input.subspan(accepted), committed_baseline, "M=6 verify with replacement tokens");

  test_ok(runner.rewind(speculative_context - 1));
  check_position(runner, speculative_context - 1, "rewind to wrapped history");
  check_step(runner, test_value(runner.forward(input.back())), speculative_context, committed_baseline,
             "decode from wrapped history");
  check_routes(runner, "speculative rollback after warmup");
}

void check_speculative_rounds(const GgufFile& file, std::optional<double> top_p) {
  constexpr uint32_t generated = 9;
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  std::mt19937_64 rng(37);
  using Speculation = ModelRunner::Speculation;
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, top_p ? Speculation::scalar : Speculation::batched,
                     INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, top_p ? 0u : unpadded_vocab));
  const auto expected_prompt = test_value(serial.prefill(prefix));
  const auto actual_prompt = test_value(runner.prefill(prefix));
  if (top_p && !std::ranges::equal(expected_prompt, actual_prompt))
    test_require(false, "Sampled speculative prefill changed the scalar-head logits");
  check_logits(actual_prompt, expected_prompt, "speculative prompt parity");
  if (!top_p && test_value(model_cli_detail::greedy_token(actual_prompt, runner)) !=
                    test_value(model_cli_detail::greedy_token(expected_prompt)))
    test_require(false, "Speculative prompt stored the wrong GPU token");
  test_ok(runner.draft_prefill(prefix));
  auto pending = uint32_t(test_value(model_cli_detail::greedy_token(expected_prompt)));
  for (uint32_t count = 1; count < generated;) {
    const auto k = std::min(5u, generated - count - 1);
    const auto round = test_value(speculate(runner, pending, k, unpadded_vocab, top_p, rng));
    if (round.proposed != k || round.accepted > k || round.tokens.size() != round.accepted + 1)
      test_require(false, "Speculative round returned an invalid prefix");
    for (const auto token : round.tokens) {
      pending = uint32_t(test_value(model_cli_detail::greedy_token(test_value(serial.forward(pending)))));
      if (uint32_t(token) != pending)
        test_require(false, "Speculative generation diverged from the scalar target");
      ++count;
    }
    check_position(runner, serial.position(), "accepted speculative generation");
  }
}

void check_ngram_verification(const GgufFile& file, std::optional<double> top_p) {
  using Speculation = ModelRunner::Speculation;
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  std::mt19937_64 serial_rng(194), ngram_rng(194);
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, top_p ? Speculation::disabled : Speculation::ngram,
                    INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, top_p ? 0u : unpadded_vocab));
  size_t submissions = 0;
  runner.on_submit([&] { ++submissions; return Status{}; });
  const auto pending = test_value(model_cli_detail::sample(test_value(serial.prefill(prefix)), top_p, serial_rng));
  const auto logits = test_value(runner.prefill(prefix));
  const auto first = top_p ? test_value(model_cli_detail::sample(logits, top_p, ngram_rng))
                           : test_value(model_cli_detail::greedy_token(logits, runner));
  if (first != pending) test_require(false, "N-gram setup diverged from serial prefill");
  std::array<int32_t, 4> expected{};
  auto token = pending;
  for (auto& next : expected) {
    next = test_value(model_cli_detail::sample(test_value(serial.forward(token)), top_p, serial_rng));
    token = next;
  }
  const std::array<uint32_t, 5> proposals{uint32_t(expected[0]), uint32_t(expected[1]), uint32_t(expected[2]),
                                        (uint32_t(expected[3]) + 1) % unpadded_vocab, 0};
  const auto round = test_value(verify_ngram(runner, pending, proposals, unpadded_vocab, top_p, ngram_rng));
  if (round.accepted != 3 || !std::ranges::equal(round.tokens, expected) || ngram_rng != serial_rng)
    test_require(false, "N-gram verification changed the accepted prefix or replacement");
  check_position(runner, serial.position(), "n-gram rollback");
  const auto no_proposal = test_value(verify_ngram(runner, token, {}, unpadded_vocab, top_p, ngram_rng));
  if (no_proposal.tokens.size() != 1 ||
      no_proposal.tokens.front() != test_value(model_cli_detail::sample(test_value(serial.forward(token)), top_p, serial_rng)))
    test_require(false, "N-gram decode with no match diverged from serial");
  const size_t expected_submissions = top_p ? 6u : 3u;
  if (submissions != expected_submissions)
    test_require(false, "Submission callback did not run once per graph");
  if (top_p) return;

  // Accept one proposal, then use the correction as the next input. The
  // correction is in an earlier GPU result row than the rejected suffix.
  const uint32_t next = no_proposal.tokens.front();
  const auto first_accepted = test_value(model_cli_detail::greedy_token(test_value(serial.forward(next)).first(unpadded_vocab)));
  const auto correction = test_value(model_cli_detail::greedy_token(test_value(serial.forward(first_accepted)).first(unpadded_vocab)));
  const std::array<uint32_t, 3> partial{uint32_t(first_accepted), (uint32_t(correction) + 1) % unpadded_vocab, 0};
  const auto rejected = test_value(verify_ngram(runner, next, partial, unpadded_vocab, top_p, ngram_rng));
  if (rejected.accepted != 1 || !std::ranges::equal(rejected.tokens, std::array{first_accepted, correction}) ||
      runner.position() != serial.position())
    test_require(false, "N-gram partial acceptance failed to rewind to the correction");
  const auto expected_next = test_value(model_cli_detail::greedy_token(test_value(serial.forward(correction)).first(unpadded_vocab)));
  const auto chained = test_value(verify_ngram(runner, correction, {}, unpadded_vocab, top_p, ngram_rng));
  if (!std::ranges::equal(chained.tokens, std::array{expected_next}))
    test_require(false, "N-gram correction did not feed the next embedding");
}

void check_four_row_verifier_and_full_draft() {
  const auto file = open_fixture(speculative_context, experts);
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  using Speculation = ModelRunner::Speculation;
  using DraftRouting = ModelRunner::DraftRouting;
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, Speculation::batched, 4, DraftRouting::full));
  auto reduced = test_value(ModelRunner::create(file, speculative_context, Speculation::batched, 4));
  if (runner.draft_top_k() != experts || reduced.draft_top_k() != 2)
    test_require(false, "Early exit did not preserve the model's full routing width");
  const auto pending = test_value(model_cli_detail::greedy_token(test_value(serial.prefill(prefix))));
  if (test_value(model_cli_detail::greedy_token(test_value(runner.prefill(prefix)))) != pending)
    test_require(false, "M=4 verify setup diverged from serial prefill");
  test_ok(runner.draft_prefill(prefix));
  const std::array<uint32_t, 5> too_wide{7, 13, 4, 19, 8};
  check_rejected(runner, [&] { return runner.verify(too_wide); }, "M=4 oversized verify");

  std::mt19937_64 rng(37);
  const auto round = test_value(speculate(runner, pending, 3, unpadded_vocab, std::nullopt, rng));
  auto current = pending;
  for (const auto token : round.tokens) {
    current = test_value(model_cli_detail::greedy_token(test_value(serial.forward(current))));
    if (token != current) test_require(false, "Full-routing early exit changed greedy output");
  }
  check_position(runner, serial.position(), "M=4 early-exit target position");
}

}  // namespace

bool run_model_runner_tests() {
  check_failed_submission();
  const auto file = open_fixture();
  const auto baseline = check_forward(file);
  auto expert_prefill = test_value(ModelRunner::create(file, context, ModelRunner::Speculation::disabled,
                  INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, 0, true));
  const auto expert_logits = test_value(expert_prefill.prefill(tokens));
  check_step(expert_prefill, expert_logits, context, baseline, "expert-bucketed prefill graph");
  const auto& recorded = (*test_value(expert_prefill.recorded_graph()));
  for (const auto* shader : {"fused_depth", "fused_qkv_post", "fused_loop_norm", "inkling_moe_down_output",
                             "fused_attention_proj", "loop_down_qkv"})
    if (std::ranges::none_of(recorded.dispatches,[&](const auto& d) { return d.shader == shader; }))
      test_require(false, "Model graph bypassed fused shader " + std::string(shader));
  if (std::ranges::any_of(recorded.dispatches,[](const auto& d) {
        return d.name == "depth_sources" || d.name == "depth_scores" || d.name == "moe_reduce" ||
            d.name == "qkv" || d.name == "attention_gate" || d.name == "attention_sink" ||
            d.name == "attention_relative" || d.name == "greedy partials";
      })) test_require(false, "Model graph retained a retired micro-dispatch chain");
  if (std::ranges::count_if(recorded.dispatches,[](const auto& d) {
        return d.shader == "fused_attention_proj";
      }) != slots)
    test_require(false, "Horizontal attention fusion must cover every logical block");
  if (std::ranges::count_if(recorded.dispatches,[](const auto& d) {
        return d.shader == "inkling_moe_down_output";
      }) != slots || std::ranges::count_if(recorded.dispatches,[](const auto& d) {
        return d.shader == "embedding_norm";
      }) != 1)
    test_require(false, "Decode graph bypassed output-owner or embedding fusion");
  // Each looped block after the first pass launches its attention and message
  // mixes together, so no separate four-query message mix remains.
  constexpr auto looped = (passes - 1) * (loop_end - loop_start);
  if (std::ranges::count_if(recorded.dispatches,[](const auto& d) {
        return d.shader == "fused_depth_pair";
      }) != looped || std::ranges::any_of(recorded.dispatches,[](const auto& d) {
        return d.shader == "fused_depth" && d.grid[1] == 4;
      })) test_require(false, "Loop passes must pair every message mix with its attention mix");
  const auto barrier_count = std::ranges::count_if(recorded.commands,[](const auto& c) { return c.is_barrier; });
  // This mini-model uses the arbitrary-head-width GQA reference fallback.
  // The real 128-wide grouped-head model removes 48 additional boundaries.
  if (recorded.dispatches.size() >= 684 || barrier_count >= 581)
    test_require(false, "48-slot fused graph exceeded the dispatch/barrier budget");
  std::cout << "PASS fused model graph dispatches=" << recorded.dispatches.size()
            << " barriers=" << barrier_count
            << '\n';
  if (std::ranges::count_if(recorded.scopes,[](const auto& s) { return s.logical >= 0; }) != slots)
    test_require(false, "Mermaid trace omitted logical model steps");
  const auto diagram = test_value(expert_prefill.mermaid());
  for (const auto* required : {"flowchart TD", "48 logical blocks", "Block 0 / logical 0",
                              "Block 6 / logical 18 / core pass 2/3 / rank-8 gates",
                              "loop_down", "loop_gate", "vkCmdPipelineBarrier2", "Q8_0 LM Head"})
    if (diagram.find(required) == diagram.npos)
      test_require(false, "Model Mermaid trace missing " + std::string(required));
  if (expert_prefill.position() != tokens.size()) test_require(false, "Graph export advanced model state");
  std::cout << "PASS model_runner recorded Mermaid scopes and loop gates\n";
  std::cout << "PASS model_runner expert-prefill parity\n";
  check_full_prefill(file, baseline);
  check_partial_prefill(file, baseline);
  std::cout << "PASS model_runner prefill full and partial chunks\n";
  return true;
}

bool run_model_speculative_tests() {
  const auto file = open_fixture(speculative_context);
  check_speculative_rollback(file);
  check_speculative_rounds(file, std::nullopt);
  // The one-token nucleus gives a deterministic end-to-end top-p check.
  check_speculative_rounds(file, 1e-6);
  check_ngram_verification(file, std::nullopt);
  check_ngram_verification(file, 0.9);
  check_four_row_verifier_and_full_draft();
  std::cout << "PASS model_runner speculative verification and rollback\n";
  return true;
}

}  // namespace zero
