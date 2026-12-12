#include "text/tokenizer_pretokenize.hpp"

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <string>

namespace zero {
namespace {

using std::size_t;

enum class Category : uint8_t { other, upper, lower, uncased, mark, number, space, end };
#include "text/tokenizer_unicode_data.inc"

Category classify(char32_t cp) {
  if (cp < 128) {
    if (cp >= U'A' && cp <= U'Z') return Category::upper;
    if (cp >= U'a' && cp <= U'z') return Category::lower;
    if (cp >= U'0' && cp <= U'9') return Category::number;
    if (cp == U' ' || (cp >= U'\t' && cp <= U'\r')) return Category::space;
    return Category::other;
  }
  const auto it = std::ranges::upper_bound(kCategoryStarts, (uint32_t(cp) << 3) | 7u);
  return static_cast<Category>(it[-1] & 7u);
}

struct Rune {
  size_t end;
  char32_t cp;
  Category category;
};

Rune read(std::string_view text, size_t pos) {
  if (pos == text.size()) return {pos, 0, Category::end};
  const auto first = static_cast<uint8_t>(text[pos]);
  if (first < 128) return {pos + 1, first, classify(first)};

  // Malformed UTF-8 contributes one opaque, non-letter byte at a time.
  const Rune invalid{pos + 1, 0, Category::other};
  if (first < 0xc2 || first > 0xf4) return invalid;
  const size_t width = first < 0xe0 ? 2 : first < 0xf0 ? 3 : 4;
  if (width > text.size() - pos) return invalid;
  char32_t cp = first & (0x7fu >> width);
  for (size_t i = 1; i < width; ++i) {
    const auto byte = static_cast<uint8_t>(text[pos + i]);
    if ((byte & 0xc0u) != 0x80u) return invalid;
    cp = (cp << 6u) | (byte & 0x3fu);
  }
  if ((width == 3 && cp < 0x800) || (width == 4 && cp < 0x10000) ||
      (cp >= 0xd800 && cp <= 0xdfff) || cp > 0x10ffff) return invalid;
  return {pos + width, cp, classify(cp)};
}

bool letter(Category c) {
  return c == Category::upper || c == Category::lower || c == Category::uncased;
}
bool symbol(Category c) {
  return c == Category::other || c == Category::mark;
}
bool newline(char32_t cp) { return cp == U'\r' || cp == U'\n'; }

size_t contraction_end(std::string_view text, size_t pos, bool ignore_case) {
  if (pos == text.size() || text[pos] != '\'') return pos;
  const auto tail = text.substr(pos + 1);
  // Unicode case folding adds long s to the ASCII contraction letters.
  if (ignore_case && tail.starts_with("\xc5\xbf")) return pos + 3;
  constexpr std::string_view suffixes[] = {"s", "t", "re", "ve", "m", "ll", "d"};
  for (auto suffix : suffixes) {
    if (tail.size() < suffix.size()) continue;
    size_t i = 0;
    for (; i < suffix.size(); ++i) {
      char c = tail[i];
      if (ignore_case && c >= 'A' && c <= 'Z') c += 'a' - 'A';
      if (c != suffix[i]) break;
    }
    if (i == suffix.size()) return pos + 1 + i;
  }
  return pos;
}

size_t whitespace_end(std::string_view text, size_t pos, Rune r, bool inkling) {
  size_t previous = pos;
  size_t newline_end = pos;
  const size_t start = pos;
  while (r.category == Category::space) {
    if (inkling && newline(r.cp)) newline_end = r.end;
    previous = pos;
    pos = r.end;
    r = read(text, pos);
  }
  if (newline_end != start) return newline_end;
  // \s+(?!\S) keeps a trailing run, or backtracks by one rune before text.
  return r.category != Category::end && previous != start ? previous : pos;
}

// openai/gpt-2 src/encoder.py. The optional prefix in the three run
// alternatives is one ASCII space and contractions are case sensitive.
size_t gpt2_end(std::string_view text, size_t pos, Rune first) {
  if (const auto end = contraction_end(text, pos, false); end != pos) return end;
  Rune r = first.cp == U' ' ? read(text, first.end) : first;
  const auto group = [](Category c) {
    if (letter(c)) return Category::uncased;
    return c == Category::mark ? Category::other : c;
  };
  const Category kind = group(r.category);
  if (kind == Category::space || kind == Category::end)
    return whitespace_end(text, pos, first, false);
  do {
    pos = r.end;
    r = read(text, pos);
  } while (group(r.category) == kind);
  return pos;
}

size_t inkling_word_end(std::string_view text, size_t pos, Rune first) {
  const bool prefix = !letter(first.category) && first.category != Category::number &&
                      !newline(first.cp);
  Rune r = prefix ? read(text, first.end) : first;
  const size_t start = prefix ? first.end : pos;
  size_t upper_end = start;
  size_t overlap_end = start;
  while (r.category == Category::upper || r.category == Category::uncased ||
         r.category == Category::mark) {
    if (r.category != Category::upper) overlap_end = r.end;
    upper_end = r.end;
    r = read(text, upper_end);
  }
  size_t lower_end = upper_end;
  while (r.category == Category::lower || r.category == Category::uncased ||
         r.category == Category::mark) {
    lower_end = r.end;
    r = read(text, lower_end);
  }
  if (lower_end != upper_end) return lower_end;
  // The first regex alternative requires a lower-class rune. Backtrack
  // into the greedy upper run, or give back a combining-mark prefix.
  if (overlap_end != start) return overlap_end;
  if (prefix && first.category == Category::mark) return first.end;
  // The second alternative permits zero lower-class runes.
  return upper_end != start ? upper_end : pos;
}

// thinkingmachines/Inkling-2-Mini tokenizer.json (c9d02830), isolated Split
// before ByteLevel. Keep the regex alternatives in their original order.
size_t inkling_end(std::string_view text, size_t pos, Rune first) {
  if (const auto end = inkling_word_end(text, pos, first); end != pos)
    return contraction_end(text, end, true);
  if (first.category == Category::number) {
    pos = first.end;
    for (unsigned n = 1; n < 3; ++n) {
      const Rune r = read(text, pos);
      if (r.category != Category::number) break;
      pos = r.end;
    }
    return pos;
  }
  Rune r = first.cp == U' ' ? read(text, first.end) : first;
  if (!symbol(r.category)) return whitespace_end(text, pos, first, true);
  do {
    pos = r.end;
    r = read(text, pos);
  } while (symbol(r.category));
  while (newline(r.cp) || r.cp == U'/') {
    pos = r.end;
    r = read(text, pos);
  }
  return pos;
}

// Qwen3.5: ASCII case-insensitive contractions; one optional non-letter,
// non-number, non-newline prefix before a letter/mark run; single digits.
size_t qwen35_end(std::string_view text, size_t pos, Rune first) {
  if (!text.substr(pos).starts_with("'\xc5\xbf"))
    if (const auto end = contraction_end(text, pos, true); end != pos) return end;
  const auto word = [](Category c) { return letter(c) || c == Category::mark; };
  const bool prefix = !letter(first.category) && first.category != Category::number && !newline(first.cp);
  Rune r = prefix ? read(text, first.end) : first;
  if (!word(r.category)) r = first;
  if (word(r.category)) {
    do {
      pos = r.end;
      r = read(text, pos);
    } while (word(r.category));
    return pos;
  }
  if (first.category == Category::number) return first.end;
  r = first.cp == U' ' ? read(text, first.end) : first;
  if (r.category != Category::other) return whitespace_end(text, pos, first, true);
  do {
    pos = r.end;
    r = read(text, pos);
  } while (r.category == Category::other);
  while (newline(r.cp)) {
    pos = r.end;
    r = read(text, pos);
  }
  return pos;
}

}  // namespace

Result<std::vector<std::string_view>> tokenizer_pretokenize(std::string_view text, std::string_view pre) {
  const bool inkling = pre == "inkling2";
  const bool qwen35 = pre == "qwen35" || pre == "qwen4";  // they differ only in ignore_merges
  if (!inkling && !qwen35 && !pre.empty() && pre != "gpt2" && pre != "gpt-2" && pre != "default")
    return failure("unsupported BPE pre-tokenizer: " + std::string(pre),ErrorCode::unsupported);
  std::vector<std::string_view> pieces;
  for (size_t pos = 0; pos < text.size();) {
    const Rune first = read(text, pos);
    const auto end = inkling ? inkling_end(text, pos, first)
        : qwen35 ? qwen35_end(text, pos, first) : gpt2_end(text, pos, first);
    pieces.push_back(text.substr(pos, end - pos));
    pos = end;
  }
  return pieces;
}

}  // namespace zero
