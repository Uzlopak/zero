// Which experts the router picked: a layer by expert map and one layer in detail.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>
#include <numeric>

namespace zero::serve {
std::vector<Section> experts_tab(const Canvas& canvas, size_t room) {
  const auto& view = canvas.view;
  Section cache{"expert cache", {}};
  if (canvas.now.experts_loaded || canvas.now.expert_loads)
    cache.rows.push_back(canvas.line(std::format("loaded experts {}   cache loads since start {}",
        canvas.now.experts_loaded.value_or(0), canvas.now.expert_loads.value_or(0))));
  const auto& data = canvas.now.experts;
  Section map{std::format("expert activity · {} (p) · {} (w) · ↑↓ layer", view.decode_phase ? "decode" : "prefill",
                          view.latest_pass ? "last pass" : "since start"), {}};
  if (!data || !data->layers || !data->experts) {
    map.rows.push_back(canvas.line("this server does not report expert activity", Ink::dim));
    return {cache, map};
  }
  const auto& phase = view.decode_phase ? data->decode : data->prefill;
  const uint64_t rows = view.latest_pass ? phase.latest_rows : phase.rows;
  const size_t layers = data->layers, experts = data->experts;
  std::vector<uint64_t> counts(phase.counts.begin(), phase.counts.end());
  if (view.latest_pass) counts.assign(phase.latest.begin(), phase.latest.end());
  // Before anything is routed the map is drawn empty: its shape is known from the start.
  if (counts.size() != layers * experts) {
    map.rows.push_back(canvas.line("expert counters unavailable", Ink::dim));
    return {cache, map};
  }
  const size_t layer = std::min(view.layer, layers - 1);
  const auto row_of = [&](size_t at) { return std::span(counts).subspan(at * experts, experts); };
  const uint64_t peak = std::ranges::max(counts);

  std::vector<std::pair<uint64_t, size_t>> active;
  for (size_t i = 0; i < experts; ++i)
    if (row_of(layer)[i]) active.push_back({row_of(layer)[i], i});
  std::ranges::sort(active, [](const auto& a, const auto& b) { return a.first != b.first ? a.first > b.first : a.second < b.second; });
  Section detail{std::format("layer {}", layer), {}};
  const auto [group, columns] = expert_columns(experts, canvas.inner);
  const std::optional<size_t> cell = view.cell ? std::optional(std::min(*view.cell, columns - 1)) : std::nullopt;
  if (!cell) detail.rows.push_back(canvas.line("point at a cell, or press h l, to read it", Ink::dim));
  else {
    // The cell stands for its hottest expert.
    const size_t begin = *cell * group, size = std::min(group, experts - begin);
    const auto values = row_of(layer).subspan(begin, size);
    const size_t hottest = begin + size_t(std::ranges::max_element(values) - values.begin());
    const auto range = size > 1 ? std::format("experts #{}-#{}, hottest ", begin, begin + size - 1) : std::string{};
    detail.rows.push_back(canvas.line(std::format("pointing at {}#{}: {} of {} rows ({:.1f}%)   (h l move, Esc lets go)", range,
        hottest, row_of(layer)[hottest], rows, rows ? double(row_of(layer)[hottest]) / double(rows) * 100 : 0.0), Ink::bold));
  }
  detail.rows.push_back(canvas.line(std::format("{} of {} experts active   peak/mean load {}", active.size(), experts,
      active.empty() || !data->used ? std::string("-")
          : std::format("{:.2f}x", double(active.front().first) * double(experts) / (double(rows) * double(data->used))))));
  for (size_t i = 0; i < std::min<size_t>(8, active.size()); ++i) {
    auto out = canvas.row();
    const double rate = double(active[i].first) / double(rows);
    out.add(std::format("expert #{}", active[i].second), Ink::dim).to(14).bar(rate, canvas.meter(), Ink::blue)
        .add(std::format(" {:.1f}%", rate * 100));
    detail.rows.push_back(out);
  }

  // Columns group neighbouring experts and show the hottest, so a busy one cannot hide.
  const size_t used_rows = cache.size() + detail.size() + 2;
  const size_t visible = std::min(layers, room > used_rows + 4 ? room - used_rows : 4);
  const size_t first = std::min(layer >= visible / 2 ? layer - visible / 2 : 0, layers - visible);
  auto legend = canvas.row();
  legend.add(std::format("{} rows routed, each column {} expert{}   never ", count(rows), group, group > 1 ? "s" : ""), Ink::dim);
  constexpr std::array<std::string_view, 5> shades{"·", "░", "▒", "▓", "█"};
  constexpr std::array inks{Ink::heat0, Ink::heat1, Ink::heat2, Ink::heat3, Ink::heat4};
  for (size_t i = 0; i < shades.size(); ++i) legend.add(view.color ? "⬢" : shades[i], inks[i]);
  legend.add(" most", Ink::dim);
  map.rows.push_back(legend);
  for (size_t at = first; at < first + visible; ++at) {
    const auto values = row_of(at);
    auto out = canvas.row();
    out.add(at == layer ? "▶" : " ", Ink::cyan).add(std::format("L{:<3}", at), at == layer ? Ink::bold : Ink::dim);
    // Half a cell to the right on every other layer makes the rows nest like a honeycomb.
    const size_t left = expert_margin + at % 2;
    out.to(left).spot(Spot::Kind::expert, left, columns * 2, at, 2);
    for (size_t column = 0; column < columns; ++column) {
      const size_t begin = column * group;
      const uint64_t hottest = std::ranges::max(values.subspan(begin, std::min(group, experts - begin)));
      const size_t heat = hottest ? 1 + std::min<size_t>(3, size_t(std::sqrt(double(hottest) / double(peak)) * 4)) : 0;
      const bool pointed = at == layer && cell == column;
      // Without colour the glyph has to carry the count.
      const auto glyph = view.color ? std::string_view("⬢") : pointed ? std::string_view("@") : shades[heat];
      out.add(glyph, pointed ? Ink::cursor : inks[heat]).add(" ");
    }
    map.rows.push_back(out);
  }
  std::vector<Section> result;
  if (!cache.rows.empty()) result.push_back(cache);
  result.push_back(std::move(map));
  result.push_back(std::move(detail));
  return result;
}
}
