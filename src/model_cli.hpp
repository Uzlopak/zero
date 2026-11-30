#pragma once
#include "status.hpp"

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
  [[nodiscard]] static Result<InklingChat> create(const GgufFile& file, const Tokenizer& tokenizer);
  [[nodiscard]] Result<std::vector<int32_t>> prompt(std::string_view user_text, double effort = 0) const;
  [[nodiscard]] Result<std::vector<int32_t>> begin_answer(std::string_view user_text);
  // One message of a conversation, ending in the open answer segment. Only the
  // first renders the optional system message and the effort preamble.
  [[nodiscard]] Result<std::vector<int32_t>> turn(std::string_view user_text,
                                                 std::optional<std::string_view> system, bool first);
  int32_t end_id() const { return end_; }
  int32_t stop_id() const { return stop_; }
  bool is_stop(int32_t token) const;
  [[nodiscard]] Result<std::string> push(int32_t token);
  [[nodiscard]] Result<std::string> finish();

 private:
  explicit InklingChat(const Tokenizer& tokenizer) : tokenizer_(tokenizer) {}
  enum class Content { outside, model_header, text };
  const Tokenizer& tokenizer_;
  int32_t system_{}, user_{}, model_{}, text_{}, end_{}, stop_{};
  Content content_ = Content::outside;
  std::string pending_utf8_;
};

[[nodiscard]] Result<int32_t> sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng);
}
}
