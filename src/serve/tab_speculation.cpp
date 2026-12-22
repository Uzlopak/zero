// How the drafts fare: per verification pass, by position and by request.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
namespace {
std::string drafter(const Overview& now) {
  const auto label = [&](const char* key) {
    const auto found = now.info.find(key);
    return found == now.info.end() ? std::string{} : found->second;
  };
  std::string out = label("draft") == "none" ? std::string{} : label("draft");
  if (const auto ngram = label("ngram"); !ngram.empty() && ngram != "0") out += out.empty() ? "n-gram" : " + n-gram";
  return !out.empty() ? out : now.drafted ? "active" : "off";
}
}

std::vector<Section> speculation_tab(const Canvas& canvas, size_t) {
  const auto& now = canvas.now;
  Section summary{"speculation · " + drafter(now), {}};
  const auto passes = verification(now.offered_at, now.accepted_at);
  if (!passes) {
    summary.rows.push_back(canvas.line("no verified drafts yet", Ink::dim));
    return {summary};
  }
  auto tokens = canvas.row();
  tokens.add(std::format("{:.2f}", passes->tokens), Ink::bold).add(" tokens per verification pass", Ink::dim)
      .add(std::format("   {} passes", passes->rounds));
  if (now.mtp_threshold) tokens.add(std::format("   last MTP threshold {:.0f}%", *now.mtp_threshold * 100), Ink::dim);
  auto accepted = canvas.row();
  accepted.add("accepted", Ink::dim).to(14).bar(share(now.accepted, now.drafted), canvas.meter(), Ink::magenta)
      .add(std::format(" {:.0f}%  {} of {} draft tokens", share(now.accepted, now.drafted) * 100, count(now.accepted), count(now.drafted)));
  summary.rows = {tokens, accepted};

  Section lengths{"accepted drafts per pass", {}};
  const auto fullest = std::ranges::max(passes->lengths);
  for (size_t i = 0; i < passes->lengths.size(); ++i)
    lengths.rows.push_back(histogram_row(canvas, std::format("{} accepted", i), passes->lengths[i], fullest, passes->rounds, Ink::cyan));
  Section positions{"acceptance by position", {}};
  for (size_t i = 0; i < now.offered_at.size() && now.offered_at[i]; ++i) {
    auto out = canvas.row();
    const double rate = share(now.accepted_at[i], now.offered_at[i]);
    out.add(std::format("position {}", i + 1), Ink::dim).to(14).bar(rate, canvas.meter(), Ink::magenta)
        .add(std::format(" {:.0f}%", rate * 100));
    positions.rows.push_back(out);
  }

  const size_t shown = std::min(now.recent.size(), canvas.view.range);
  Section trend{std::format("acceptance of the last {} requests (%, ↑↓ picks one)", canvas.view.range), {}};
  std::deque<double> rates;
  for (size_t i = shown; i-- > 0;)
    rates.push_back(now.recent[i].rounds ? share(now.recent[i].accepted, now.recent[i].drafts) * 100 : double(NAN));
  trend.rows = graph_rows(canvas, rates, 100, "%", Ink::magenta, 4);
  if (shown) {
    const auto& row = now.recent[std::min(canvas.view.point, shown - 1)];
    trend.rows.push_back(canvas.line(row.rounds
        ? std::format("{} back: {:.0f}% accepted, {} of {}, {:.2f} tokens/pass, MTP threshold {}  {}",
              std::min(canvas.view.point, shown - 1), share(row.accepted, row.drafts) * 100, row.accepted, row.drafts,
              1 + share(row.accepted, row.rounds), row.mtp_threshold ? std::format("{:.0f}%", *row.mtp_threshold * 100) : "-", row.id)
        : std::format("{} back: no verified drafts  {}", std::min(canvas.view.point, shown - 1), row.id), Ink::dim));
  }
  return {summary, lengths, positions, trend};
}
}
