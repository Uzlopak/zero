#pragma once
#include "core/status.hpp"

#include <memory>
#include <set>
#include <span>
#include <vector>

namespace zero {
class Tokenizer;
struct ChatRequest {
  std::vector<int32_t> tokens;
  std::optional<std::vector<uint8_t>> assistant_masks;
  std::set<std::string> call_ids;
  std::set<std::string> tool_names;
};
struct JinjaEnvironment;
struct FreeJinjaEnvironment {
  void operator()(JinjaEnvironment* env) const noexcept;
};

class JinjaTemplate {
 public:
  [[nodiscard]] static Result<JinjaTemplate> compile(std::string_view source, std::string_view directory = {},
      std::span<const std::pair<std::string_view, std::string_view>> special_tokens = {});
  [[nodiscard]] Result<ChatRequest> encode_request(const Tokenizer& tokenizer, std::string_view json) const {
    return encode_request(tokenizer, json, this, nullptr);
  }
  [[nodiscard]] static Result<ChatRequest> encode_request(const Tokenizer&, std::string_view json,
      Result<const JinjaTemplate*> default_template, const Result<JinjaTemplate>* tool_template);
 private:
  explicit JinjaTemplate(JinjaEnvironment* env) : env_(env) {}
  std::unique_ptr<JinjaEnvironment, FreeJinjaEnvironment> env_;
};
}
