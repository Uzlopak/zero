#include "serve/api.hpp"

#include <algorithm>

namespace zero::serve {
uint64_t CachedConversation::key() const {
  uint64_t value = 14695981039346656037ull ^ identity ^ uint64_t(start);
  for (const auto token : tokens) value = (value ^ token) * 1099511628211ull;
  return value;
}

CacheListing ServeApi::cache_listing() const {
  return engine_.cache_browser.list ? engine_.cache_browser.list() : CacheListing{};
}

Status ServeApi::cache_remove(const CachedConversation& row) {
  if (!engine_.cache_browser.remove) return failure("there is no disk cache");
  return engine_.cache_browser.remove(row);
}

// The start of the last message the row holds; the whole prompt's start for a conversation start.
std::string ServeApi::cache_preview(const CachedConversation& row) const {
  constexpr size_t shown = 200, short_piece = 8;
  size_t begin = 0;
  if (!row.start && engine_.message_starts) {
    const auto starts = engine_.message_starts(row.tokens).starts;
    for (size_t i = starts.size(); i--;) {
      begin = starts[i];
      if (row.tokens.size() - begin >= short_piece) break;
    }
  }
  if (!engine_.detokenize) return "this model cannot show text";
  const auto count = std::min(shown, row.tokens.size() - std::min(begin, row.tokens.size()));
  std::vector<int32_t> ids(row.tokens.begin() + std::ptrdiff_t(begin), row.tokens.begin() + std::ptrdiff_t(begin + count));
  auto text = engine_.detokenize(ids);
  if (!text) return text.error().message;
  std::ranges::replace_if(*text, [](unsigned char c) { return c < 0x20 || c == 0x7f; }, ' ');
  return *text;
}
}
