// One request: its timeline, cache use, token gaps, speculation and the hardware seen while it ran.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
namespace {
// wait_ms ends at slot acquisition. The first token stamp includes admission and prompt
// evaluation, and can be absent on errors and aborts.
Section timeline(const Canvas& canvas, const RequestRow& row) {
  Section section{"execution timeline", {}};
  std::vector<std::pair<std::string_view, double>> stages{{"preparation", row.wait_ms - row.queue_ms}, {"queue", row.queue_ms}};
  if (const auto first = row.timing.first_ms) {
    stages.push_back({"to first token", *first - row.wait_ms});
    stages.push_back({"after first", row.duration_ms - *first});
  } else stages.push_back({"after admission", row.duration_ms - row.wait_ms});
  constexpr std::array inks{Ink::dim, Ink::yellow, Ink::blue, Ink::green};
  auto bar = canvas.row();
  const size_t cells = canvas.inner > 2 ? canvas.inner - 2 : 0;
  for (size_t i = 0; i < stages.size() && row.duration_ms > 0; ++i)
    bar.repeat("█", size_t(std::max(0.0, stages[i].second) / row.duration_ms * double(cells)), inks[i]);
  section.rows.push_back(bar);
  for (size_t i = 0; i < stages.size(); ++i) {
    auto out = canvas.row();
    out.add("■ ", inks[i]).add(stages[i].first, Ink::dim).to(20).add(milliseconds(std::max(0.0, stages[i].second)));
    section.rows.push_back(out);
  }
  section.rows.push_back(canvas.line(std::format("first token {}   total {}", milliseconds(row.timing.first_ms),
                                                 milliseconds(row.duration_ms)), Ink::bold));
  return section;
}
Section observations(const Canvas& canvas, const std::string& id) {
  Section section{"hardware and expert cache (server-wide, while active)", {}};
  struct Range { double low = INFINITY, high = -INFINITY; };
  Range clock, load, temperature, power, experts;
  size_t samples = 0;
  double loads = 0, previous = NAN;
  const auto add = [](Range& range, double value) {
    if (std::isfinite(value)) range = {std::min(range.low, value), std::max(range.high, value)};
  };
  for (const auto& sample : canvas.history.samples) {
    if (std::ranges::find(sample.active, id) == sample.active.end()) {
      previous = NAN;
      continue;
    }
    ++samples;
    add(clock, sample.clock), add(load, sample.load), add(temperature, sample.gpu_temperature);
    add(power, sample.gpu_power), add(experts, sample.experts);
    if (std::isfinite(sample.expert_loads - previous) && sample.expert_loads >= previous) loads += sample.expert_loads - previous;
    previous = sample.expert_loads;
  }
  if (!samples) {
    section.rows.push_back(canvas.line("no samples of this request in this view", Ink::dim));
    return section;
  }
  const auto range = [](const Range& r, std::string_view unit) {
    if (r.low > r.high) return std::string("-");
    return r.low == r.high ? std::format("{:.0f} {}", r.low, unit) : std::format("{:.0f}-{:.0f} {}", r.low, r.high, unit);
  };
  section.rows.push_back(canvas.line(std::format("{} samples   clock {}   load {}   temperature {}   power {}", samples,
      range(clock, "MHz"), range(load, "%"), range(temperature, "°C"), range(power, "W"))));
  if (experts.low <= experts.high)
    section.rows.push_back(canvas.line(std::format("loaded experts {}   cache loads seen {:.0f}", range(experts, ""), loads)));
  return section;
}
}

std::vector<Section> inspector_tab(const Canvas& canvas, const ListRow& request) {
  Section head{"request · Esc closes", {}};
  auto id = canvas.row();
  id.add(request.id, Ink::bold).add("   ").add(request.state, state_ink(request.state));
  head.rows.push_back(id);
  std::vector<Section> all{head};
  if (const auto* entry = request.queued)
    all[0].rows.push_back(canvas.line(std::format("queue position {}, waiting {}", entry->position, milliseconds(entry->queue_ms))));
  else if (const auto* slot = request.slot) {
    auto progress = canvas.row();
    progress.add(std::format("slot {}  prompt ", slot->id), Ink::dim).bar(share(slot->processed, slot->total), canvas.meter(), Ink::yellow)
        .add(std::format(" {}/{}", count(slot->processed), count(slot->total)));
    all[0].rows.push_back(progress);
    all[0].rows.push_back(canvas.line(std::format("context {}/{}   cached {}   generated {}",
        count(uint64_t(slot->processed) + slot->decoded), count(slot->context), count(slot->cached), slot->decoded)));
  } else {
    const auto& row = *request.done;
    all.push_back(timeline(canvas, row));
    all.push_back({"prompt and generation", {
        canvas.line(std::format("prompt {}   reused {} ({:.0f}%)   evaluated {}", row.prompt, row.cached,
                                share(row.cached, row.prompt) * 100, row.prompt - std::min(row.cached, row.prompt))),
        canvas.line(std::format("output {}   prefill {:.1f} tok/s   decode {:.1f} tok/s", row.generated, row.prefill, row.decode))}});
    all.push_back({"speculation", {canvas.line(row.rounds
        ? std::format("accepted {} of {} ({:.0f}%)   {:.2f} tokens/pass   {} passes   MTP threshold {}", row.accepted, row.drafts,
              share(row.accepted, row.drafts) * 100, 1 + share(row.accepted, row.rounds), row.rounds,
              row.mtp_threshold ? std::format("{:.0f}%", *row.mtp_threshold * 100) : "-")
        : "no verified drafts")}});
    auto gaps = interval_section(canvas, latency_stats(std::span(&row, 1), 1).bins);
    const auto stalls = stall_stats(std::span(&row, 1), canvas.view.stall_ms, 1, false);
    gaps.rows.push_back(canvas.line(std::format("stalls over {} ms: {}   latest gap {}   longest {}   (t changes the limit)",
        canvas.view.stall_ms, stalls.count, milliseconds(stalls.last), milliseconds(stalls.longest))));
    all.push_back(observations(canvas, request.id));
    all.push_back(std::move(gaps));
    return all;
  }
  all.push_back(observations(canvas, request.id));
  return all;
}
}
