// Throughput by request, latency percentiles, token gaps and stalls.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
std::vector<Section> timing_tab(const Canvas& canvas, size_t room) {
  const auto& recent = canvas.now.recent;
  const size_t shown = std::min(recent.size(), canvas.view.range);
  auto latency = latency_section(canvas);
  if (canvas.now.first_token_ms)
    latency.rows.push_back(canvas.line(std::format("average first token since start {}, queue included",
                                                   milliseconds(canvas.now.first_token_ms)), Ink::dim));
  const auto stats = latency_stats(recent, canvas.view.range);
  const auto stalls = stall_stats(recent, canvas.view.stall_ms, canvas.view.range);
  Section stall{std::format("decode stalls over {} ms (t changes)", canvas.view.stall_ms), {}};
  stall.rows.push_back(canvas.line(stalls.intervals
      ? std::format("{} of {} gaps, {} replies affected   latest gap {}   longest {}", stalls.count, stalls.intervals,
                    stalls.affected, milliseconds(stalls.last), milliseconds(stalls.longest))
      : "waiting for token intervals"));
  auto intervals = interval_section(canvas, stats.bins);
  // The graphs take the rows the figures leave.
  const size_t figures = latency.size() + stall.size() + intervals.size();
  const size_t height = std::clamp<size_t>(room > figures + 5 ? (room - figures - 3) / 2 : 1, 1, 6);
  Section rates{std::format("throughput of the last {} requests (n changes, ↑↓ picks one)", canvas.view.range), {}};
  std::deque<double> prefill, decode;
  for (size_t i = shown; i-- > 0;) {
    prefill.push_back(recent[i].prefill);
    decode.push_back(recent[i].decode);
  }
  for (const auto& [name, values, ink] : {std::tuple{"prefill", &prefill, Ink::yellow}, {"decode", &decode, Ink::green}}) {
    auto rows = graph_rows(canvas, *values, 0, "t/s", ink, height);
    if (height > 1) rates.rows.push_back(canvas.line(name, ink));
    rates.rows.insert(rates.rows.end(), rows.begin(), rows.end());
  }
  if (shown) {
    const auto& row = recent[std::min(canvas.view.point, shown - 1)];
    rates.rows.push_back(canvas.line(std::format("{} back: prefill {:.1f}, decode {:.1f} tok/s, {}  {}",
        std::min(canvas.view.point, shown - 1), row.prefill, row.decode, milliseconds(row.duration_ms), row.id), Ink::dim));
  }
  return {rates, latency, stall, intervals};
}
}
