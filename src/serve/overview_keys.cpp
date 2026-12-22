#include "serve/overview_keys.hpp"
#include "serve/overview_draw.hpp"
#include "serve/overview_stats.hpp"

#include <algorithm>
#include <charconv>

namespace zero::serve {
namespace {
constexpr size_t page = 10;
template <class T, size_t N> T next(const std::array<T, N>& values, const T& current) {
  const auto at = std::ranges::find(values, current);
  return at == values.end() || at + 1 == values.end() ? values.front() : at[1];
}
void open(View& view, size_t tab) {
  view.tab = Tab(tab % tab_count);
  view.scroll = view.point = 0;
  view.inspecting = view.typing = false;
  view.moment.reset();
  view.cell.reset();
  view.confirm = CacheAction::Kind::none;
  view.preview.clear();
  view.message.clear();
}
// `steps` towards the top of the screen (negative) or the bottom.
void move(View& view, std::ptrdiff_t steps, const Overview& now, const History& history) {
  const auto shift = [](size_t value, std::ptrdiff_t by, size_t limit) {
    return size_t(std::clamp<std::ptrdiff_t>(std::ptrdiff_t(value) + by, 0, std::ptrdiff_t(limit)));
  };
  if (view.tab == Tab::cache) {
    const auto& rows = now.cache.rows;
    if (rows.empty()) return;
    view.cached = rows[shift(cached_cursor(now, view.cached), steps, rows.size() - 1)].key();
    view.preview.clear();
    view.message.clear();
  } else if (view.tab == Tab::requests) {
    const auto rows = request_list(now, view.outcome, view.search);
    if (rows.empty()) return;
    const auto at = std::ranges::find(rows, view.selected, &ListRow::id);
    view.selected = rows[shift(at == rows.end() ? 0 : size_t(at - rows.begin()), steps, rows.size() - 1)].id;
  } else if (view.tab == Tab::log) view.scroll = shift(view.scroll, -steps, history.log.size());
  else if (view.tab == Tab::hardware) view.scroll = shift(view.scroll, steps, 7);
  else if (view.tab == Tab::experts) {
    if (now.experts && now.experts->layers) view.layer = shift(view.layer, steps, now.experts->layers - 1);
  } else if (view.tab == Tab::timing || view.tab == Tab::speculation)
    view.point = shift(view.point, steps, std::min(now.recent.size(), view.range) ? std::min(now.recent.size(), view.range) - 1 : 0);
}

// `h` and `l`: the pointer's column on the graphs or the map, starting at the right and the left edge.
void slide(View& view, std::ptrdiff_t step, const Overview& now) {
  const auto shift = [&](std::optional<size_t>& column, size_t columns) {
    if (!columns) return;
    const auto from = std::ptrdiff_t(column.value_or(step < 0 ? columns : size_t(-1)));
    column = size_t(std::clamp<std::ptrdiff_t>((column ? std::min<std::ptrdiff_t>(from, std::ptrdiff_t(columns) - 1) : from) + step,
                                               0, std::ptrdiff_t(columns) - 1));
  };
  // The graph is narrower than the screen by the frame and its labels.
  if (view.tab == Tab::hardware) shift(view.moment, view.width > 18 ? view.width - 18 : 0);
  if (view.tab == Tab::experts && now.experts && now.experts->experts) shift(view.cell, expert_columns(now.experts->experts, view.width > 4 ? view.width - 4 : 0).count);
}

// An SGR mouse report, `ESC [ < button ; column ; row` and `M` (press or motion) or `m` (release).
void mouse(View& view, std::string_view report, const Overview& now, const History& history, std::span<const Spot> spots) {
  if (!report.ends_with('M')) return;
  std::array<size_t, 3> numbers{};
  const char* at = report.data() + 3;
  for (auto& number : numbers) {
    const auto parsed = std::from_chars(at, report.data() + report.size(), number);
    if (parsed.ec != std::errc{}) return;
    at = parsed.ptr + 1;
  }
  const auto [button, column, row] = numbers;
  if (button == 64) return move(view, -1, now, history);  // the wheel
  if (button == 65) return move(view, 1, now, history);
  if (!column || !row) return;
  const size_t x = column - 1, y = row - 1;
  const bool press = button == 0;
  for (const auto& spot : spots) {
    if (spot.y != y || x < spot.x || x >= spot.x + spot.width) continue;
    if (spot.kind == Spot::Kind::tab && press) open(view, spot.index);
    else if (spot.kind == Spot::Kind::cached && press && spot.index < now.cache.rows.size())
      view.cached = now.cache.rows[spot.index].key(), view.preview.clear(), view.confirm = CacheAction::Kind::none;
    else if (spot.kind == Spot::Kind::moment) view.moment = x - spot.x;
    else if (spot.kind == Spot::Kind::expert) view.layer = spot.index, view.cell = (x - spot.x) / spot.step;
    return;
  }
}

// Consumes one key.
void key(View& view, std::string_view& bytes, const Overview& now, const History& history, std::span<const Spot> spots) {
  const auto take = [&](std::string_view sequence) {
    if (!bytes.starts_with(sequence)) return false;
    bytes.remove_prefix(sequence.size());
    return true;
  };
  const auto at = size_t(view.tab);
  if (view.confirm != CacheAction::Kind::none) {  // only y deletes; anything else keeps
    if (bytes.front() == 'y') view.action = {view.confirm, view.cached};
    view.confirm = CacheAction::Kind::none;
    bytes.remove_prefix(1);
    return;
  }
  if (bytes.starts_with("\x1b[<")) {
    const auto end = bytes.find_first_of("Mm");
    const auto report = bytes.substr(0, end == std::string_view::npos ? bytes.size() : end + 1);
    bytes.remove_prefix(report.size());
    return mouse(view, report, now, history, spots);
  }
  if (take("\x1b[A")) return move(view, -1, now, history);
  if (take("\x1b[B")) return move(view, 1, now, history);
  if (take("\x1b[5~")) return move(view, -std::ptrdiff_t(page), now, history);
  if (take("\x1b[6~")) return move(view, std::ptrdiff_t(page), now, history);
  if (take("\x1b[C")) return open(view, at + 1);
  if (take("\x1b[D") || take("\x1b[Z")) return open(view, at + tab_count - 1);
  const char c = bytes.front();
  bytes.remove_prefix(1);
  if (view.typing) {  // the search takes every printable key, digits included
    if (c == '\r' || c == '\n') view.typing = false;
    else if (c == '\x1b') view.typing = false, view.search.clear();
    else if ((c == '\x7f' || c == '\b') && !view.search.empty()) view.search.pop_back();
    else if (c >= ' ' && c < 0x7f) view.search += c;
    return;
  }
  if (c == '\t') return open(view, at + 1);
  if (c >= '1' && c < char('1' + tab_count)) return open(view, size_t(c - '1'));
  if (c == '\x1b' || c == '\x7f') view.inspecting = false, view.moment.reset(), view.cell.reset(), view.preview.clear();
  else if (view.tab == Tab::cache && (c == '\r' || c == '\n' || c == 'd' || c == 'D')) {
    if (now.cache.rows.empty()) return;
    view.cached = now.cache.rows[cached_cursor(now, view.cached)].key();  // the row the cursor is drawn on
    view.message.clear();
    if (c == 'd') view.confirm = CacheAction::Kind::remove;
    else if (c == 'D') view.confirm = CacheAction::Kind::remove_all;
    else view.action = {CacheAction::Kind::preview, view.cached};
  }
  else if (c == 'h') slide(view, -1, now);
  else if (c == 'l') slide(view, 1, now);
  else if (c == 'm') view.mouse = !view.mouse;
  else if (view.tab == Tab::requests && (c == '\r' || c == '\n')) view.inspecting = !view.inspecting;
  else if (view.tab == Tab::requests && c == '/') view.typing = true, view.inspecting = false;
  else if (view.tab == Tab::requests && c == 'f') {
    const std::array<std::string, 11> outcomes{"", "live", "queued", "loading", "prompt", "thinking", "answering",
                                               "stop", "length", "abort", "error"};
    view.outcome = next(outcomes, view.outcome);
  } else if (c == 't') view.stall_ms = next(std::array<size_t, 4>{80, 160, 320, 1000}, view.stall_ms);
  else if (c == 'n') view.range = next(std::array<size_t, 3>{20, 50, 100}, view.range), view.point = 0;
  else if (c == 'r') view.minutes = next(std::array<size_t, 3>{1, 5, 15}, view.minutes);
  else if (c == 'p') view.decode_phase = !view.decode_phase;
  else if (c == 'w') view.latest_pass = !view.latest_pass;
}
}

bool apply_keys(View& view, std::string& input, const Overview& now, const History& history, std::span<const Spot> spots) {
  const auto before = [&] {
    return std::tuple(view.tab, view.scroll, view.selected, view.inspecting, view.outcome, view.search, view.typing,
                      view.point, view.range, view.stall_ms, view.minutes, view.layer, view.decode_phase, view.latest_pass,
                      view.moment, view.cell, view.mouse, view.cached, view.confirm, view.action.kind, view.preview);
  };
  const auto old = before();
  std::string_view bytes = input;
  // A control sequence ends in a byte from @ to ~; without it the rest is still on its way.
  const auto unfinished = [](std::string_view rest) {
    return rest.starts_with("\x1b[") &&
           std::ranges::none_of(rest.substr(2), [](char c) { return c >= '@' && c <= '~'; });
  };
  while (!bytes.empty() && !unfinished(bytes)) key(view, bytes, now, history, spots);
  input.erase(0, input.size() - bytes.size());
  // The cursor names a request, so that new ones arriving do not move it.
  if (view.inspecting && view.selected.empty())
    if (const auto rows = request_list(now, view.outcome, view.search); !rows.empty()) view.selected = rows.front().id;
  return before() != old;
}
}
