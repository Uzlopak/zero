// The overview tab: the server at a glance, and the sections it shares.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
Section speed_section(const Canvas& canvas, size_t height) {
  Section section{"", {}};
  const size_t cells = canvas.inner > 40 ? canvas.inner - 40 : 0;
  const auto graph = [&](std::string_view name, double Sample::* rate, double last, Ink ink) {
    std::deque<double> values;
    for (const auto& sample : canvas.history.samples) values.push_back(sample.*rate);
    const double live = values.empty() ? 0 : values.back();
    double peak = 0;
    for (size_t i = values.size() - std::min(cells, values.size()); i < values.size(); ++i) peak = std::max(peak, values[i]);
    for (size_t line = 0; line < height; ++line) {
      auto out = canvas.row();
      if (!line) out.add(name, Ink::dim).to(9).add(std::format("{:>8.1f}", live), live > 0 ? ink : Ink::dim).add(" tok/s", Ink::dim);
      if (line == 1) out.to(3).add(std::format("last {:>9.1f}", last), Ink::dim);
      out.to(24).spark(values, cells, ink, line, height);
      if (!line) out.add(height > 1 ? std::format("  peak {:.0f}", peak) : std::format("  last {:.0f}", last), Ink::dim);
      section.rows.push_back(out);
    }
  };
  graph("prefill", &Sample::prefill, canvas.now.prefill_rate, Ink::yellow);
  graph("decode", &Sample::decode, canvas.now.decode_rate, Ink::green);
  return section;
}

Section totals_section(const Canvas& canvas) {
  const auto& now = canvas.now;
  auto state = canvas.row();
  state.add(std::format("● {} running", now.running), now.running ? Ink::green : Ink::dim).add("   ")
      .add(std::format("● {} queued", now.waiting), now.waiting ? Ink::yellow : Ink::dim).add("   ")
      .add(std::format("✓ {} done", now.stopped + now.length));
  if (now.length) state.add(std::format(" ({} at length)", now.length), Ink::dim);
  if (now.aborted) state.add(std::format("   {} aborted", now.aborted), Ink::yellow);
  if (now.failed) state.add(std::format("   ✗ {} failed", now.failed), Ink::red);
  if (now.first_token_ms) state.add("   average first token ", Ink::dim).add(milliseconds(now.first_token_ms));
  auto tokens = canvas.row();
  tokens.add("tokens", Ink::dim).to(9).add(count(now.prompt_tokens)).add(" read  ", Ink::dim)
      .add(count(now.cached_tokens)).add(" cached  ", Ink::dim).add(count(now.generated)).add(" generated", Ink::dim);
  auto cache = canvas.row();
  const double hit = share(now.cached_tokens, now.query_tokens);
  cache.add("cache", Ink::dim).to(9).bar(hit, canvas.meter(), Ink::blue).add(std::format(" {:.0f}% hit", hit * 100))
      .add(std::format("  {} of {}", count(now.cached_tokens), count(now.query_tokens)), Ink::dim);
  Section section{"requests", {state, tokens, cache}, 1};
  if (now.drafted) {
    auto drafts = canvas.row();
    const double accepted = share(now.accepted, now.drafted);
    drafts.add("drafts", Ink::dim).to(9).bar(accepted, canvas.meter(), Ink::magenta)
        .add(std::format(" {:.0f}% accepted", accepted * 100));
    if (const auto passes = verification(now.offered_at, now.accepted_at))
      drafts.add(std::format("  {:.2f} tokens/pass", passes->tokens), Ink::dim);
    section.rows.push_back(drafts);
  }
  return section;
}

