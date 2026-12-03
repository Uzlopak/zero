#include "jinja_template_tokens.hpp"
#include "tokenizer.hpp"

#include <algorithm>

namespace zero {
Status tokenize_jinja(const Tokenizer& tokenizer, const JinjaRender& render, ChatRequest& request) {
  // Byte offsets refer to the rendered UTF-8 string before undoing literal '<<'.
  // Track overlap separately so generation boundaries never split a BPE merge.
  std::vector<uint8_t> marked;
  if (request.assistant_masks) {
    marked.resize(render.text.size());
    for (auto [start, end] : render.spans) {
      if (start > end || end > marked.size()) return failure("invalid rendered generation span");
      std::ranges::fill(std::span(marked).subspan(start, end - start), 1);
    }
  }
  std::string plain;
  std::vector<uint8_t> plain_mask;
  auto flush = [&]() -> Status {
    if (plain.empty()) return {};
    ZERO_ASSIGN(ids, tokenizer.encode(plain));
    request.tokens.insert(request.tokens.end(), ids.begin(), ids.end());
    if (request.assistant_masks) {
      size_t offset = 0;
      for (const int32_t id : ids) {
        ZERO_ASSIGN(bytes, tokenizer.decode(std::span(&id, 1)));
        if (bytes.size() > plain.size() - offset) return failure("invalid BPE token offset");
        const auto token = std::span(plain_mask).subspan(offset, bytes.size());
        request.assistant_masks->push_back(std::ranges::contains(token, 1));
        offset += bytes.size();
      }
      if (offset != plain.size()) return failure("BPE token offsets do not cover the rendered text");
      plain_mask.clear();
    }
    plain.clear();
    return {};
  };
  const std::string_view text = render.text;
  for (size_t pos = 0; pos < text.size();) {
    const auto next = text.find('<', pos);
    const auto stop = next == text.npos ? text.size() : next;
    plain.append(text.substr(pos, stop - pos));
    if (request.assistant_masks) plain_mask.append_range(std::span(marked).subspan(pos, stop - pos));
    if (stop == text.size()) break;
    pos = stop;
    const auto rest = text.substr(pos);
    if (rest.starts_with("<|")) {
      const auto end = rest.find("|>");
      if (end != rest.npos) {
        const auto id = tokenizer.special_id(rest.substr(0, end + 2));
        if (!id) return failure("unknown template control token");
        ZERO_CHECK(flush());
        request.tokens.push_back(*id);
        if (request.assistant_masks)
          request.assistant_masks->push_back(std::ranges::contains(std::span(marked).subspan(pos, end + 2), 1));
        pos += end + 2;
        continue;
      }
    }
    const size_t consumed = rest.starts_with("<<") ? 2 : 1;
    plain += '<';
    if (request.assistant_masks)
      plain_mask.push_back(std::ranges::contains(std::span(marked).subspan(pos, consumed), 1));
    pos += consumed;
  }
  return flush();
}
}
