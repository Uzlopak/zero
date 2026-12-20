#include "qwen-asr/prompt.hpp"
#include "qwen-asr/output.hpp"
#include "qwen-asr/tokenizer.hpp"

namespace zero::asr {
Result<Prompt> prepare_prompt(const Tokenizer& tokenizer, std::string_view context,
                              std::string_view language, size_t audio_rows, size_t output_budget) {
  constexpr size_t capacity = 65536;
  if (!audio_rows || !output_budget || audio_rows > capacity || output_budget > capacity - audio_rows)
    return failure("ASR prompt and output budget exceed context capacity");
  Prompt prompt;
  if (!language.empty()) {
    ZERO_ASSIGN(name, normalize_language(language));
    prompt.language = std::move(name);
  }
  std::string system("system\n");
  system.append(context);
  ZERO_ASSIGN(system_ids, encode_text(tokenizer, system));
  ZERO_ASSIGN(user_ids, encode_text(tokenizer, "user\n"));
  ZERO_ASSIGN(assistant_ids, encode_text(tokenizer, "assistant\n"));
  ZERO_ASSIGN(newline_ids, encode_text(tokenizer, "\n"));
  std::vector<int32_t> forced;
  if (!prompt.language.empty()) {
    ZERO_ASSIGN(ids, encode_text(tokenizer, "language " + prompt.language));
    forced = std::move(ids);
    forced.push_back(151704);
  }
  const size_t fixed = 7 + system_ids.size() + user_ids.size() + assistant_ids.size() +
                       2 * newline_ids.size() + forced.size();
  if (fixed > capacity - audio_rows - output_budget)
    return failure("ASR prompt and output budget exceed context capacity");
  prompt.ids.reserve(fixed + audio_rows);
  const auto append = [&](const auto& values) { prompt.ids.insert(prompt.ids.end(), values.begin(), values.end()); };
  prompt.ids.push_back(151644);
  append(system_ids);
  prompt.ids.push_back(151645);
  append(newline_ids);
  prompt.ids.push_back(151644);
  append(user_ids);
  prompt.ids.push_back(151669);
  prompt.audio_offset = prompt.ids.size();
  prompt.ids.insert(prompt.ids.end(), audio_rows, 151676);
  prompt.ids.push_back(151670);
  prompt.ids.push_back(151645);
  append(newline_ids);
  prompt.ids.push_back(151644);
  append(assistant_ids);
  append(forced);
  return prompt;
}
}
