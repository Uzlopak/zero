#include "test_support.hpp"
#include "model_sampler.hpp"
#include "model_runner.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_sampling.hpp"
#include "model_speculative.hpp"
#include "model_chat.hpp"
#include "model_sampler_reference.hpp"
#include "dispatch_graph.hpp"

#include "block_reference.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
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
    const auto maximum = std::ranges::max_element(scores);
    test_require(maximum != scores.end(),"depth reference requires at least one source");
    const float max = *maximum;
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
        const auto bank = std::span(blocks).subspan(prelude_blocks.size() + 1);
        bank_blocks.assign(bank.begin(), bank.end());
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
  test_require(profile.submissions.size() == tokens.size(),"profile omitted a prefix submission");
  for (const auto& submission : profile.submissions) {
    test_require(submission.graph && submission.active_tokens == 1,"profile lost submission identity");
    const auto count = std::ranges::count_if(submission.graph->commands,[](const auto& c){return !c.is_barrier;});
    test_require(submission.entry_count == size_t(count),"profile does not cover its exact graph");
  }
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
  return size_t(std::ranges::max_element(logits) - logits.begin());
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
  const auto invalid_scan=runner.state_clear();
  test_require(!invalid_scan && invalid_scan.error().message=="injected target callback failure",
      "state scan hid the original execution failure");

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

void check_history_buffers(const DispatchGraph& graph, uint32_t batch, uint32_t positions) {
  // The fixture starts with a sliding layer. Its four-tap convolution and KV
  // window need the same rollback margin as the widest graph sharing them.
  for (const auto& [name,frames] : {std::pair{"qkv_post",taps-1+batch},
                                   std::pair{"kv_append",std::min(positions,window+batch-1)}}) {
    const auto d=std::ranges::find_if(graph.dispatches,[&](const auto& x) {
      return x.name==name && graph.scopes[x.scope].block==0;
    });
    test_require(d!=graph.dispatches.end(),"missing fixture history writer");
    for (uint32_t binding : {4u,5u}) {
      const auto use=std::ranges::find(d->buffers,binding,&DispatchBufferUse::binding);
      test_require(use!=d->buffers.end() && use->bytes==size_t(frames)*kv_heads*head_dim*sizeof(float),
                   "history capacity must match the largest executable batch and rollback window");
    }
  }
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
  check_history_buffers(*test_value(runner.recorded_graph()),INKLING_PREFILL_BATCH,speculative_context);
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

// A sampling runner draws every token on the GPU. A near-zero top-p keeps only the
// best score, so its output stays comparable with the greedy serial runner.
void check_speculative_rounds(const GgufFile& file, bool sampled) {
  constexpr uint32_t generated = 9;
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  using Speculation = ModelRunner::Speculation;
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, Speculation::batched,
                     INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, unpadded_vocab, false,
                     sampled ? std::optional(ModelSampling{1.0, kGreedyTopP, 37}) : std::nullopt));
  const auto expected_prompt = test_value(serial.prefill(prefix));
  const auto actual_prompt = test_value(runner.prefill(prefix));
  check_logits(actual_prompt, expected_prompt, "speculative prompt parity");
  if (test_value(model_cli_detail::greedy_token(actual_prompt, runner)) !=
                    test_value(model_cli_detail::greedy_token(expected_prompt)))
    test_require(false, "Speculative prompt stored the wrong GPU token");
  runner.enable_profile();
  test_ok(runner.draft_prefill(prefix));
  const auto profile=runner.profile();
  test_require(profile.submissions.size()==1 && profile.submissions[0].draft,"expected draft prefill");
  check_history_buffers(*profile.submissions[0].graph,INKLING_PREFILL_BATCH,speculative_context);
  runner.enable_profile(false);
  auto pending = uint32_t(test_value(model_cli_detail::greedy_token(expected_prompt)));
  for (uint32_t count = 1; count < generated;) {
    const auto k = std::min(5u, generated - count - 1);
    const auto round = test_value(speculate(runner, pending, k, unpadded_vocab));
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

void check_ngram_verification(const GgufFile& file, bool sampled) {
  using Speculation = ModelRunner::Speculation;
  using model_cli_detail::greedy_token;
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, Speculation::ngram,
      INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, unpadded_vocab, false,
      sampled ? std::optional(ModelSampling{1.0, kGreedyTopP, 194}) : std::nullopt));
  const auto next_serial = [&](int32_t token) {
    return test_value(greedy_token(test_value(serial.forward(uint32_t(token))).first(unpadded_vocab)));
  };
  size_t submissions = 0;
  runner.on_submit([&] { ++submissions; return Status{}; });
  const auto pending = test_value(greedy_token(test_value(serial.prefill(prefix)).first(unpadded_vocab)));
  test_value(runner.prefill(prefix));
  const auto first = runner.greedy_tokens(unpadded_vocab);
  if (first.empty() || first.back() != pending) test_require(false, "N-gram setup diverged from serial prefill");
  std::array<int32_t, 4> expected{};
  auto token = pending;
  for (auto& next : expected) { next = next_serial(token); token = next; }
  const std::array<uint32_t, 5> proposals{uint32_t(expected[0]), uint32_t(expected[1]), uint32_t(expected[2]),
                                        (uint32_t(expected[3]) + 1) % unpadded_vocab, 0};
  const auto round = test_value(verify_ngram(runner, uint32_t(pending), proposals, unpadded_vocab));
  if (round.accepted != 3 || !std::ranges::equal(round.tokens, expected))
    test_require(false, "N-gram verification changed the accepted prefix or replacement");
  check_position(runner, serial.position(), "n-gram rollback");
  const auto no_proposal = test_value(verify_ngram(runner, uint32_t(token), {}, unpadded_vocab));
  const auto next = next_serial(token);
  if (no_proposal.tokens.size() != 1 || no_proposal.tokens.front() != next)
    test_require(false, "N-gram decode with no match diverged from serial");
  // The prefill and each verification are one submission, sampled or not.
  if (submissions != 3u) test_require(false, "Submission callback did not run once per graph");

  // Accept one proposal, then use the correction as the next input. The
  // correction is in an earlier GPU result row than the rejected suffix.
  const auto first_accepted = next_serial(next);
  const auto correction = next_serial(first_accepted);
  const std::array<uint32_t, 3> partial{uint32_t(first_accepted), (uint32_t(correction) + 1) % unpadded_vocab, 0};
  const auto rejected = test_value(verify_ngram(runner, uint32_t(next), partial, unpadded_vocab));
  if (rejected.accepted != 1 || !std::ranges::equal(rejected.tokens, std::array{first_accepted, correction}) ||
      runner.position() != serial.position())
    test_require(false, "N-gram partial acceptance failed to rewind to the correction");
  const auto expected_next = next_serial(correction);
  const auto chained = test_value(verify_ngram(runner, uint32_t(correction), {}, unpadded_vocab));
  if (!std::ranges::equal(chained.tokens, std::array{expected_next}))
    test_require(false, "N-gram correction did not feed the next embedding");
}

