#pragma once
#include "jinja_template.hpp"

#include <cstdint>
#include <optional>
#include <random>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
int run_model_graph_cli(int argc, char** argv);
class GgufFile;
class Tokenizer;
struct ModelProfile;

int run_model_cli(int argc, char** argv);
bool run_model_cli_tests();

namespace model_cli_detail {
struct KernelTotal {
  std::string name;
  double gpu_ms{};
  uint32_t dispatches{};
};
// Per-kernel GPU time, slowest first; equal times order by name.
std::vector<KernelTotal> kernel_totals(const ModelProfile& profile);
class InklingChat {
 public:
  [[nodiscard]] static Result<InklingChat> create(const GgufFile& file, const Tokenizer& tokenizer,
                                                 std::string_view jinja_dir = {});
  [[nodiscard]] Result<std::vector<int32_t>> prompt(std::string_view user_text, double effort = 0) const;
  [[nodiscard]] Result<std::vector<int32_t>> begin_answer(std::string_view user_text);
  [[nodiscard]] Result<ChatRequest> request(std::string_view json) const;
  [[nodiscard]] Result<ChatRequest> apply_template(std::string_view json) const {
    auto fallback = format_.transform([](const JinjaTemplate& t) { return &t; });
    return JinjaTemplate::encode_request(tokenizer_, json, std::move(fallback), tool_format_ ? &*tool_format_ : nullptr);
  }
  [[nodiscard]] Result<std::string> reply(const ChatRequest& request, std::span<const int32_t> ids) const;
  // Return the suffix after the cached transcript, or the full prompt if the
  // template changed that prefix. Capacity is checked before accepting the turn.
  [[nodiscard]] Result<std::vector<int32_t>> turn(std::string_view user_text,
                                                 std::optional<std::string_view> system, bool first,
                                                 size_t capacity = SIZE_MAX);
  bool needs_replay() const { return replay_; }
  void close_turn(int32_t stop_token) { last_stop_ = stop_token; }
  int32_t end_id() const { return end_; }
  int32_t stop_id() const { return stop_; }
  bool is_stop(int32_t token) const;
  [[nodiscard]] Result<std::string> push(int32_t token);
  [[nodiscard]] Result<std::string> finish();

 private:
  InklingChat(const Tokenizer& tokenizer, Result<JinjaTemplate> format)
      : tokenizer_(tokenizer), format_(std::move(format)) {}
  enum class Content { outside, model_header, text, thinking };
  const Tokenizer& tokenizer_;
  Result<JinjaTemplate> format_;
  std::optional<Result<JinjaTemplate>> tool_format_;
  int32_t model_{}, text_{}, end_{}, stop_{};
  Content content_ = Content::outside;
  std::string pending_utf8_;
  std::vector<JinjaMessage> messages_;
  JinjaMessage assistant_{"assistant", {}, {}};
  std::vector<int32_t> transcript_;
  int32_t last_stop_{};
  bool replay_{};
};

[[nodiscard]] Result<int32_t> sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng);
}
}
