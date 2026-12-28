#pragma once
#include "core/filters.hpp"
#include "core/status.hpp"
#include "core/penalties.hpp"
#include "serve/json_schema.hpp"
#include "core/grammar.hpp"
#include "model/projector.hpp"

#include <atomic>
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
  PenaltyParams penalties{};
  int64_t reasoning_budget=-1;
  std::optional<int32_t> reasoning_end{};
  const std::atomic<bool>* answer_now=nullptr;  // turns true when the thinking is to end at once
  SamplingFilters filters{};
};
// XML argument encoding hints: "string" preserves text; other types permit JSON parsing.
using ToolSchemas = std::map<std::string, std::map<std::string, std::string>, std::less<>>;
struct ToolDefinition { JsonSchema validator; std::string source; bool strict = false; };
using ToolValidators = std::map<std::string, ToolDefinition, std::less<>>;
class ToolConstraintCache;
struct RequestDefaults {
  SamplingParams sampling;
  bool thinking = false;
  bool fill_empty_assistant = true;  // templates that reject a null content
  bool named_effort = false;         // the template wants reasoning_effort as xhigh, high, low or off
  bool ignore_unsupported = false;  // options the server cannot honour (not n above 1) are dropped, not rejected
  bool constrain_tools = false;  // opt in when a client sends only ordinary automatic tool calls
  ToolConstraintCache* tool_cache = nullptr;
  bool vision = false;
  bool audio = false;
};
struct AudioPart {
  std::vector<uint8_t> wav;
  size_t offset;  // Empty JSON string to replace before template rendering.
};
struct ApiRequest {
  enum class ConstraintReply { native, json, tool };
  std::string template_json;  // chat: the request the chat template renders
  std::vector<ImageBytes> images;
  std::vector<AudioPart> audio;
  std::string prompt;         // completions: raw text
  std::string assistant_prefix;  // literal text of an explicitly continued assistant turn
  std::string input_prefix, input_suffix;  // /infill: text surrounding the insertion
  std::string model;
  std::optional<std::string> session_id;
  SamplingParams sampling;
  std::vector<std::string> stop;
  ToolSchemas schemas;
  ToolValidators validators;
  std::shared_ptr<const ByteGrammar> grammar;
  std::optional<JsonSchema> response_schema;
  ConstraintReply constraint_reply = ConstraintReply::native;
  std::string format_instruction;
  std::string followup_instruction;
  std::string tools_json;
  bool constraint_content_json = false;
  bool parallel_tool_calls = true;
  std::optional<uint64_t> seed;
  bool stream = false, return_progress = false, include_usage = false, thinking = false;
  bool reasoning_control = false;  // the thinking may be ended through /v1/chat/completions/control
};
[[nodiscard]] Result<std::vector<uint8_t>> decode_media(std::string_view, size_t limit);
[[nodiscard]] Result<ImageBytes> image_data_url(std::string_view);
[[nodiscard]] Result<ApiRequest> parse_chat_request(std::string_view body, const RequestDefaults&);
[[nodiscard]] Result<ApiRequest> parse_completion_request(std::string_view body, const RequestDefaults&);
[[nodiscard]] Result<ApiRequest> parse_infill_request(std::string_view body, const RequestDefaults&);
}