// One random number per kept token: rejected rows of a verification batch must
// not shift later draws, or the output depends on how tokens were batched.
void check_sampled_draw_order(const GgufFile& file) {
  using Speculation = ModelRunner::Speculation;
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  const ModelSampling sampling{4.0, 1.0, 11};
  const auto make = [&](Speculation speculation) {
    return test_value(ModelRunner::create(file, speculative_context, speculation, INKLING_PREFILL_BATCH,
        ModelRunner::DraftRouting::top_two, unpadded_vocab, false, sampling));
  };
  auto serial = make(Speculation::disabled);
  auto batched = make(Speculation::ngram);
  auto single = make(Speculation::disabled);
  const auto selected = [](const ModelRunner& runner) {
    const auto tokens = runner.greedy_tokens(unpadded_vocab);
    test_require(!tokens.empty() && tokens.back() >= 0, "sampled runner selected no token");
    return uint32_t(tokens.back());
  };
  test_value(serial.prefill(prefix));
  test_value(batched.prefill(prefix));
  uint32_t expected = selected(serial), pending = selected(batched);
  test_value(single.prefill(prefix));
  uint32_t single_pending = selected(single);
  for (uint32_t round = 0; round < 4; ++round) {  // fits the 13-row fixture context
    test_require(pending == expected, "sampled draws depend on rejected rows");
    // Mostly wrong guesses, so every round discards rows.
    const std::array<uint32_t, 3> proposals{1, 2, 3};
    const auto result = test_value(verify_ngram(batched, pending, proposals, unpadded_vocab));
    const auto stepped = test_value(verify_ngram_serial(single, single_pending, proposals, unpadded_vocab));
    test_require(stepped.tokens == result.tokens, "one-at-a-time verification changed the sampled tokens");
    single_pending = uint32_t(stepped.tokens.back());
    for (const auto token : result.tokens) {
      test_value(serial.forward(expected));
      expected = selected(serial);
      test_require(uint32_t(token) == expected, "sampled draws depend on rejected rows");
      pending = uint32_t(token);
    }
  }
}