Section slot_section(const Canvas& canvas) {
  Section section{"slots", {}, 2};
  for (const auto& slot : canvas.now.slots) {
    auto out = canvas.row();
    const std::string_view phase = slot.phase;
    out.add(std::format("{} {}", slot.busy ? "●" : "○", slot.id), state_ink(phase)).to(5).add(phase, state_ink(phase)).to(16);
    const uint64_t used = uint64_t(slot.processed) + slot.decoded;
    if (slot.busy || used) {
      const double full = share(used, slot.context);
      out.add("context ", Ink::dim).bar(full, canvas.meter() / 2 + 2, full >= 0.9 ? Ink::red : full >= 0.7 ? Ink::yellow : Ink::green)
          .add(std::format(" {}/{}", count(used), count(slot.context)));
    }
    if (slot.busy) {
      if (phase == "prompt") out.add("  read ", Ink::dim).add(std::format("{}/{}", count(slot.processed), count(slot.total)), Ink::yellow);
      else out.add("  out ", Ink::dim).add(count(slot.decoded));
      if (!canvas.history.samples.empty()) {
        const auto& rates = canvas.history.samples.back().slot_rates;
        if (const auto rate = rates.find(slot.id); rate != rates.end()) out.add(std::format("  {:.0f} tok/s", rate->second));
      }
      out.add(std::format("  cached {}  {}", count(slot.cached), slot.request), Ink::dim);
    }
    section.rows.push_back(out);
  }
  for (const auto& entry : canvas.now.queue)
    section.rows.push_back(canvas.line(std::format("  queue #{}  {}  {}", entry.position, entry.id,
                                                   milliseconds(entry.queue_ms)), Ink::yellow));
  return section;
}

Section latency_section(const Canvas& canvas) {
  const auto stats = latency_stats(canvas.now.recent, canvas.view.range);
  Section section{std::format("latency (ms) · {} replies of the last {}", stats.requests, canvas.view.range), {}, 4};
  auto head = canvas.row();
  head.to(16).add("     p50     p90     p99", Ink::dim);
  section.rows.push_back(head);
  for (const auto& [name, spread] : {std::pair{"queue", &stats.queue}, {"first token", &stats.first}, {"total", &stats.total}}) {
    auto out = canvas.row();
    out.add(name, Ink::dim).to(16);
    for (const double value : spread->values)
      out.add(spread->samples ? std::format("{:>8.0f}", value) : std::format("{:>8}", "-"));
    section.rows.push_back(out);
  }
  return section;
}

Section recent_section(const Canvas& canvas, size_t limit) {
  Section section{"recent", {}, 5};
  const auto& recent = canvas.now.recent;
  if (recent.empty() || !limit) return section;
  section.rows.push_back(canvas.line("   prompt cached    out prefill  decode 1st ms  total", Ink::dim));
  for (size_t i = 0; i < recent.size() && section.rows.size() <= limit; ++i) {
    const auto& request = recent[i];
    auto out = canvas.row();
    const bool good = request.reason == "stop" || request.reason == "length";
    out.add(good ? "✓ " : "✗ ", state_ink(request.reason))
        .add(std::format("{:>7}{:>7}{:>7} {:>7.0f} {:>7.1f}{:>7}{:>6.1f}s", count(request.prompt), count(request.cached),
            count(request.generated), request.prefill, request.decode,
            request.timing.first_ms ? std::format("{:.0f}", *request.timing.first_ms) : "-", request.duration_ms / 1000))
        .add("  ").add(request.id, Ink::dim);
    section.rows.push_back(out);
  }
  return section;
}

std::vector<Section> overview_tab(const Canvas& canvas, size_t room) {
  constexpr size_t first_requests = 5, log_floor = 4, graph_limit = 8;
  std::vector<Section> all{speed_section(canvas, 1), totals_section(canvas), slot_section(canvas), gpu_section(canvas),
                           latency_section(canvas), recent_section(canvas, first_requests)};
  // Take whole sections by rank while they fit.
  std::vector<bool> shown(all.size());
  size_t used = 0;
  for (int rank = 0; rank <= 5; ++rank)
    for (size_t i = 0; i < all.size(); ++i) {
      if (all[i].rank != rank || all[i].rows.empty() || used + all[i].size() > room) continue;
      shown[i] = true;
      used += all[i].size();
    }
  size_t spare = room - used;
  // Taller graphs first, then more requests; the log keeps a few rows and takes what remains.
  const bool log = !canvas.history.log.empty();
  const size_t log_rows = log ? std::min(spare, log_floor) : 0;
  spare -= log_rows;
  if (shown.front()) {
    const size_t height = 1 + std::min(spare / 2, graph_limit - 1);
    all.front() = speed_section(canvas, height);
    spare -= 2 * (height - 1);
  }
  if (shown.back()) {
    const size_t before = all.back().rows.size();
    all.back() = recent_section(canvas, before - 1 + spare);
    spare -= all.back().rows.size() - before;
  }
  spare += log_rows;
  std::vector<Section> result;
  for (size_t i = 0; i < all.size(); ++i)
    if (shown[i]) result.push_back(std::move(all[i]));
  if (log && spare > 1) result.push_back(log_section(canvas, spare - 1, 0));
  return result;
}
}
