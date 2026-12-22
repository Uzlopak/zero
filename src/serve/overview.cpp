// Puts the tab chosen in the view into the frame.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
namespace {
constexpr size_t frame_rows = 3;  // both borders and the tab bar

std::vector<std::string> wrapped(const std::deque<std::string>& log, size_t columns) {
  std::vector<std::string> rows;
  for (auto line : log) {
    std::ranges::replace_if(line, [](unsigned char c) { return c < 0x20; }, ' ');
    size_t begin = 0, used = 0;
    for (size_t i = 0; i < line.size(); ++i) {
      if ((static_cast<unsigned char>(line[i]) & 0xc0) == 0x80) continue;
      if (used++ == columns) {
        rows.push_back(line.substr(begin, i - begin));
        begin = i;
        used = 1;
      }
    }
    rows.push_back(line.substr(begin));
  }
  return rows;
}

Row tab_bar(const Canvas& canvas) {
  auto out = canvas.row();
  constexpr std::array<std::string_view, tab_count> names{"Overview", "Requests", "Timing", "Speculation", "Hardware",
                                                          "Experts", "Log",
                                                          "Cache"};
  for (size_t i = 0; i < names.size(); ++i) {
    const bool here = i == size_t(canvas.view.tab);
    const size_t begin = out.width();
    out.add(here ? "▌" : " ", Ink::cyan).add(std::format("{} {}", i + 1, names[i]), here ? Ink::bold : Ink::dim)
        .add(here ? "▐" : " ", Ink::cyan).add(" ");
    out.spot(Spot::Kind::tab, begin, out.width() - begin, i);
  }
  return out;
}

std::string identity(const Overview& now) {
  auto out = "zero · " + now.model;
  if (const auto kv = now.info.find("kv"); kv != now.info.end()) out += " · " + kv->second + " KV";
  if (const auto commit = now.info.find("commit"); commit != now.info.end()) out += " · build " + commit->second.substr(0, 8);
  return out + (now.sleeping ? " · sleeping" : "");
}
}

// The newest `limit` rows of the log, `skip` rows up.
Section log_section(const Canvas& canvas, size_t limit, size_t skip) {
  Section section{"log", {}, 6};
  const auto rows = wrapped(canvas.history.log, canvas.inner);
  const size_t end = rows.size() - std::min(skip, rows.size() > limit ? rows.size() - limit : 0);
  for (size_t i = end - std::min(limit, end); i < end; ++i) section.rows.push_back(canvas.line(rows[i]));
  return section;
}
std::vector<Section> log_tab(const Canvas& canvas, size_t room) {
  return {log_section(canvas, room ? room - 1 : 0, canvas.view.scroll)};
}

std::vector<std::string> overview_lines(const Overview& now, const History& history, double uptime, const View& view,
                                        std::vector<Spot>* spots) {
  if (spots) spots->clear();
  if (view.width < 20 || view.height < frame_rows + 1) return {};
  const Canvas canvas{now, history, view, view.width - 4};
  const size_t extra = !view.links.empty() && view.height > frame_rows + 1;
  const size_t room = view.height - frame_rows - extra;
  std::vector<Section> sections;
  switch (view.tab) {
    case Tab::overview: sections = overview_tab(canvas, room); break;
    case Tab::requests: sections = requests_tab(canvas, room); break;
    case Tab::timing: sections = timing_tab(canvas, room); break;
    case Tab::speculation: sections = speculation_tab(canvas, room); break;
    case Tab::hardware: sections = hardware_tab(canvas, room); break;
    case Tab::experts: sections = experts_tab(canvas, room); break;
    case Tab::log: sections = log_tab(canvas, room); break;
    case Tab::cache: sections = cache_tab(canvas, room); break;
  }
  const auto up = uint64_t(uptime);
  std::vector<std::string> lines{
      frame_top(identity(now), std::format("context {} · up {}:{:02}:{:02}", count(now.context), up / 3600, up / 60 % 60, up % 60),
                view.width, view.color)};
  const auto add = [&](const Row& row) {
    // Inside the frame a row starts two columns in.
    if (spots)
      for (auto spot : row.spots()) {
        spot.x += 2;
        spot.y = lines.size();
        spots->push_back(spot);
      }
    lines.push_back(frame_row(row, view.width, view.color));
  };
  add(tab_bar(canvas));
  if (extra) add(canvas.line(view.links, Ink::cyan));
  // What does not fit is cut at the bottom; a title is never left without a row under it.
  for (const auto& section : sections) {
    if (section.rows.empty() || lines.size() + (section.title.empty() ? 1 : 2) >= view.height) continue;
    if (!section.title.empty()) lines.push_back(frame_divider(section.title, view.width, view.color));
    for (const auto& row : section.rows) {
      if (lines.size() + 1 >= view.height) break;
      add(row);
    }
  }
  while (lines.size() + 1 < view.height) add(canvas.row());
  lines.push_back(frame_bottom(view.keys ? "1-8 Tab ←→ tabs · ↑↓ move · m mouse · Ctrl+C stop" : "keys unavailable · Ctrl+C stop",
                               view.width, view.color));
  return lines;
}
}