void check_four_row_verifier_and_full_draft() {
  const auto file = open_fixture(speculative_context, experts);
  const std::array<uint32_t, 4> prefix{7, 13, 4, 19};
  using Speculation = ModelRunner::Speculation;
  using DraftRouting = ModelRunner::DraftRouting;
  auto serial = test_value(ModelRunner::create(file, speculative_context));
  auto runner = test_value(ModelRunner::create(file, speculative_context, Speculation::batched, 4, DraftRouting::full,
                                              unpadded_vocab));  // speculation reads GPU-selected tokens
  auto reduced = test_value(ModelRunner::create(file, speculative_context, Speculation::batched, 4));
  auto wide=test_value(ModelRunner::create(file,speculative_context,Speculation::batched,8,DraftRouting::full));
  for (const auto* selected:{&runner,&wide}) {
    const auto* verifier=test_value(selected->verification_graph());
    size_t q8_jobs=0,scalar_jobs=0;
    for (const auto& d:verifier->dispatches) {
      if (verifier->scopes[d.scope].block<20) continue;
      scalar_jobs+=d.name=="moe_gate_up" || d.name=="moe_down";
      if (d.shader.ends_with("_q8_pack")) {
        ++q8_jobs;
        test_require(d.subgroup==8 && d.grfs && *d.grfs<=64 && d.spills==0 && d.fills==0,
            "Q8 verifier exceeded the XMX resource contract");
      }
    }
    test_require(selected==&runner ? q8_jobs==0 && scalar_jobs==8 : q8_jobs==24 && scalar_jobs==0,
        "Q8 verifier must retain the measured M4 control and select packed M8");
  }
  if (runner.draft_top_k() != experts || reduced.draft_top_k() != 2)
    test_require(false, "Early exit did not preserve the model's full routing width");
  const auto pending = test_value(model_cli_detail::greedy_token(test_value(serial.prefill(prefix))));
  if (test_value(model_cli_detail::greedy_token(test_value(runner.prefill(prefix)))) != pending)
    test_require(false, "M=4 verify setup diverged from serial prefill");
  test_ok(runner.draft_prefill(prefix));
  const std::array<uint32_t, 5> too_wide{7, 13, 4, 19, 8};
  check_rejected(runner, [&] { return runner.verify(too_wide); }, "M=4 oversized verify");

  const auto round = test_value(speculate(runner, uint32_t(pending), 3, unpadded_vocab));
  auto current = pending;
  for (const auto token : round.tokens) {
    current = test_value(model_cli_detail::greedy_token(test_value(serial.forward(uint32_t(current)))));
    if (token != current) test_require(false, "Full-routing early exit changed greedy output");
  }
  check_position(runner, serial.position(), "M=4 early-exit target position");
}

// Positions run past the fixture's sliding KV ring (window 3 + 63 rows).
constexpr uint32_t chat_context = 96;
constexpr uint32_t chat_end = 26, chat_stop = 27;

bool same_bits(Floats a, Floats b) {
  return a.size() == b.size() && std::memcmp(a.data(), b.data(), a.size_bytes()) == 0;
}

// Greedy over ordinary IDs, with scripted stops. Each draw keeps its logits and
// the number of tokens the runner had consumed when producing them.
struct Script {
  const ModelRunner* runner = nullptr;
  size_t draws = 0, stop_at = SIZE_MAX;
  std::vector<uint32_t> positions, sampled, emitted;
  std::vector<Vector> logits;
  ChatControls controls() {
    return {chat_end, chat_stop, [](int32_t id) { return id == int32_t(chat_stop); },
            [this](Floats row) -> Result<int32_t> {
              positions.push_back(runner->position());
              logits.emplace_back(row.begin(), row.begin() + unpadded_vocab);
              const auto token = draws++ == stop_at ? chat_stop
                  : uint32_t(greedy_token(row.first(chat_end)));
              sampled.push_back(token);
              return int32_t(token);
            }};
  }
  std::function<Status(int32_t)> emit() {
    return [this](int32_t id) -> Status { emitted.push_back(uint32_t(id)); return {}; };
  }
};

