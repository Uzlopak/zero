// The pieces several tabs share: numbers, graphs and histograms.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
Row Canvas::line(std::string_view text, Ink ink) const {
  auto out = row();
  out.add(text, ink);
  return out;
}
size_t Canvas::meter() const { return std::clamp<size_t>(inner / 3, 10, 50); }
std::string count(uint64_t value) {
  if (value < 1000) return std::to_string(value);
  if (value < 1'000'000) return std::format("{:.1f}k", double(value) / 1e3);
  return std::format("{:.1f}M", double(value) / 1e6);
}
std::string milliseconds(std::optional<double> value) {
  if (!value) return "-";
  return *value < 1000 ? std::format("{:.0f} ms", *value) : std::format("{:.2f} s", *value / 1000);
}
double share(uint64_t part, uint64_t whole) { return whole ? double(part) / double(whole) : 0; }
Ink state_ink(std::string_view state) {
  if (state == "stop" || state == "length" || state == "answering") return Ink::green;
  if (state == "error") return Ink::red;
  if (state == "thinking") return Ink::magenta;
  if (state == "idle") return Ink::dim;
  return Ink::yellow;  // abort, queued, loading, prompt
}

std::deque<double> resample(const std::deque<double>& values, size_t cells) {
  std::deque<double> columns;
  if (values.size() <= cells) columns = values;
  else
    for (size_t i = 0; i < cells; ++i) {
      double sum = 0;
      size_t n = 0;
      for (size_t at = i * values.size() / cells; at < (i + 1) * values.size() / cells; ++at)
        if (std::isfinite(values[at])) sum += values[at], ++n;
      columns.push_back(n ? sum / double(n) : double(NAN));
    }
  return columns;
}

std::vector<Row> graph_rows(const Canvas& canvas, const std::deque<double>& values, double scale, std::string_view unit,
                            Ink ink, size_t height, std::optional<size_t> mark) {
  const size_t cells = canvas.inner > graph_margin ? canvas.inner - graph_margin : 0;
  const auto columns = resample(values, cells);
  double top = scale;
  for (const double value : columns)
    if (std::isfinite(value)) top = std::max(top, value);
  std::vector<Row> rows;
  for (size_t line = 0; line < height; ++line) {
    auto out = canvas.row();
    const double latest = values.empty() ? double(NAN) : values.back();
    const auto value = std::isfinite(latest) ? std::format("{:.0f} {}", latest, unit) : std::string("-");
    if (height == 1) out.add(value, ink);
    else if (!line) out.add(std::format("{:.0f} {}", top, unit), Ink::dim);
    else if (line + 1 == height) out.add(value, ink);
    out.to(graph_margin).spark(columns, cells, ink, line, height, top, mark.value_or(SIZE_MAX));
    rows.push_back(std::move(out));
  }
  return rows;
}

Row histogram_row(const Canvas& canvas, std::string_view label, uint64_t value, uint64_t fullest, uint64_t total, Ink ink) {
  auto out = canvas.row();
  out.add(label, Ink::dim).to(14).bar(share(value, fullest), canvas.meter(), ink)
      .add(std::format(" {:>7} {:>4.0f}%", count(value), share(value, total) * 100));
  return out;
}

Section interval_section(const Canvas& canvas, const std::array<uint64_t, TokenTiming::bounds_ms.size() + 1>& bins) {
  Section section{"inter-token latency (ms, upper bound)", {}};
  uint64_t total = 0, fullest = 0;
  for (const auto value : bins) total += value, fullest = std::max(fullest, value);
  if (!total) {
    section.rows.push_back(canvas.line("no token intervals yet", Ink::dim));
    return section;
  }
  for (size_t i = 0; i < bins.size(); ++i)
    section.rows.push_back(histogram_row(canvas,
        i < TokenTiming::bounds_ms.size() ? std::format("<= {}", TokenTiming::bounds_ms[i])
                                          : std::format("> {}", TokenTiming::bounds_ms.back()),
        bins[i], fullest, total, Ink::cyan));
  return section;
}
}
