// What the machine says about the GPU: the summary rows and the graphs over time.
#include "serve/overview_draw.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
namespace {
double gib(uint64_t bytes) { return double(bytes) / double(1ULL << 30); }
Ink level(double value, double warm, double hot) { return value >= hot ? Ink::red : value >= warm ? Ink::yellow : Ink::green; }
std::string throttle(const DeviceStats& device) {
  if (!device.throttled) return "-";
  if (!*device.throttled) return "no";
  std::string reasons;
  for (const auto& [reason, held] : device.throttle_reasons)
    if (held) reasons += (reasons.empty() ? "" : " ") + reason;
  return reasons.empty() ? "yes" : reasons;
}
}

// Power and load come from the newest sample: both can be worked out only between two.
Section gpu_section(const Canvas& canvas) {
  const auto& device = canvas.now.device;
  const Sample latest = canvas.history.samples.empty() ? Sample{} : canvas.history.samples.back();
  Section section{"gpu", {}, 3};
  auto first = canvas.row();
  if (std::isfinite(latest.load)) first.add("busy", Ink::dim).to(9).bar(latest.load / 100, canvas.meter(), level(latest.load, 50, 95))
      .add(std::format(" {:>3.0f}%  ", latest.load));
  if (device.clock_mhz) first.add(std::format("{:.0f}", *device.clock_mhz)).add(
      device.max_clock_mhz ? std::format("/{:.0f} MHz  ", *device.max_clock_mhz) : " MHz  ", Ink::dim);
  if (device.temperature_celsius)
    first.add(std::format("{:.0f}°C  ", *device.temperature_celsius), level(*device.temperature_celsius, 75, 90));
  if (device.cpu_package_celsius)
    first.add("package ", Ink::dim).add(std::format("{:.0f}°C  ", *device.cpu_package_celsius), level(*device.cpu_package_celsius, 75, 90));
  if (std::isfinite(latest.gpu_power)) first.add(std::format("{:.1f} W  ", latest.gpu_power));
  if (device.throttled.value_or(false)) first.add("THROTTLED " + throttle(device), Ink::red);
  if (first.width()) section.rows.push_back(first);
  if (device.memory_available && device.memory_total) {
    auto memory = canvas.row();
    const uint64_t used = *device.memory_total - std::min(*device.memory_available, *device.memory_total);
    const double part = share(used, *device.memory_total);
    memory.add("memory", Ink::dim).to(9).bar(part, canvas.meter(), level(part, 0.8, 0.92))
        .add(std::format(" {:.1f}/{:.1f} GiB", gib(used), gib(*device.memory_total)));
    if (device.own_memory) memory.add(std::format("  server {:.1f}", gib(*device.own_memory)), Ink::dim);
    if (canvas.now.experts_loaded) memory.add(std::format("  {} experts", *canvas.now.experts_loaded), Ink::dim);
    section.rows.push_back(memory);
  }
  return section;
}