struct Conversation {
  Script script;
  std::vector<uint32_t> fed;  // every token the caches consumed, in order
  size_t second_turn_draw = 0;
};

Conversation converse(ModelRunner& runner) {
  Conversation result;
  auto& script = result.script;
  script.runner = &runner;
  ChatTurns turns(runner, chat_context, script.controls());
  const std::vector<uint32_t> first{7, 13, 4, 19, 2, 23, 7, 28, 16, 9, 25};
  std::vector<uint32_t> second(60);
  for (size_t i = 0; i < second.size(); ++i) second[i] = uint32_t((i * 7 + 3) % 26);
  auto& fed = result.fed;
  const auto feed = [&](std::span<const uint32_t> ids) { fed.insert(fed.end(), ids.begin(), ids.end()); };

  check_rejected(runner, [&] { return turns.run({}, 4, script.emit()); }, "empty chat message");
  check_rejected(runner, [&] { return turns.run(first, 0, script.emit()); }, "zero token budget");
  test_require(turns.empty(), "rejected turns started a conversation");
  // The budget ends turn one inside its answer: four tokens, the last one unfed.
  const auto one = test_value(turns.run(first, 4, script.emit()));
  test_require(one.finish == ChatFinish::limit && one.prefill_tokens == first.size() &&
               one.decode_tokens == 3 && one.generated == 4 && !turns.empty(), "first turn accounting");
  check_position(runner, 14, "first turn");
  const std::vector<uint32_t> closing{script.sampled[3], chat_end, chat_stop};
  test_require(std::ranges::equal(turns.pending(), closing), "a cut answer must close before the next turn");
  feed(first);
  feed(std::span(script.sampled).first(3));
  feed(closing);

  result.second_turn_draw = script.draws;
  script.stop_at = script.draws + 2;
  const auto two = test_value(turns.run(second, 8, script.emit()));
  // Only the three closing tokens and the new message are prefilled.
  test_require(two.finish == ChatFinish::stop && two.prefill_tokens == closing.size() + second.size() &&
               two.decode_tokens == 2 && two.generated == 2, "follow-up turn accounting");
  check_position(runner, 14 + 63 + 2, "follow-up turn");
  feed(second);
  feed(std::span(script.sampled).subspan(result.second_turn_draw, 2));
  test_require(std::ranges::equal(turns.pending(), std::array{chat_end, chat_stop}),
               "a stopped answer keeps its stop token pending");
  test_require(script.emitted.size() == 6 && std::ranges::none_of(script.emitted,
               [](uint32_t id) { return id == chat_stop; }), "stop token reached the output");
  test_require(fed.size() == runner.position(), "fed history does not match the cursor");
  return result;
}

