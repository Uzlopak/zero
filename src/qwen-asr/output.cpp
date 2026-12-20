#include "qwen-asr/output.hpp"

#include <algorithm>
#include <array>
#include <cctype>
#include <vector>

namespace zero::asr {
namespace {
constexpr std::array<std::string_view, 30> languages = {
    "Chinese", "English", "Cantonese", "Arabic", "German", "French", "Spanish", "Portuguese",
    "Indonesian", "Italian", "Korean", "Russian", "Thai", "Vietnamese", "Japanese", "Turkish",
    "Hindi", "Malay", "Dutch", "Swedish", "Danish", "Finnish", "Polish", "Czech", "Filipino",
    "Persian", "Greek", "Romanian", "Hungarian", "Macedonian"};

std::string_view trim(std::string_view text) {
  constexpr std::string_view unicode_space[] = {"\xc2\x85", "\xc2\xa0", "\xe1\x9a\x80",
      "\xe2\x80\x80", "\xe2\x80\x81", "\xe2\x80\x82", "\xe2\x80\x83", "\xe2\x80\x84",
      "\xe2\x80\x85", "\xe2\x80\x86", "\xe2\x80\x87", "\xe2\x80\x88", "\xe2\x80\x89",
      "\xe2\x80\x8a", "\xe2\x80\xa8", "\xe2\x80\xa9", "\xe2\x80\xaf", "\xe2\x81\x9f",
      "\xe3\x80\x80"};
  const auto ascii_space = [](char c) {
    const auto byte = static_cast<unsigned char>(c);
    return std::isspace(byte) || (byte >= 0x1c && byte <= 0x1f);
  };
  bool changed = true;
  while (changed && !text.empty()) {
    changed = false;
    if (ascii_space(text.front())) { text.remove_prefix(1); changed = true; continue; }
    for (auto space : unicode_space)
      if (text.starts_with(space)) { text.remove_prefix(space.size()); changed = true; break; }
  }
  changed = true;
  while (changed && !text.empty()) {
    changed = false;
    if (ascii_space(text.back())) { text.remove_suffix(1); changed = true; continue; }
    for (auto space : unicode_space)
      if (text.ends_with(space)) { text.remove_suffix(space.size()); changed = true; break; }
  }
  return text;
}
std::string lower(std::string_view text) {
  std::string result(text);
  for (char& c : result) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
  return result;
}
std::vector<std::string_view> characters(std::string_view text) {
  std::vector<std::string_view> result;
  for (size_t i = 0; i < text.size();) {
    const auto c = static_cast<unsigned char>(text[i]);
    size_t n = c < 0x80 ? 1 : (c >= 0xc2 && c <= 0xdf ? 2 :
                                (c >= 0xe0 && c <= 0xef ? 3 : (c >= 0xf0 && c <= 0xf4 ? 4 : 1)));
    if (n > text.size() - i) n = 1;
    for (size_t j = 1; j < n; ++j)
      if ((static_cast<unsigned char>(text[i+j]) & 0xc0) != 0x80) { n = 1; break; }
    result.push_back(text.substr(i, n));
    i += n;
  }
  return result;
}
std::string fix_repetitions(std::string_view text) {
  auto chars = characters(text);
  std::vector<std::string_view> filtered;
  for (size_t i = 0; i < chars.size();) {
    size_t end = i + 1;
    while (end < chars.size() && chars[end] == chars[i]) ++end;
    const size_t count = end - i > 20 ? 1 : end - i;
    filtered.insert(filtered.end(), count, chars[i]);
    i = end;
  }
  std::string result;
  for (size_t i = 0; i < filtered.size();) {
    size_t matched = 0, end = i;
    if (filtered.size() - i >= 40) {
      for (size_t width = 1; width <= 20 && width <= (filtered.size() - i) / 20; ++width) {
        size_t pos = i + width;
        while (pos + width <= filtered.size() &&
               std::equal(filtered.begin() + static_cast<ptrdiff_t>(i),
                          filtered.begin() + static_cast<ptrdiff_t>(i + width),
                          filtered.begin() + static_cast<ptrdiff_t>(pos))) pos += width;
        if ((pos - i) / width >= 20) { matched = width; end = pos; break; }
      }
    }
    const size_t count = matched ? matched : 1;
    for (size_t j = 0; j < count; ++j) result.append(filtered[i+j]);
    i = matched ? end : i + 1;
  }
  return result;
}
}

Result<std::string> normalize_language(std::string_view language) {
  const auto name = lower(trim(language));
  for (auto candidate : languages)
    if (lower(candidate) == name) return std::string(candidate);
  return failure("unsupported ASR language: " + std::string(language), ErrorCode::invalid_argument);
}

void append_segment(std::string& text, std::string_view next, std::string_view previous_language,
                    std::string_view language) {
  // parse_output trims both ends. Restore a word separator for independent same-language phrases.
  if (!text.empty() && !next.empty() && !language.empty() && language == previous_language &&
      language != "Chinese" && language != "Cantonese" && language != "Japanese" && language != "Thai")
    text += ' ';
  text += next;
}

Transcript parse_output(std::string_view raw, std::string_view forced_language) {
  std::string text = fix_repetitions(trim(raw));
  if (text.empty()) return {};
  if (!forced_language.empty()) return {std::string(forced_language), std::move(text)};
  const auto tag = text.find("<asr_text>");
  if (tag == std::string::npos) return {{}, std::string(trim(text))};
  const auto meta = std::string_view(text).substr(0, tag);
  const auto content = trim(std::string_view(text).substr(tag + 10));
  if (lower(meta).find("language none") != std::string::npos) return {{}, std::string(content)};
  size_t start = 0;
  while (start < meta.size()) {
    const auto end = meta.find('\n', start);
    const auto line = trim(meta.substr(start, end == std::string_view::npos ? meta.size() - start : end - start));
    if (lower(line).starts_with("language ")) {
      auto name = lower(trim(line.substr(9)));
      if (!name.empty()) name[0] = static_cast<char>(std::toupper(static_cast<unsigned char>(name[0])));
      return {std::move(name), std::string(content)};
    }
    if (end == std::string_view::npos) break;
    start = end + 1;
  }
  return {{}, std::string(content)};
}
}
