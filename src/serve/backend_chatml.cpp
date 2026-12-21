#include "serve/backend_files.hpp"
#include "serve/infill.hpp"

#include "text/jinja.hpp"

namespace zero::serve {
Status configure_chatml(ServeEngine& engine, const std::shared_ptr<Files>& files) {
  const Tokenizer& tokenizer = *files->tokenizer;
  const auto& meta = files->file.metadata();
  engine.vocabulary=uint32_t(tokenizer.size());
  engine.fim_tokens=find_fim_tokens(tokenizer);
  const auto source = meta.find("tokenizer.chat_template");
  if (source == meta.end() || source->second.text.empty()) return failure("GGUF has no chat template");
  ZERO_ASSIGN(compiled, JinjaTemplate::compile(source->second.text, {}, tokenizer.named_special_tokens()));
  auto format = std::make_shared<JinjaTemplate>(std::move(compiled));
  const auto start = tokenizer.special_id("<|im_start|>"), end = tokenizer.special_id("<|im_end|>");
  const auto think = tokenizer.special_id("<think>"), close = tokenizer.special_id("</think>");
  engine.reasoning_end=close;
  if (!start || !end) return failure("tokenizer lacks <|im_start|> or <|im_end|>");
  engine.encode_text = [files](std::string_view text) { return files->tokenizer->encode(text); };
  engine.chat_template = source->second.text;
  engine.tokenize = engine.encode_text;
  engine.detokenize = [files](std::span<const int32_t> tokens) { return files->tokenizer->decode(tokens); };
  engine.piece = [files](int32_t token) { return files->tokenizer->decode(std::span(&token, 1)); };
  engine.encode_chat = [format, files](const std::string& json) {
    return format->encode_request(*files->tokenizer, json);
  };
  engine.is_stop = [files, stop = *end](int32_t token) {
    return token == stop || token == files->tokenizer->eos_id();
  };
  // The template renders developer messages as system ones: "<|im_start|>system\n" opens both. The role and its
  // newline are matched together, so a user message beginning with the word "system" does not lead.
  ZERO_ASSIGN(system_role, tokenizer.encode("system\n"));
  std::vector<std::vector<uint32_t>> leading_roles(1);
  for (const int32_t token : system_role) leading_roles[0].push_back(uint32_t(token));
  // Message text is never tokenized as a control token, so every marker begins a message.
  engine.message_starts = [marker = uint32_t(*start), leading_roles = std::move(leading_roles)](std::span<const uint32_t> prompt) {
    auto starts = message_starts(prompt, marker);
    const size_t first = conversation_start(prompt, starts, leading_roles);
    return PromptMessages{std::move(starts), first};
  };
  engine.parser = [think, close](const ChatRequest& request, const ApiRequest& api) {
    const bool open = think && close && prompt_ends_in_think(request.tokens, *think, *close);
    return tagged_parser(api.schemas, open, api.parallel_tool_calls);
  };
  return {};
}
}