void check_multi_turn_state() {
  const auto file = open_fixture(chat_context);
  auto runner = test_value(ModelRunner::create(file, chat_context));
  test_require(test_value(runner.state_clear()), "a new runner holds history");
  const auto live = converse(runner);
  test_require(!test_value(runner.state_clear()), "conversation left no retained history");

  // From scratch, token by token, against both references.
  Oracle oracle(file, chat_context);
  auto serial = test_value(ModelRunner::create(file, chat_context));
  std::vector<StepLogits> baseline;
  for (uint32_t position = 0; position < live.fed.size(); ++position) {
    auto cpu = oracle.forward(live.fed[position], position);
    const auto m1 = test_value(serial.forward(live.fed[position]));
    baseline.push_back({std::move(cpu), Vector(m1.begin(), m1.begin() + unpadded_vocab)});
  }
  float worst = 0;
  for (size_t i = 0; i < live.script.logits.size(); ++i) {
    const auto& step = baseline[live.script.positions[i] - 1];
    const Floats actual(live.script.logits[i]);
    const auto label = "incremental chat draw " + std::to_string(i);
    worst = std::max(worst, check_logits(actual, step.cpu, label + " vs CPU"));
    worst = std::max(worst, check_logits(actual, step.m1, label + " vs serial"));
    test_require(greedy_token(actual.first(chat_end)) == greedy_token(Floats(step.m1).first(chat_end)) &&
                 greedy_token(actual.first(chat_end)) == greedy_token(Floats(step.cpu).first(chat_end)),
                 label + " chose another token than the from-scratch run");
  }

  // From scratch as one concatenated two-turn prefill.
  const auto draw = live.second_turn_draw;
  const auto length = live.script.positions[draw];
  auto scratch = test_value(ModelRunner::create(file, chat_context));
  const auto joined = test_value(scratch.prefill(std::span(live.fed).first(length)));
  worst = std::max(worst, check_logits(joined.first(unpadded_vocab), live.script.logits[draw],
                                       "concatenated two-turn prefill"));
  test_require(greedy_token(joined.first(chat_end)) == live.script.sampled[draw],
               "concatenated prefill chose another token");

  // With equal chunk boundaries the split history is bit-identical.
  constexpr size_t split = 2 * INKLING_PREFILL_BATCH, total = 3 * INKLING_PREFILL_BATCH + 3;
  const std::span history(live.fed);
  auto whole = test_value(ModelRunner::create(file, chat_context));
  const auto once = test_value(whole.prefill(history.first(total)));
  const Vector expected(once.begin(), once.end());
  auto parts = test_value(ModelRunner::create(file, chat_context));
  test_value(parts.prefill(history.first(split), false));
  test_require(same_bits(test_value(parts.prefill(history.subspan(split, total - split))), expected),
               "split prefill changed logit bits");

  // reset() reuses the same slots and reproduces the whole conversation exactly.
  test_ok(runner.reset());
  test_require(test_value(runner.state_clear()) && runner.position() == 0 && runner.mean_active_experts() == 0 &&
               runner.state_slots() == slots, "reset left history behind");
  const auto again = converse(runner);
  test_require(again.fed == live.fed && again.script.sampled == live.script.sampled &&
               again.script.logits.size() == live.script.logits.size(), "replay after reset changed tokens");
  for (size_t i = 0; i < live.script.logits.size(); ++i)
    test_require(same_bits(again.script.logits[i], live.script.logits[i]), "replay after reset changed logit bits");
  std::cout << "PASS model_runner multi-turn incremental state fed=" << live.fed.size()
            << " draws=" << live.script.logits.size() << " max_abs_err=" << worst
            << ", split prefill and reset replay bit-identical\n";
}

void check_chat_limits() {
  const auto file = open_fixture(chat_context);
  auto runner = test_value(ModelRunner::create(file, chat_context));
  Script script;
  script.runner = &runner;
  constexpr uint32_t limit = 14;
  ChatTurns turns(runner, limit, script.controls());
  const std::vector<uint32_t> message{7, 13, 4, 19, 2, 23, 7, 28, 16, 9, 25};
  const std::vector<uint32_t> oversized(limit + 1, 3);
  check_rejected(runner, [&] { return turns.run(oversized, 4, script.emit()); }, "oversized chat message");
  const auto full = test_value(turns.run(message, 50, script.emit()));
  test_require(full.finish == ChatFinish::context && full.generated == 4 && runner.position() == limit,
               "generation must stop at the context limit");
  const std::vector<uint32_t> pending(turns.pending().begin(), turns.pending().end());
  check_rejected(runner, [&] { return turns.run(message, 4, script.emit()); }, "turn in a full context");
  test_require(std::ranges::equal(turns.pending(), pending), "rejected turn changed pending history");
  test_ok(turns.reset());
  test_require(turns.empty() && turns.pending().empty() && runner.position() == 0 && test_value(runner.state_clear()),
               "chat reset kept history");
  // An answer that already emitted end_message does not close it twice.
  auto controls = script.controls();
  controls.sample = [n = 0](Floats) mutable -> Result<int32_t> { return int32_t(n++ ? chat_stop : chat_end); };
  ChatTurns closed(runner, limit, controls);
  test_value(closed.run(std::span(message).first(3), 8, script.emit()));
  test_require(std::ranges::equal(closed.pending(), std::array{chat_stop}), "end_message was duplicated");
  test_ok(closed.reset());
  // Failures after the prompt was consumed are never reported as rejections.
  controls.sample = [](Floats) -> Result<int32_t> { return failure("sampler failed"); };
  ChatTurns broken(runner, limit, controls);
  const auto failed = broken.run(message, 4, script.emit());
  test_require(!failed && failed.error().code == ErrorCode::internal, "late failure looked recoverable");
}

