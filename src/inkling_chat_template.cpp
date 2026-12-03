#include "model_cli.hpp"
#include "gguf.hpp"
#include "tokenizer.hpp"

#include <algorithm>

namespace zero::model_cli_detail {
namespace {
constexpr std::string_view probe_text = "Inkling template probe";

[[nodiscard]] Result<int32_t> special(const Tokenizer& tokenizer, std::string_view spelling) {
  if (const auto id = tokenizer.special_id(spelling)) return *id;
  return failure("missing Inkling special token " + std::string(spelling), ErrorCode::validation);
}

[[nodiscard]] Result<JinjaTemplate> select_template(const GgufFile& file, const Tokenizer& tokenizer,
                                                    std::span<const int32_t> user_frame, std::string_view directory) {
  const auto compile = [&](std::string_view source, bool sole_choice) -> Result<JinjaTemplate> {
    ZERO_ASSIGN(format, JinjaTemplate::compile(source, directory, tokenizer.named_special_tokens()));
    const auto probe = format.encode(tokenizer, probe_text, std::nullopt, true, 0);
    if (!probe) {
      // An explicitly selected template can require tools or other request data.
      // Only a successful probe can distinguish alternatives without a default.
      if (sole_choice) return format;
      return std::unexpected(probe.error());
    }
    if (std::ranges::contains_subrange(*probe, user_frame)) return format;
    return failure("chat template does not emit an Inkling user message", ErrorCode::unsupported);
  };

  constexpr uint32_t string = 8, array = 9;
  const auto& meta = file.metadata();
  for (const char* key : {"tokenizer.chat_template", "tokenizer.chat_template.default",
                          "tokenizer.chat_templates.default"}) {
    const auto it = meta.find(key);
    if (it != meta.end() && it->second.type == string && !it->second.text.empty())
      return compile(it->second.text, true);
  }
  const auto it = meta.find("tokenizer.chat_templates");
  if (it != meta.end()) {
    const auto& entries = it->second;
    if (entries.type == string && !entries.text.empty()) return compile(entries.text, true);
    if (entries.type == array && entries.array_type == string) {
      std::vector<std::string_view> sources;
      for (auto source : entries.strings) {
        const auto named = meta.find("tokenizer.chat_template." + std::string(source));
        if (named != meta.end() && named->second.type == string) source = named->second.text;
        if (!source.empty() && !std::ranges::contains(sources, source)) sources.push_back(source);
      }
      if (sources.size() == 1) return compile(sources.front(), true);
      std::optional<JinjaTemplate> selected;
      std::optional<Error> first_error;
      for (const auto source : sources) {
        auto candidate = compile(source, false);
        if (!candidate) {
          if (!first_error) first_error = std::move(candidate.error());
          continue;
        }
        if (selected) return failure("ambiguous Inkling chat templates", ErrorCode::validation);
        selected = std::move(*candidate);
      }
      if (selected) return std::move(*selected);
      if (first_error) return std::unexpected(std::move(*first_error));
    }
  }
  return failure("GGUF has no embedded chat template", ErrorCode::unsupported);
}
}

Result<InklingChat> InklingChat::create(const GgufFile& file, const Tokenizer& tokenizer, std::string_view directory) {
  const auto& meta = file.metadata();
  const auto architecture = meta.find("general.architecture");
  if (architecture == meta.end() || architecture->second.text != "inkling2_loop")
    return failure("Inkling chat requires an inkling2_loop GGUF", ErrorCode::unsupported);
  const auto tokenizer_model = meta.find("tokenizer.ggml.model");
  if (tokenizer_model == meta.end() || tokenizer_model->second.text != "gpt2")
    return failure("Inkling chat requires a byte-level GPT-2 tokenizer", ErrorCode::unsupported);
  ZERO_CHECK(special(tokenizer, "<|message_system|>"));
  ZERO_ASSIGN(user, special(tokenizer, "<|message_user|>"));
  ZERO_ASSIGN(model, special(tokenizer, "<|message_model|>"));
  ZERO_ASSIGN(text, special(tokenizer, "<|content_text|>"));
  ZERO_ASSIGN(end, special(tokenizer, "<|end_message|>"));
  ZERO_ASSIGN(stop, special(tokenizer, "<|content_model_end_sampling|>"));
  if ((tokenizer.eos_id() != stop && tokenizer.eot_id() != stop) ||
      tokenizer.eos_id() == end || tokenizer.eot_id() == end)
    return failure("GGUF EOS/EOT must identify Inkling's end of sampling", ErrorCode::validation);

  ZERO_ASSIGN(probe_content, tokenizer.encode(probe_text));
  std::vector<int32_t> user_frame{user, text};
  user_frame.insert(user_frame.end(), probe_content.begin(), probe_content.end());
  user_frame.push_back(end);
  const auto tools = meta.find("tokenizer.chat_template.tool_use");
  const bool has_tools = tools != meta.end() && tools->second.type == 8 && !tools->second.text.empty();
  auto format = select_template(file, tokenizer, user_frame, directory);
  if (!format && !has_tools) return std::unexpected(format.error());
  InklingChat chat(tokenizer, std::move(format));
  if (has_tools)
    chat.tool_format_.emplace(JinjaTemplate::compile(tools->second.text, directory, tokenizer.named_special_tokens()));
  chat.model_ = model;
  chat.text_ = text;
  chat.end_ = end;
  chat.stop_ = stop;
  return chat;
}
}
