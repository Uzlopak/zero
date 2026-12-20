#include "bench/asr_segment_sweep_align.hpp"
#include "bench/media_http.hpp"
#include <algorithm>
#include <cstdlib>
#include <format>
#include <memory>
#include <utf8proc.h>

namespace zero::asr_sweep {
namespace {
[[nodiscard]] Result<std::vector<std::string>> words(std::string_view s) {
  utf8proc_uint8_t *raw = nullptr;
  const auto n = utf8proc_map(reinterpret_cast<const uint8_t *>(s.data()), utf8proc_ssize_t(s.size()), &raw,
                              UTF8PROC_CASEFOLD);
  std::unique_ptr<uint8_t, decltype(&std::free)> data(raw, &std::free);
  if (n < 0)
    return failure("invalid UTF-8 transcript");
  struct Rune {
    std::string value;
    bool word;
  };
  std::vector<Rune> chars;
  for (utf8proc_ssize_t i = 0; i < n;) {
    utf8proc_int32_t c = 0;
    const auto len = utf8proc_iterate(data.get() + i, n - i, &c);
    if (len < 0)
      return failure("invalid UTF-8 transcript");
    const auto category = utf8proc_category(c);
    chars.push_back({std::string(reinterpret_cast<char *>(data.get() + i), size_t(len)),
                     c == '_' || (category >= UTF8PROC_CATEGORY_LU && category <= UTF8PROC_CATEGORY_LO) ||
                         (category >= UTF8PROC_CATEGORY_ND && category <= UTF8PROC_CATEGORY_NO)});
    i += len;
  }
  std::vector<std::string> result;
  for (size_t i = 0; i < chars.size();) {
    if (!chars[i].word) {
      ++i;
      continue;
    }
    std::string token;
    while (i < chars.size()) {
      if (chars[i].word)
        token += chars[i++].value;
      else if ((chars[i].value == "'" || chars[i].value == "’") && i + 1 < chars.size() && chars[i + 1].word)
        token += chars[i++].value;
      else
        break;
    }
    result.push_back(std::move(token));
  }
  return result;
}
struct Op {
  std::string_view kind;
  std::string ref, actual;
  size_t index;
};
using Words = std::vector<std::string>;
std::vector<size_t> costs(const Words &r, const Words &h, size_t r0, size_t r1, size_t h0, size_t h1,
                          bool rev) {
  std::vector<size_t> prev(h1 - h0 + 1), next(prev.size());
  for (size_t i = 0; i < prev.size(); ++i)
    prev[i] = i;
  for (size_t i = 0; i < r1 - r0; ++i) {
    next[0] = i + 1;
    for (size_t j = 0; j < h1 - h0; ++j)
      next[j + 1] =
          std::min({prev[j + 1] + 1, next[j] + 1,
                    prev[j] + size_t(r[rev ? r1 - 1 - i : r0 + i] != h[rev ? h1 - 1 - j : h0 + j])});
    prev.swap(next);
  }
  return prev;
}
void align(const Words &r, const Words &h, size_t r0, size_t r1, size_t h0, size_t h1, std::vector<Op> &out) {
  if (r0 == r1) {
    for (size_t j = h0; j < h1; ++j)
      out.push_back({"insert", {}, h[j], j});
    return;
  }
  if (h0 == h1) {
    for (size_t i = r0; i < r1; ++i)
      out.push_back({"delete", r[i], {}, h0});
    return;
  }
  if (r1 - r0 == 1 || h1 - h0 == 1) {
    const size_t nr = r1 - r0, nh = h1 - h0;
    std::vector<std::vector<size_t>> dp(nr + 1, std::vector<size_t>(nh + 1));
    for (size_t i = 0; i <= nr; ++i)
      dp[i][0] = i;
    for (size_t j = 0; j <= nh; ++j)
      dp[0][j] = j;
    for (size_t i = 1; i <= nr; ++i)
      for (size_t j = 1; j <= nh; ++j)
        dp[i][j] = std::min(
            {dp[i - 1][j] + 1, dp[i][j - 1] + 1, dp[i - 1][j - 1] + size_t(r[r0 + i - 1] != h[h0 + j - 1])});
    std::vector<Op> tail;
    size_t i = nr, j = nh;
    while (i || j) {
      if (i && j && r[r0 + i - 1] == h[h0 + j - 1] && dp[i][j] == dp[i - 1][j - 1]) {
        --i;
        --j;
      } else if (i && j && dp[i][j] == dp[i - 1][j - 1] + 1) {
        tail.push_back({"substitute", r[r0 + i - 1], h[h0 + j - 1], h0 + j - 1});
        --i;
        --j;
      } else if (i && dp[i][j] == dp[i - 1][j] + 1) {
        tail.push_back({"delete", r[r0 + i - 1], {}, h0 + j});
        --i;
      } else {
        tail.push_back({"insert", {}, h[h0 + j - 1], h0 + j - 1});
        --j;
      }
    }
    out.insert(out.end(), tail.rbegin(), tail.rend());
    return;
  }
  const size_t middle = (r0 + r1) / 2, width = h1 - h0;
  const auto best = [&] {
    auto f = costs(r, h, r0, middle, h0, h1, false), b = costs(r, h, middle, r1, h0, h1, true);
    size_t cut = 0;
    for (size_t j = 1; j <= width; ++j)
      if (f[j] + b[width - j] <= f[cut] + b[width - cut])
        cut = j;
    return cut;
  }();
  align(r, h, r0, middle, h0, h0 + best, out);
  align(r, h, middle, r1, h0 + best, h1, out);
}
std::string json(const Op &o) {
  std::string s = "{\"operation\":" + media::quote(o.kind);
  if (o.kind != "insert")
    s += ",\"reference\":" + media::quote(o.ref);
  if (o.kind != "delete")
    s += ",\"actual\":" + media::quote(o.actual);
  return s + ",\"hyp_index\":" + std::to_string(o.index) + "}";
}
} // namespace
Result<std::string> compare(std::string_view reference, const std::vector<std::string> &pieces) {
  ZERO_ASSIGN(ref, words(reference));
  std::vector<Words> parts;
  Words hyp;
  for (const auto &text : pieces) {
    ZERO_ASSIGN(part, words(text));
    hyp.insert(hyp.end(), part.begin(), part.end());
    parts.push_back(std::move(part));
  }
  std::vector<Op> ops;
  align(ref, hyp, 0, ref.size(), 0, hyp.size(), ops);
  size_t ins = 0, del = 0, sub = 0;
  std::string operations = "[";
  for (const auto &op : ops) {
    if (operations.size() > 1)
      operations += ',';
    operations += json(op);
    ins += op.kind == "insert";
    del += op.kind == "delete";
    sub += op.kind == "substitute";
  }
  operations += ']';
  std::string joins = "[";
  size_t index = 0;
  for (size_t i = 0; i + 1 < parts.size(); ++i) {
    const auto &a = parts[i];
    const auto &b = parts[i + 1];
    index += a.size();
    size_t overlap = 0;
    for (size_t n = 1; n <= std::min({a.size(), b.size(), size_t(12)}); ++n)
      if (std::equal(a.end() - std::ptrdiff_t(n), a.end(), b.begin()))
        overlap = n;
    if (joins.size() > 1)
      joins += ',';
    joins += "{\"hyp_word_index\":" + std::to_string(index) + ",\"repeated_words\":[";
    for (size_t j = a.size() - overlap; j < a.size(); ++j) {
      if (j > a.size() - overlap)
        joins += ',';
      joins += media::quote(a[j]);
    }
    joins += "],\"nearby_edits\":[";
    bool first = true;
    for (const auto &op : ops)
      if (op.index <= index + 5 && index <= op.index + 5) {
        if (!first)
          joins += ',';
        joins += json(op);
        first = false;
      }
    joins += "]}";
  }
  joins += ']';
  const auto wer = ref.empty() ? "null" : std::format("{}", double(ops.size()) / double(ref.size()));
  return std::format(
      "{{\"reference_words\":{},\"actual_words\":{},\"distance\":{},\"word_error_rate\":{},\"edits\":{{"
      "\"insertions\":{},\"deletions\":{},\"substitutions\":{}}},\"operations\":{},\"joins\":{}}}",
      ref.size(), hyp.size(), ops.size(), wer, ins, del, sub, operations, joins);
}
} // namespace zero::asr_sweep