void check_reset_clears_speculation() {
  const auto file = open_fixture(32);
  auto runner = test_value(ModelRunner::create(file, 32, ModelRunner::Speculation::batched));
  auto fresh = test_value(ModelRunner::create(file, 32, ModelRunner::Speculation::batched));
  test_value(runner.verify(tokens));
  test_ok(runner.draft_prefill(tokens));
  test_ok(runner.reset());
  test_require(test_value(runner.state_clear()) && !runner.rewind(0), "reset kept speculative history");
  const auto draft = test_value(runner.draft_forward(tokens[0]));
  test_require(same_bits(draft, test_value(fresh.draft_forward(tokens[0]))), "reset draft differs from fresh");
  test_require(same_bits(test_value(runner.forward(tokens[0])), test_value(fresh.forward(tokens[0]))),
               "reset target differs from fresh");
  runner.on_submit([]() -> Status { return failure("injected failure", ErrorCode::validation); });
  test_require(!runner.forward(tokens[1]), "callback failure was not returned");
  runner.on_submit({});
  test_require(!runner.reset(), "reset revived a faulted runner");
}

// The runner's GPU draw must equal the CPU reference on its own logits, feed the
// next embedding, and restart its random sequence on reset().
void check_gpu_sampling() {
  const auto file = open_fixture(32);
  using Runner = ModelRunner;
  constexpr ModelSampling settings{0.8, 0.9, 5};
  const auto make = [&](std::optional<ModelSampling> sampling, uint32_t greedy) {
    return Runner::create(file, 32, Runner::Speculation::disabled, INKLING_PREFILL_BATCH,
                          Runner::DraftRouting::top_two, greedy, false, sampling);
  };
  test_require(!make(settings, 0) && !make(ModelSampling{0, 0.9, 1}, unpadded_vocab) &&
               !make(ModelSampling{0.7, 0, 1}, unpadded_vocab), "invalid runner sampling accepted");
  auto runner = test_value(make(settings, unpadded_vocab));
  auto plain = test_value(make({}, 0));
  const auto converse_sampled = [&] {
    std::mt19937_64 rng(settings.seed);
    std::vector<uint32_t> drawn;
    const auto check = [&](Floats logits, Floats unsampled) {
      test_require(same_bits(logits, unsampled), "sampling changed the logits");
      const double uniform = double(rng() >> 11) * 0x1.0p-53;
      const auto expected = reference_draw(reference_probabilities(
          logits.first(unpadded_vocab), settings.temperature, settings.top_p), uniform);
      const auto selected = runner.greedy_tokens(unpadded_vocab);
      test_require(selected.size() == 1 && selected[0] == expected,
                   "GPU draw " + std::to_string(drawn.size()) + " differs from the CPU reference");
      drawn.push_back(uint32_t(selected[0]));
    };
    // A full chunk plus a remainder covers the prompt and decode graphs.
    const std::array<uint32_t, 11> prompt{7, 13, 4, 19, 2, 23, 7, 28, 16, 9, 25};
    const auto first = test_value(runner.prefill(std::span(prompt).first(10)));
    check(first, test_value(plain.prefill(std::span(prompt).first(10))));
    const auto second = test_value(runner.prefill(std::span(prompt).last(1)));
    check(second, test_value(plain.forward(prompt.back())));
    for (int i = 0; i < 10; ++i) {
      const auto token = drawn.back();
      const auto logits = test_value(runner.forward(token));
      check(logits, test_value(plain.forward(token)));
    }
    return drawn;
  };
  const auto drawn = converse_sampled();
  test_require(std::ranges::adjacent_find(drawn, std::ranges::not_equal_to{}) != drawn.end(),
               "sampled sequence never varied");
  test_ok(runner.reset());
  test_ok(plain.reset());
  test_require(converse_sampled() == drawn, "reset did not restart the draw sequence");
  std::cout << "PASS model_runner GPU sampling matches the CPU reference draws=" << drawn.size() << '\n';
}

}  // namespace

bool run_model_multi_turn_tests() {
  check_gpu_sampling();
  check_multi_turn_state();
  check_chat_limits();
  check_reset_clears_speculation();
  std::cout << "PASS model_runner chat limits, closing controls and reset\n";
  return true;
}

