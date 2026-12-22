#pragma once
// What the tabs are drawn with, and the tabs.
#include "serve/overview.hpp"
#include "serve/panel_text.hpp"
#include "serve/overview_stats.hpp"

namespace zero::serve {
struct Section {
  std::string title;
  std::vector<Row> rows;
  int rank = 0;  // on the overview, 0 is kept longest
  size_t size() const { return rows.size() + (title.empty() ? 0 : 1); }
};
struct Canvas {
  const Overview& now;
  const History& history;
  const View& view;
  size_t inner;
  Row row() const { return Row(inner, view.color); }
  Row line(std::string_view text, Ink ink = Ink::plain) const;
  size_t meter() const;  // cells of a meter
};
[[nodiscard]] std::string count(uint64_t value);
[[nodiscard]] std::string milliseconds(std::optional<double> value);
[[nodiscard]] double share(uint64_t part, uint64_t whole);
[[nodiscard]] Ink state_ink(std::string_view state);
// `height` rows of one value over time, newest at the right, under a label of its largest and latest value.
// Where there are more values than columns, each column is the mean of its share; NaN leaves a gap.
[[nodiscard]] std::vector<Row> graph_rows(const Canvas&, const std::deque<double>& values, double scale,
                                          std::string_view unit, Ink ink, size_t height,
                                          std::optional<size_t> mark = {});
constexpr size_t graph_margin = 14;  // columns of the labels left of a graph
// The values averaged into at most `cells` columns; column i ends before value (i + 1) * size / cells.
[[nodiscard]] std::deque<double> resample(const std::deque<double>& values, size_t cells);
// One bar per histogram bin, scaled to the fullest.
[[nodiscard]] Row histogram_row(const Canvas&, std::string_view label, uint64_t value, uint64_t fullest, uint64_t total, Ink ink);
[[nodiscard]] Section interval_section(const Canvas&, const std::array<uint64_t, TokenTiming::bounds_ms.size() + 1>& bins);

[[nodiscard]] Section speed_section(const Canvas&, size_t height);
[[nodiscard]] Section totals_section(const Canvas&);
[[nodiscard]] Section slot_section(const Canvas&);
[[nodiscard]] Section latency_section(const Canvas&);
[[nodiscard]] Section recent_section(const Canvas&, size_t limit);
[[nodiscard]] Section gpu_section(const Canvas&);

// Each fills at most `room` rows.
[[nodiscard]] std::vector<Section> overview_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> requests_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> inspector_tab(const Canvas&, const ListRow&);
[[nodiscard]] std::vector<Section> timing_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> speculation_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> hardware_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> experts_tab(const Canvas&, size_t room);
[[nodiscard]] std::vector<Section> log_tab(const Canvas&, size_t room);
// The row of the listing named `selected`, the first when it is gone.
[[nodiscard]] size_t cached_cursor(const Overview&, uint64_t selected);
[[nodiscard]] std::vector<Section> cache_tab(const Canvas&, size_t room);
[[nodiscard]] Section log_section(const Canvas&, size_t limit, size_t skip);
}
