#include "qwen-asr/tokenizer.hpp"

#include <simdjson.h>
#include <unordered_set>

namespace zero::asr {
namespace {
constexpr size_t kVocabulary = 151705;
[[nodiscard]] Status check_unique(simdjson::dom::object object) {
  std::unordered_set<std::string_view> names;
  for (const auto field : object)
    if (!names.insert(field.key).second)
      return failure("duplicate tokenizer JSON field: " + std::string(field.key), ErrorCode::validation);
  return {};
}
[[nodiscard]] Status add_token(Tokenizer::ByteBpe& source, std::vector<bool>& seen,
                               uint64_t id, std::string_view token) {
  if (id >= kVocabulary || seen[size_t(id)] || token.empty())
    return failure("invalid or duplicate Qwen3-ASR vocabulary ID", ErrorCode::validation);
  source.tokens[size_t(id)] = token;
  seen[size_t(id)] = true;
  return {};
}
}

Result<Tokenizer> load_tokenizer(std::string_view vocab_json, std::string_view merges,
                                 std::string_view tokenizer_config) {
  Tokenizer::ByteBpe source;
  source.tokens.resize(kVocabulary);
  std::vector<bool> seen(kVocabulary);
  simdjson::dom::parser vocab_parser;
  simdjson::dom::object vocab;
  if (vocab_parser.parse(vocab_json).get_object().get(vocab))
    return failure("invalid Qwen3-ASR vocabulary JSON", ErrorCode::validation);
  std::unordered_set<std::string_view> names;
  for (const auto field : vocab) {
    uint64_t id{};
    if (!names.insert(field.key).second || field.value.get(id))
      return failure("invalid Qwen3-ASR vocabulary entry", ErrorCode::validation);
    ZERO_CHECK(add_token(source, seen, id, field.key));
  }
  simdjson::dom::parser config_parser;
  simdjson::dom::object config, added;
  if (config_parser.parse(tokenizer_config).get_object().get(config) ||
      config["added_tokens_decoder"].get_object().get(added))
    return failure("invalid Qwen3-ASR tokenizer configuration", ErrorCode::validation);
  ZERO_CHECK(check_unique(config));
  std::unordered_set<std::string_view> keys;
  for (const auto field : added) {
    if (!keys.insert(field.key).second) return failure("duplicate added token ID", ErrorCode::validation);
    ZERO_ASSIGN(id, parse_number<uint64_t>(field.key, "added token ID"));
    simdjson::dom::object entry;
    std::string_view content;
    bool special = false;
    if (field.value.get_object().get(entry) || entry["content"].get(content) || entry["special"].get(special))
      return failure("invalid added token", ErrorCode::validation);
    ZERO_CHECK(check_unique(entry));
    ZERO_CHECK(add_token(source, seen, id, content));
    if (special) source.special_ids.push_back(static_cast<int32_t>(id));
    else source.added_ids.push_back(static_cast<int32_t>(id));
  }
  if (std::ranges::find(seen, false) != seen.end())
    return failure("Qwen3-ASR tokenizer has missing IDs", ErrorCode::validation);
  for (const auto& [id, value] : {std::pair{151643, "<|endoftext|>"}, {151644, "<|im_start|>"},
                                  {151645, "<|im_end|>"}, {151669, "<|audio_start|>"},
                                  {151670, "<|audio_end|>"}, {151676, "<|audio_pad|>"},
                                  {151704, "<asr_text>"}})
    if (source.tokens[size_t(id)] != value)
      return failure("unexpected Qwen3-ASR control token", ErrorCode::validation);
  source.eos = 151645;
  source.pad = 151643;
  const auto newline = merges.find('\n');
  if (newline == std::string_view::npos || merges.substr(0, newline) != "#version: 0.2")
    return failure("invalid Qwen3-ASR merge header", ErrorCode::validation);
  merges.remove_prefix(newline + 1);
  while (!merges.empty()) {
    const auto end = merges.find('\n');
    auto line = merges.substr(0, end);
    if (!line.empty() && line.back() == '\r') line.remove_suffix(1);
    if (line.empty()) return failure("empty Qwen3-ASR merge", ErrorCode::validation);
    source.merges.emplace_back(line);
    if (end == std::string_view::npos) break;
    merges.remove_prefix(end + 1);
  }
  return Tokenizer::create_qwen2(std::move(source));
}
}
