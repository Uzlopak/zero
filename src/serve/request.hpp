#pragma once
#include "core/status.hpp"
#include "serve/json_schema.hpp"

#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

namespace zero::serve {
// Temperatures below this select greedily.
inline constexpr double greedy_temperature = 1e-4;
struct SamplingParams {
  double temperature = 0.7, top_p = 0.9;
  uint64_t seed = 0;
  uint32_t max_tokens = 0;  // 0: up to the context
};
// XML argument encoding hints: "string" preserves text; other types permit JSON parsing.
using ToolSchemas = std::map<std::string, std::map<std::string, std::string>, std::less<>>;
using ToolValidators = std::map<std::string, JsonSchema, std::less<>>;
struct RequestDefaults {
  SamplingParams sampling;
  bool thinking = false;
  bool fill_empty_assistant = true;  // templates that reject a null content
  bool named_effort = false;         // the template wants reasoning_effort as xhigh, high, low or off
  bool ignore_unsupported = false;  // options the server cannot honour (not n above 1) are dropped, not rejected
};
struct ApiRequest {
  std::string template_json;  // chat: the request the chat template renders
  std::string prompt;         // completions: raw text
  std::string model;
  SamplingParams sampling;
  std::vector<std::string> stop;
  ToolSchemas schemas;
  ToolValidators validators;
  std::optional<uint64_t> seed;
  bool stream = false, include_usage = false, thinking = false;
};
[[nodiscard]] Result<ApiRequest> parse_chat_request(std::string_view body, const RequestDefaults&);
[[nodiscard]] Result<ApiRequest> parse_completion_request(std::string_view body, const RequestDefaults&);
}