std::vector<Section> hardware_tab(const Canvas& canvas, size_t room) {
  const auto& device = canvas.now.device;
  Section summary{"hardware", {}};
  const auto pair = [&](std::string_view name, const std::string& value) {
    auto out = canvas.row();
    out.add(name, Ink::dim).to(18).add(value);
    summary.rows.push_back(out);
  };
  const auto number = [](auto value, std::string_view unit) {
    return value ? std::format("{:.0f} {}", *value, unit) : std::string("-");
  };
  pair("GPU clock", number(device.clock_mhz, "MHz") + " of " + number(device.max_clock_mhz, "MHz"));
  pair("throttling", throttle(device));
  pair("power limit", number(device.power_limit_watts, "W"));
  pair("memory", std::format("resident {}   available {}   system {}",
      device.own_memory ? std::format("{:.1f} GiB", gib(*device.own_memory)) : "-",
      device.memory_available ? std::format("{:.1f} GiB", gib(*device.memory_available)) : "-",
      device.memory_total ? std::format("{:.1f} GiB", gib(*device.memory_total)) : "-"));
  std::string engines;
  if (!canvas.history.samples.empty())
    for (const auto& [name, load] : canvas.history.samples.back().engines) engines += std::format("{} {:.0f}%   ", name, load);
  pair("engine load", engines.empty() ? "-" : engines);
  room -= std::min(room, summary.size());

  struct Graph { std::string_view title; double Sample::* value; double scale; std::string_view unit; Ink ink; };
  const std::array<Graph, 8> graphs{{
      {"GPU clock", &Sample::clock, device.max_clock_mhz.value_or(0), "MHz", Ink::cyan},
      {"compute load", &Sample::load, 100, "%", Ink::green},
      {"GPU resident", &Sample::resident, 0, "GiB", Ink::blue},
      {"available memory", &Sample::available, device.memory_total ? gib(*device.memory_total) : 0, "GiB", Ink::blue},
      {"GPU power", &Sample::gpu_power, device.power_limit_watts.value_or(0), "W", Ink::magenta},
      {"GPU temperature", &Sample::gpu_temperature, 100, "°C", Ink::yellow},
      {"CPU package power", &Sample::package_power, 0, "W", Ink::magenta},
      {"CPU package temperature", &Sample::package_temperature, 100, "°C", Ink::yellow}}};
  const double end = canvas.history.samples.empty() ? 0 : canvas.history.samples.back().time;
  const double begin = end - double(canvas.view.minutes) * 60;
  std::vector<std::pair<const Graph*, std::deque<double>>> readable;
  std::deque<double> throttled;
  std::string unavailable;
  for (const auto& graph : graphs) {
    std::deque<double> values;
    bool any = false;
    for (const auto& sample : canvas.history.samples)
      if (sample.time >= begin) values.push_back(sample.*graph.value), any |= std::isfinite(values.back());
    if (any) readable.emplace_back(&graph, std::move(values));
    else unavailable += std::string(unavailable.empty() ? "" : ", ") + std::string(graph.title);
  }
  for (const auto& sample : canvas.history.samples)
    if (sample.time >= begin) throttled.push_back(sample.throttled ? 1 : double(NAN));
  if (!unavailable.empty()) summary.rows.push_back(canvas.line("unavailable: " + unavailable, Ink::dim)), room -= std::min<size_t>(room, 1);
  // The pointer picks one column; every graph reads the same moment.
  const size_t cells = canvas.inner > graph_margin ? canvas.inner - graph_margin : 0;
  std::deque<double> times;
  for (const auto& sample : canvas.history.samples)
    if (sample.time >= begin) times.push_back(sample.time);
  const size_t drawn = std::min(times.size(), cells), blank = cells - drawn;
  std::optional<size_t> at;  // the pointed column among the drawn ones
  if (canvas.view.moment && drawn)
    at = std::min(*canvas.view.moment < blank ? 0 : *canvas.view.moment - blank, drawn - 1);
  const std::optional<size_t> mark = at ? std::optional(blank + *at) : std::nullopt;
  std::string when;
  // The line is always there, so that pointing does not move the graphs.
  if (!at) summary.rows.push_back(canvas.line("point at a graph, or press h l, to read a moment", Ink::dim));
  else {
    const size_t last = times.size() <= cells ? *at : (*at + 1) * times.size() / cells - 1;
    when = std::format("{:.0f} s ago", end - times[last]);
    summary.rows.push_back(canvas.line("pointing at " + when + "   (h l move, Esc lets go)", Ink::bold));
  }
  room -= std::min<size_t>(room, 1);
  std::vector<Section> result{summary};
  if (readable.empty()) return result;
  const size_t skip = std::min(canvas.view.scroll, readable.size() - 1);
  const size_t fit = readable.size() - skip;
  const size_t height = std::clamp<size_t>(room / fit > 1 ? room / fit - 1 : 1, 2, 8);
  for (size_t i = skip; i < readable.size(); ++i) {
    const auto& [graph, values] = readable[i];
    Section section{std::format("{} · last {} min (r changes)", graph->title, canvas.view.minutes),
                    graph_rows(canvas, values, graph->scale, graph->unit, graph->ink, height, mark)};
    for (auto& row : section.rows) row.spot(Spot::Kind::moment, graph_margin, cells);
    if (at) {
      const double value = resample(values, cells)[*at];
      section.title = std::isfinite(value) ? std::format("{} · {:.0f} {} {}", graph->title, value, graph->unit, when)
                                           : std::format("{} · no reading {}", graph->title, when);
    }
    if (graph->value == &Sample::clock && std::ranges::any_of(throttled, [](double v) { return std::isfinite(v); })) {
      auto marks = graph_rows(canvas, throttled, 1, "", Ink::yellow, 1, mark);
      section.rows.push_back(marks.front());
      section.title += " · marks: throttled";
    }
    if (section.size() > room) break;
    room -= section.size();
    result.push_back(std::move(section));
  }
  return result;
}
}
