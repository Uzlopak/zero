#include "model_hotspots.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"

#include <algorithm>
#include <chrono>
#include <iomanip>
#include <map>
#include <set>
#include <sstream>

namespace zero::hotspots {
namespace {
using Clock = std::chrono::steady_clock;

Traffic model_traffic(const ModelConfig& config, uint32_t batch) {
  Traffic t;
  t.batch = batch;
  t.hidden = config.hidden;
  t.window = config.window;
  t.taps = config.taps;
  t.routes_per_token = config.top;
  for (const auto& a : config.attention) {
    t.sliding.push_back(a.sliding);
    t.kv_values.push_back(a.kv_heads * a.dim);
  }
  return t;
}

Status add_profile(const DispatchGraph& graph, const ModelProfile& profile, const Traffic& traffic,
                   std::map<std::string, Row>& rows, Report& report) {
  std::vector<Interval> spans;
  spans.reserve(profile.entries.size());
  for (const auto& e : profile.entries) spans.push_back({e.start_ms, e.gpu_ms});
  ZERO_ASSIGN(shares, attribute(spans, profile.total_ms));
  // XMX launches size their experts from the row fallback in the same scope.
  std::map<std::pair<uint32_t, std::string>, uint64_t> fallback;
  for (const auto& e : profile.entries) {
    if (e.dispatch >= graph.dispatches.size())
      return failure("profile does not match the recorded graph", ErrorCode::internal);
    if (e.name == "moe_gate_up" || e.name == "moe_down")
      fallback[{graph.dispatches[e.dispatch].scope, e.name}] = e.modeled_bytes;
  }
  for (size_t i = 0; i < profile.entries.size(); ++i) {
    const auto& e = profile.entries[i];
    const auto& d = graph.dispatches[e.dispatch];
    uint64_t recorded = e.modeled_bytes;
    if (e.name == "xmx gate and up") recorded = fallback[{d.scope, "moe_gate_up"}];
    if (e.name == "xmx down") recorded = fallback[{d.scope, "moe_down"}];
    ZERO_ASSIGN(bytes, traffic_bytes(graph, e.dispatch, recorded, traffic));
    const auto label = row_label(d);
    auto& row = rows[label];
    row.name = label;
    row.detail = d.shader;
    row.ms += shares.ms[i];
    row.bytes += bytes;
    row.registers = std::max(row.registers, d.registers);
    row.dispatches += 1;
  }
  report.profiled_gpu_ms += profile.total_ms;
  report.gap_ms += shares.gap_ms;
  report.overlap_ms += shares.overlap_ms;
  report.unique_experts_per_layer += traffic.unique_experts_per_layer;
  return {};
}

void finish(std::map<std::string, Row>& rows, Report& report) {
  const double steps = report.steps;
  for (double* value : {&report.wall_ms, &report.gpu_ms, &report.profiled_gpu_ms, &report.gap_ms,
                        &report.overlap_ms, &report.unique_experts_per_layer})
    *value /= steps;
  std::map<std::string, Row> families;
  std::map<std::string, std::set<std::string>> members;
  for (auto& [name, row] : rows) {
    row.ms /= steps;
    row.bytes = uint64_t(double(row.bytes) / steps);
    row.dispatches /= steps;
    report.kernels.push_back(row);
    const std::string key(family(name));
    auto& total = families[key];
    total.name = key;
    total.ms += row.ms;
    total.bytes += row.bytes;
    total.dispatches += row.dispatches;
    total.registers = std::max(total.registers, row.registers);
    members[key].insert(name);
  }
  for (auto& [name, row] : families) {
    for (const auto& member : members[name]) row.detail += (row.detail.empty() ? "" : ", ") + member;
    report.families.push_back(row);
  }
  std::ranges::stable_sort(report.kernels, std::ranges::greater{}, &Row::ms);
  std::ranges::stable_sort(report.families, std::ranges::greater{}, &Row::ms);
}
}

Result<Report> measure(ModelRunner& runner, const ModelConfig& config, uint32_t batch, uint32_t steps,
                      uint32_t warmup, const std::function<Status()>& step) {
  if ((batch != 1 && batch != 4) || !steps) return failure("hotspot audit measures M=1 or M=4 steps");
  ZERO_ASSIGN(graph, batch == 1 ? runner.recorded_graph() : runner.verification_graph());
  Report report;
  report.batch = batch;
  report.steps = steps;
  std::map<std::string, Row> rows;
  std::vector<double> host;
  host.reserve(steps);
  auto traffic = model_traffic(config, batch);
  for (uint32_t i = 0; i < 2 * (warmup + steps); ++i) {
    const bool profiled = i % 2 != 0;
    runner.enable_profile(profiled);
    runner.clear_profile();
    traffic.position = runner.position();
    const auto start = Clock::now();
    ZERO_CHECK(step());
    const std::chrono::duration<double, std::milli> wall = Clock::now() - start;
    if (i < 2 * warmup) continue;
    if (i == 2 * warmup) report.first_position = traffic.position;
    report.last_position = traffic.position;
    if (!profiled) {
      ZERO_ASSIGN(gpu, runner.last_gpu_ms());
      report.wall_ms += wall.count();
      report.gpu_ms += gpu;
      host.push_back(wall.count() - gpu);
    } else {
      const auto use = runner.last_expert_use();
      const double layers = runner.state_slots();
      traffic.unique_experts_per_layer = double(use.unique) / layers;
      traffic.shared_experts_per_layer = double(use.shared) / layers;
      traffic.direct_rows_per_layer = double(use.gate_direct) / layers;
      ZERO_CHECK(add_profile(*graph, runner.profile(), traffic, rows, report));
    }
  }
  runner.enable_profile(false);
  runner.clear_profile();
  std::ranges::sort(host);
  report.host_median_ms = host[host.size() / 2];
  report.host_max_ms = host.back();
  finish(rows, report);
  return report;
}

std::string render(const Report& r) {
  const double host = std::max(0.0, r.wall_ms - r.gpu_ms), step = r.profiled_gpu_ms + host;
  std::ostringstream out;
  out << std::fixed << std::setprecision(3)
      << "== M=" << r.batch << " hotspot audit: " << r.steps << " steps, positions " << r.first_position
      << ".." << r.last_position << ", " << std::setprecision(1) << r.unique_experts_per_layer
      << " unique experts/layer ==\n" << std::setprecision(3)
      << "unprofiled per step: wall " << r.wall_ms << " ms = GPU " << r.gpu_ms << " + host " << host
      << " (per token " << r.wall_ms / r.batch << " ms)\n"
      << "host per step:       median " << r.host_median_ms << " ms, worst " << r.host_max_ms << " ms\n"
      << "profiled per step:   GPU " << r.profiled_gpu_ms << " ms (timestamp cost "
      << std::showpos << r.profiled_gpu_ms - r.gpu_ms << std::noshowpos << "), overlapped " << r.overlap_ms
      << " ms\n%step is of profiled GPU + host = " << step << " ms; GB/s is modeled traffic, not a counter\n";
  const auto table = [&](std::string_view title, const std::vector<Row>& rows, bool kernels) {
    auto lines = rows;
    lines.push_back({"barrier / inter-dispatch gap", "", r.gap_ms});
    lines.push_back({"host: submit, fence wait, CPU", "", host});
    std::ranges::stable_sort(lines, std::ranges::greater{}, &Row::ms);
    out << '\n' << title << "\n   #  " << std::left << std::setw(36) << (kernels ? "kernel" : "family")
        << std::right << std::setw(9) << "ms/step" << std::setw(9) << "ms/token" << std::setw(8) << "%step"
        << std::setw(8) << "GB/s" << std::setw(5) << "GRF" << std::setw(7) << "calls"
        << (kernels ? "  shader" : "  members") << '\n';
    for (size_t i = 0; i < lines.size(); ++i) {
      const auto& row = lines[i];
      out << std::setw(4) << i + 1 << "  " << std::left << std::setw(36) << row.name << std::right
          << std::setprecision(3) << std::setw(9) << row.ms << std::setw(9) << row.ms / r.batch
          << std::setprecision(2) << std::setw(8) << (step > 0 ? 100 * row.ms / step : 0.0);
      if (row.dispatches > 0)
        out << std::setprecision(1) << std::setw(8) << (row.ms > 0 ? double(row.bytes) / row.ms / 1e6 : 0.0)
            << std::setw(5) << row.registers << std::setprecision(0) << std::setw(7) << row.dispatches
            << "  " << row.detail;
      out << '\n';
    }
    out << "      total" << std::setprecision(3) << std::setw(39) << step << std::setw(9) << step / r.batch
        << std::setprecision(2) << std::setw(8) << 100.0 << '\n';
  };
  table("Families, slowest first", r.families, false);
  table("Kernels, slowest first", r.kernels, true);
  return out.str();
}
}
