// The disk cache, one row per conversation, with the selected row's text on request.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <chrono>
#include <format>

namespace zero::serve {
namespace {
std::string size_text(uint64_t bytes) {
  const double mib = double(bytes) / double(1ULL << 20);
  return mib < 1024 ? std::format("{:.1f} MiB", mib) : std::format("{:.2f} GiB", mib / 1024);
}
std::string age(int64_t used) {
  const auto now = std::chrono::duration_cast<std::chrono::seconds>(std::chrono::system_clock::now().time_since_epoch());
  const auto seconds = std::max<int64_t>(0, now.count() - used);
  if (seconds < 120) return std::format("{} s ago", seconds);
  if (seconds < 7200) return std::format("{} min ago", seconds / 60);
  if (seconds < 172800) return std::format("{} h ago", seconds / 3600);
  return std::format("{} days ago", seconds / 86400);
}
// The preview wrapped to the frame, never more than a few rows.
std::vector<Row> wrapped_text(const Canvas& canvas, std::string_view text) {
  std::vector<Row> rows;
  while (!text.empty() && rows.size() < 6) {
    size_t end = 0, columns = 0;
    while (end < text.size() && (columns < canvas.inner || (static_cast<unsigned char>(text[end]) & 0xc0) == 0x80))
      columns += (static_cast<unsigned char>(text[end++]) & 0xc0) != 0x80;
    rows.push_back(canvas.line(text.substr(0, end)));
    text.remove_prefix(end);
  }
  return rows;
}
}

size_t cached_cursor(const Overview& now, uint64_t selected) {
  for (size_t i = 0; i < now.cache.rows.size(); ++i)
    if (now.cache.rows[i].key() == selected) return i;
  return 0;
}

std::vector<Section> cache_tab(const Canvas& canvas, size_t room) {
  const auto& cache = canvas.now.cache;
  const auto& view = canvas.view;
  if (!cache.limit && !cache.start_limit)
    return {{"disk cache", {canvas.line("off: start with --cache-disk DIR (or the model is released)", Ink::dim)}}};
  Section totals{"disk cache", {}};
  if (cache.limit)
    totals.rows.push_back(canvas.line(std::format("{} of {}", size_text(cache.used), size_text(cache.limit))));
  if (cache.start_limit)
    totals.rows.push_back(canvas.line(std::format("conversation starts {} of {}", size_text(cache.start_used),
                                                  size_text(cache.start_limit))));
  Section preview{"starts with", view.preview.empty() ? std::vector<Row>{} : wrapped_text(canvas, view.preview)};
  Section keys{"", {}};
  if (view.confirm != CacheAction::Kind::none)
    keys.rows.push_back(canvas.line(view.confirm == CacheAction::Kind::remove_all
        ? "press y to delete EVERY cached conversation, any other key to keep them"
        : "press y to delete the selected conversation, any other key to keep it", Ink::yellow));
  else
    keys.rows.push_back(canvas.line(view.message.empty() ? "↑↓ select · Enter show text · d delete · D delete all"
                                                         : view.message, Ink::dim));
  Section list{std::format("{} conversations", cache.rows.size()), {}};
  list.rows.push_back(canvas.line(std::format("  {:<14}{:>9}{:>12}{:>14}", "kind", "tokens", "size", "last used"), Ink::dim));
  const size_t taken = totals.size() + keys.size() + (preview.rows.empty() ? 0 : preview.size()) + 2;
  const size_t visible = room > taken ? room - taken : 1;
  const size_t cursor = cached_cursor(canvas.now, view.cached);
  for (size_t i = cursor >= visible ? cursor - visible + 1 : 0; i < cache.rows.size() && list.rows.size() <= visible; ++i) {
    const auto& row = cache.rows[i];
    auto out = canvas.row();
    out.add(i == cursor ? "▶ " : "  ", Ink::cyan)
        .add(std::format("{:<14}{:>9}{:>12}{:>14}", row.start ? "start" : "conversation", row.tokens.size(),
                         size_text(row.bytes), age(row.used)), i == cursor ? Ink::bold : Ink::plain);
    out.spot(Spot::Kind::cached, 0, out.width(), i);
    list.rows.push_back(std::move(out));
  }
  return {totals, list, preview, keys};
}
}