bool run_model_runner_tests() {
  {
    const auto cfg = test_value(ModelConfig::create(open_fixture()));
    auto ctx = test_value(VkDeviceContext::create());
    auto step = test_value(kernel_upload<uint32_t>(ctx, std::array{0u, 5u, 0u, 0u}));
    auto batch = test_value(KernelBatch::create(ctx));
    auto gpu = test_value(ModelGpu::create(ctx, batch, cfg, step, 4));
    // The fifth physical row is safe to read, but lies outside the logical batch.
    auto rows = test_value(kernel_upload<float>(ctx, std::vector<float>(size_t(cfg.hidden)*5, 1.f)));
    auto* out = test_value(gpu.last_row(rows));
    std::fill_n(out->data<float>(), cfg.hidden, -42.f);
    test_ok(batch.run());
    test_require(out->data<float>()[0] == -42.f, "last_row accepted a row past the active batch");
    step.data<uint32_t>()[1] = 4;
    test_ok(batch.run());
    test_require(out->data<float>()[0] == 1.f, "last_row skipped a valid row");
  }
  check_failed_submission();
  {
    const auto bf16 = open_fixture(context, top, false, true);
    const auto reference = check_forward(bf16);
    check_full_prefill(bf16, reference);
    check_partial_prefill(bf16, reference);
  }
  const auto file = open_fixture();
  {
    auto decode_only=test_value(ModelRunner::create(file,1,ModelRunner::Speculation::disabled,
        INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,0,true));
    check_history_buffers(*test_value(decode_only.recorded_graph()),INKLING_PREFILL_BATCH,1);
  }
  const auto baseline = check_forward(file);
  auto expert_prefill = test_value(ModelRunner::create(file, context, ModelRunner::Speculation::disabled,
                  INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, 0, true));
  expert_prefill.enable_profile();
  const auto expert_logits = test_value(expert_prefill.prefill(tokens));
  const auto tail_profile=expert_prefill.profile();
  expert_prefill.enable_profile(false);
  test_require(tail_profile.submissions.size()==1 && tail_profile.submissions.front().active_tokens==8,
      "eight-row prompt tail was not a single submission");
  for (const auto& d:tail_profile.submissions.front().graph->dispatches) {
    test_require(d.shader!="inkling_moe_gate" && d.shader!="inkling_moe_down" && d.shader!="inkling_moe_fallback",
        "prompt tail retained a standalone MoE fallback");
    if (d.shader=="fused_attention_proj")
      test_require(d.specialization[0]==8,"prompt tail used the 64-row graph");
  }
  check_step(expert_prefill, expert_logits, context, baseline, "expert-bucketed prefill graph");
  const auto* prompt_graph = test_value(expert_prefill.prefill_graph());
  size_t q8_projections=0;
  for (const auto& d : prompt_graph->dispatches) {
    const auto block=prompt_graph->scopes[d.scope].block;
    if (block<20) continue;
    if (d.name=="xmx gate and up" || d.name=="xmx down" ||
        d.name=="xmx short gate and up" || d.name=="xmx short down") {
      test_require(d.shader.ends_with("_q8_pack") && d.indirect_buffer && d.subgroup==8u,
                   "final four blocks bypassed Q8-aware XMX projections");
      ++q8_projections;
    }
    if (d.name=="moe_gate_up" || d.name=="moe_down")
      test_require((d.specialization[4]&uint32_t(INKLING_MOE_Q8_FORMAT)) && d.indirect_buffer,
                   "Q8 fallback must retain lossless weights and dispatch only listed rows");
  }
  test_require(q8_projections==16,"final four blocks lost their M8/M4 Q8 projections");
  std::unordered_map<uint32_t,uint64_t> packed_buffers;
  size_t pack_dispatches=0;
  for (const auto& d : prompt_graph->dispatches)
    if (d.shader=="inkling_moe_gather_pack" || d.shader=="inkling_moe_pack") {
      ++pack_dispatches;
      for (const auto& use : d.buffers)
        if (use.binding==1u) packed_buffers.emplace(use.buffer,use.bytes);
    }
  const bool fused_pack = std::ranges::any_of(prompt_graph->dispatches,[](const auto& d) {
    return d.shader=="inkling_moe_prefill8_gate_pack";
  });
  test_require(pack_dispatches>2 && packed_buffers.size()==(fused_pack ? 1u : 2u),
               "expert-prefill graph must share one packed workspace across layers");
  std::unordered_map<uint32_t,uint64_t> handoffs, partials;
  for (const auto& d : prompt_graph->dispatches)
    for (const auto& use : d.buffers) {
      if (use.writes && use.binding==6u &&
          (d.name=="moe_gate_up" || d.name=="xmx gate and up")) handoffs.emplace(use.buffer,use.bytes);
      if (use.writes && use.binding==5u &&
          (d.name=="moe_down" || d.name=="xmx down")) partials.emplace(use.buffer,use.bytes);
    }
  test_require(handoffs.size()==1 && partials.size()==1,
               "expert-prefill graph must share FP32 intermediates across layers");
  const auto& recorded = (*test_value(expert_prefill.recorded_graph()));
  for (const DispatchGraph* graph : {static_cast<const DispatchGraph*>(prompt_graph), &recorded}) {
    std::optional<uint32_t> depth_parameters;
    for (const auto& d : graph->dispatches) {
      if (d.name != "depth_mix" && d.name != "depth_mix_norm" && d.name != "depth_mix_pair") continue;
      const auto binding = d.name == "depth_mix_pair" ? 14u : 8u;
      const auto use = std::ranges::find(d.buffers, binding, &DispatchBufferUse::binding);
      test_require(use != d.buffers.end() && !use->writes, "depth mix needs read-only RMS parameters");
      test_require(!depth_parameters || *depth_parameters == use->buffer,
                   "depth mixes in one graph must share their immutable RMS parameters");
      depth_parameters = use->buffer;
    }
    test_require(depth_parameters.has_value(), "recorded graph omitted depth mixing");
  }
  for (const auto* graph : {static_cast<const DispatchGraph*>(prompt_graph),&recorded}) for (const auto& d : graph->dispatches) {
    if (d.name!="qkv_post") continue;
    for (auto [input,output] : {std::pair{0u,6u},std::pair{3u,9u}}) {
      auto a=std::ranges::find(d.buffers,input,&DispatchBufferUse::binding);
      auto b=std::ranges::find(d.buffers,output,&DispatchBufferUse::binding);
      test_require(a!=d.buffers.end() && b!=d.buffers.end() && a->buffer==b->buffer && b->writes,
                   "Q and relative activations must be clipped in their consumed projection buffers");
    }
  }
  handoffs.clear();
  for (const auto& d : recorded.dispatches) {
    if (d.name != "moe_gate_up") continue;
    for (const auto& use : d.buffers)
      if (use.writes && use.binding == 6) handoffs.emplace(use.buffer,use.bytes);
  }
  test_require(handoffs.size()==1,"single-token blocks must reuse the Gate/Up handoff buffer");
  for (const auto* shader : {"fused_depth", "fused_qkv_post", "fused_loop_norm", "inkling_moe_down_output",
                             "fused_attention_proj", "loop_down_qkv"})
    if (std::ranges::none_of(recorded.dispatches,[&](const auto& d) {
          return d.shader == shader || (std::string_view(shader)=="inkling_moe_down_output" &&
              d.shader=="inkling_moe_down_output_virtual16"); }))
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
        return d.shader == "inkling_moe_down_output" || d.shader=="inkling_moe_down_output_virtual16";
      }) != slots || std::ranges::count_if(recorded.dispatches,[](const auto& d) {
        return d.shader == "embedding_norm";
      }) != 1)
    test_require(false, "Decode graph bypassed output-owner or embedding fusion");
  for (const auto& d : recorded.dispatches)
    if (d.shader=="inkling_moe_gate_virtual16" || d.shader=="inkling_moe_down_output_virtual16")
      test_require(d.subgroup==8 && d.workgroup==std::array{64u,1u,1u} && d.specialization[0]==1 &&
          (d.specialization[4]&INKLING_MOE_Q8_FORMAT) && d.registers<=45,
          "virtual SIMD16 decode lost its physical SIMD8/resource contract");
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
  check_speculative_rounds(file, false);
  // The one-token nucleus gives a deterministic end-to-end top-p check.
  check_speculative_rounds(file, true);
  check_ngram_verification(file, false);
  check_ngram_verification(file, true);
  check_sampled_draw_order(file);
  check_four_row_verifier_and_full_draft();
  std::cout << "PASS model_runner speculative verification and rollback\n";
  return true;
}

}  // namespace zero
