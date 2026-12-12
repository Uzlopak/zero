#include "text/jinja_template_tokens.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>

namespace zero {
Status tokenize_jinja(const Tokenizer& tokenizer, const JinjaRender& render, ChatRequest& request) {
  // Both annotations use byte offsets in the original rendered text.
  // Track overlap separately so generation boundaries never split a BPE merge.
  std::vector<uint8_t> marked;
  if (request.assistant_masks) {
    marked.resize(render.text.size());
    for (auto [start, end] : render.spans) {
      if (start > end || end > marked.size()) return failure("invalid rendered generation span");
      std::ranges::fill(std::span(marked).subspan(start, end - start), 1);
    }
  }
  const std::string_view text = render.text;
  auto append_plain = [&](size_t start, size_t end) -> Status {
    if (start == end) return {};
    ZERO_ASSIGN(ids, tokenizer.encode(text.substr(start, end - start)));
    request.tokens.insert(request.tokens.end(), ids.begin(), ids.end());
    if (request.assistant_masks) {
      size_t offset = start;
      for (const auto id : ids) {
        ZERO_ASSIGN(bytes, tokenizer.decode(std::span(&id, 1)));
        if (bytes.size() > end - offset) return failure("invalid BPE token offset");
        request.assistant_masks->push_back(std::ranges::contains(std::span(marked).subspan(offset, bytes.size()), 1));
        offset += bytes.size();
      }
      if (offset != end) return failure("BPE token offsets do not cover the rendered text");
    }
    return {};
  };
  size_t plain = 0, literal = 0;
  for (size_t pos = 0; pos < text.size();) {
    const auto spelling = tokenizer.match_special(text.substr(pos));
    if (spelling.empty()) { ++pos; continue; }
    while (literal < render.literals.size() && render.literals[literal].second <= pos) ++literal;
    const auto end = pos + spelling.size();
    if (literal == render.literals.size() || render.literals[literal].first >= end) {
      ZERO_CHECK(append_plain(plain, pos));
      request.tokens.push_back(*tokenizer.special_id(spelling));
      if (request.assistant_masks)
        request.assistant_masks->push_back(std::ranges::contains(std::span(marked).subspan(pos, spelling.size()), 1));
      plain = end;
    }
    pos = end;
  }
  return append_plain(plain, text.size());
}
}
