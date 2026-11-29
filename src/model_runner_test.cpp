#include "model_runner.hpp"
#include "model_runner_test_fixture.hpp"

#include "block_reference.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <exception>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <unordered_map>
#include <utility>

namespace zero {
namespace {
using namespace model_runner_test;
using Vector = std::vector<float>;
using Floats = std::span<const float>;

constexpr uint32_t kv_width = head_dim * kv_heads;
constexpr float tolerance = 1e-2f;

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
  shortconv_reference(1, uint32_t(input.size()), taps, input, weights, history, output, next,
                      dynamic.empty() ? 0u : kv_heads, dynamic);
  history = std::move(next);
  return output;
}

enum Conv { Key, Value, Attention, FeedForward };

struct Slot {
  // Store full chronological histories so the oracle's layout is independent of SWA rings.
  std::array<float, context * kv_width> keys{}, values{};
  std::array<Vector, 4> conv{Vector((taps - 1) * kv_width), Vector((taps - 1) * kv_width),
                             Vector((taps - 1) * hidden), Vector((taps - 1) * hidden)};
};

class Oracle {
 public:
  explicit Oracle(const GgufFile& file) {
    for (const auto& tensor : file.tensors())
      weights_.emplace(tensor.name, decode_fixture_tensor(file, tensor));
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
  Floats tensor(const std::string& name) const { return weights_.at(name); }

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
    gqa_reference(1, head_dim, heads, kv_heads, position, context, sliding ? window : 0,
                  relative_width, sliding ? window : relative_extent, q, k, v, out,
                  slot.keys, slot.values, relative, w("attn_rel_bias"), sink);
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

void check_forward_rejected(ModelRunner& runner, uint32_t token, std::string_view scenario) {
  const auto position = runner.position();
  try {
    runner.forward(token);
  } catch (const std::out_of_range&) {
    if (runner.position() != position)
      throw std::runtime_error(std::string(scenario) + " changed the runner position");
    return;
  }
  throw std::runtime_error(std::string(scenario) + " was accepted");
}

}  // namespace

bool run_model_runner_tests() {
  try {
    const auto file = open_fixture();
    Oracle oracle(file);
    ModelRunner runner(file, context);
    if (runner.state_slots() != slots || runner.position() != 0) {
      std::cerr << "model_runner initial slots=" << runner.state_slots()
                << " position=" << runner.position() << " expected slots=" << slots
                << " position=0\n";
      return false;
    }

    constexpr std::array<uint32_t, context> tokens{7, 13, 4, 19, 2, 23, 7, 28};
    float max_error = 0.0f;
    for (uint32_t position = 0; position < tokens.size(); ++position) {
      if (position == 3) check_forward_rejected(runner, unpadded_vocab, "token in vocabulary padding");
      const bool want_logits = position != 1 && position != 4;
      const auto expected = oracle.forward(tokens[position], position);
      const auto actual = want_logits ? runner.forward(tokens[position]) : runner.forward(tokens[position], false);
      const size_t expected_size = want_logits ? expected.size() : 0;
      if (runner.position() != position + 1 || actual.size() != expected_size) {
        std::cerr << "model_runner forward token=" << tokens[position]
                  << " position=" << runner.position() << " expected_position=" << position + 1
                  << " logits=" << actual.size() << " expected_logits=" << expected_size << '\n';
        return false;
      }
      for (size_t i = 0; i < actual.size(); ++i) {
        const float error = std::abs(actual[i] - expected[i]);
        if (!std::isfinite(error) || error >= tolerance) {
          std::cerr << "model_runner logits mismatch position=" << position << " token=" << tokens[position]
                    << " index=" << i << " actual=" << actual[i] << " expected=" << expected[i]
                    << " abs_error=" << error << '\n';
          return false;
        }
        max_error = std::max(max_error, error);
      }
    }
    check_forward_rejected(runner, tokens.back(), "token beyond full context");
    const double active = runner.mean_active_experts();
    if (active != top) {
      std::cerr << "model_runner mean_active_experts=" << active << " expected=" << top << '\n';
      return false;
    }
    std::cout << "PASS model_runner slots=" << runner.state_slots() << " tokens=" << tokens.size()
              << " mean_active_experts=" << active << " max_abs_err=" << max_error << '\n';
    return true;
  } catch (const std::exception& error) {
    std::cerr << "model_runner test failed: " << error.what() << '\n';
    return false;
  }
}

}  // namespace zero
