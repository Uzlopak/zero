// The request list: live, queued and finished, filtered and searched, with a cursor.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
namespace {
Section counters(const Canvas& canvas) {
  const auto& now = canvas.now;
  Section section{"since start", {}};
  section.rows.push_back(canvas.line(std::format(
      "cache starts: {} fresh, {} extended, {} snapshot, {} file, {} reset   checkpoints {} ({:.2f} GiB), {} taken",
      now.starts[0], now.starts[1], now.starts[2], now.starts[3], now.starts[4], now.checkpoints,
      double(now.checkpoint_bytes) / double(1ULL << 30), now.snapshots)));
  section.rows.push_back(canvas.line(std::format(
      "tool calls {}   reasoning tokens {}   shared passes {} ({} sequences)   paired prefill {} ({} rows)", now.tool_calls,
      count(now.reasoning_tokens), now.joint_batches, now.joint_sequences, now.paired_batches, count(now.paired_rows))));
  return section;
}
Row entry(const Canvas& canvas, const ListRow& request, bool selected) {
  // Where the columns of a finished row end; the others leave blank what they do not know yet.
  constexpr size_t output = 33, decode = 49, queue = 56, total = 70;
  auto out = canvas.row();
  out.add(selected ? "▶ " : "  ", Ink::cyan).add(std::format("{:<10}", request.state), state_ink(request.state));
  if (const auto* row = request.done)
    out.add(std::format("{:>7}{:>7}{:>7} {:>7.0f} {:>7.1f}{:>7.0f}{:>7}{:>6.1f}s", count(row->prompt), count(row->cached),
        count(row->generated), row->prefill, row->decode, row->queue_ms,
        row->timing.first_ms ? std::format("{:.0f}", *row->timing.first_ms) : "-", row->duration_ms / 1000));
  else if (const auto* slot = request.slot) {
    out.add(std::format("{:>7}{:>7}{:>7}", count(slot->total), count(slot->cached), count(slot->decoded)));
    // The rate in progress goes under prefill while the prompt is read, under decode after.
    if (!canvas.history.samples.empty()) {
      const auto& rates = canvas.history.samples.back().slot_rates;
      if (const auto rate = rates.find(slot->id); rate != rates.end()) {
        const bool reading = request.state == "prompt";
        out.to(reading ? output : decode - 8).add(reading ? std::format("{:>8.0f}", rate->second)
                                                        : std::format("{:>8.1f}", rate->second), state_ink(request.state));
      }
    }
  } else out.to(decode).add(std::format("{:>{}.0f}", request.queued->queue_ms, queue - decode));
  out.to(total).add("  ").add(request.id, selected ? Ink::bold : Ink::dim);
  return out;
}
}

std::vector<Section> requests_tab(const Canvas& canvas, size_t room) {
  const auto& view = canvas.view;
  const auto rows = request_list(canvas.now, view.outcome, view.search);
  const auto at = std::ranges::find(rows, view.selected, &ListRow::id);
  const size_t cursor = at == rows.end() ? 0 : size_t(at - rows.begin());
  if (view.inspecting && cursor < rows.size()) return inspector_tab(canvas, rows[cursor]);
  std::vector<Section> result;
  if (const auto totals = counters(canvas); room > totals.size() + 6) {
    room -= totals.size();
    result.push_back(totals);
  }
  Section list{std::format("requests · {} shown", rows.size()), {}};
  auto filter = canvas.row();
  filter.add("f", Ink::cyan).add(" outcome: ", Ink::dim).add(view.outcome.empty() ? "all" : view.outcome)
      .add("   /", Ink::cyan).add(" search: ", Ink::dim).add(view.search).add(view.typing ? "_" : "")
      .add("   Enter", Ink::cyan).add(" inspect", Ink::dim);
  list.rows.push_back(filter);
  list.rows.push_back(canvas.line("  state      prompt cached    out prefill  decode  queue 1st ms  total", Ink::dim));
  if (rows.empty()) list.rows.push_back(canvas.line("no matching requests", Ink::dim));
  const size_t visible = room > 3 ? room - 3 : 0;
  const size_t first = cursor >= visible && visible ? cursor - visible + 1 : 0;
  for (size_t i = first; i < rows.size() && i < first + visible; ++i) list.rows.push_back(entry(canvas, rows[i], i == cursor));
  result.push_back(std::move(list));
  return result;
}
}
