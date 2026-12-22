#include "serve/overview_stats.hpp"

#include <algorithm>
#include <cctype>

namespace zero::serve {
namespace {
bool successful(const RequestRow& row) { return row.reason == "stop" || row.reason == "length"; }
Percentiles percentiles(std::vector<double> values) {
  Percentiles result;
  result.samples = values.size();
  if (values.empty()) return result;
  std::ranges::sort(values);
  constexpr std::array<size_t, 3> ranks{50, 90, 99};
  for (size_t i = 0; i < ranks.size(); ++i) result.values[i] = values[(ranks[i] * values.size() + 99) / 100 - 1];
  return result;
}
std::span<const RequestRow> newest(std::span<const RequestRow> rows, size_t range) {
  return rows.first(std::min(rows.size(), range));
}
}

Latency latency_stats(std::span<const RequestRow> rows, size_t range) {
  Latency result;
  std::vector<double> queue, first, total;
  for (const auto& row : newest(rows, range)) {
    if (!successful(row)) continue;
    ++result.requests;
    queue.push_back(row.queue_ms);
    total.push_back(row.duration_ms);
    if (row.timing.first_ms) first.push_back(*row.timing.first_ms);
    for (size_t i = 0; i < result.bins.size(); ++i) {
      result.bins[i] += row.timing.intervals[i];
      result.intervals += row.timing.intervals[i];
    }
  }
  result.queue = percentiles(std::move(queue));
  result.first = percentiles(std::move(first));
  result.total = percentiles(std::move(total));
  return result;
}

// The limits are bucket edges and the upper bound is inclusive, so only later buckets stall.
Stalls stall_stats(std::span<const RequestRow> rows, size_t threshold, size_t range, bool successful_only) {
  Stalls result;
  const auto shown = newest(rows, range);
  for (auto row = shown.rbegin(); row != shown.rend(); ++row) {  // oldest first, so `last` is the newest
    if (successful_only && !successful(*row)) continue;
    const uint64_t before = result.count;
    const auto& bins = row->timing.intervals;
    for (size_t i = 0; i < bins.size(); ++i) {
      result.intervals += bins[i];
      if (i >= TokenTiming::bounds_ms.size() || size_t(TokenTiming::bounds_ms[i]) > threshold) result.count += bins[i];
    }
    result.affected += result.count > before;
    if (row->timing.last_gap_ms) result.last = row->timing.last_gap_ms;
    if (row->timing.max_gap_ms) result.longest = std::max(result.longest.value_or(0), *row->timing.max_gap_ms);
  }
  return result;
}

// Each sequence that verified a draft offered position 1 once. Acceptance is a
// prefix, so subtracting adjacent survival counts recovers exact lengths.
std::optional<Verification> verification(const std::vector<uint64_t>& offered, const std::vector<uint64_t>& accepted) {
  if (offered.empty() || !offered.front() || accepted.size() != offered.size()) return std::nullopt;
  Verification result;
  result.rounds = offered.front();
  uint64_t previous = result.rounds, hits = 0;
  for (size_t i = 0; i < offered.size() && offered[i]; ++i) {
    if (accepted[i] > previous || accepted[i] > offered[i]) return std::nullopt;
    result.lengths.push_back(previous - accepted[i]);
    previous = accepted[i];
    hits += accepted[i];
  }
  result.lengths.push_back(previous);
  result.tokens = 1 + double(hits) / double(result.rounds);
  return result;
}

// The slots, the queue and the history are read apart. A finished request supersedes a busy
// slot, and a busy slot a stale queue entry, of the same ID.
std::vector<ListRow> request_list(const Overview& now, std::string_view outcome, std::string_view search) {
  std::vector<ListRow> rows;
  const auto seen = [&](const std::string& id) {
    return std::ranges::any_of(now.recent, [&](const auto& row) { return row.id == id; }) ||
           std::ranges::any_of(rows, [&](const auto& row) { return row.id == id; });
  };
  for (const auto& slot : now.slots)
    if (slot.busy && !slot.request.empty() && !seen(slot.request)) rows.push_back({slot.request, slot.phase, nullptr, &slot});
  for (const auto& entry : now.queue)
    if (!seen(entry.id)) rows.push_back({entry.id, "queued", nullptr, nullptr, &entry});
  for (const auto& row : now.recent) rows.push_back({row.id, row.reason, &row});
  const auto lower = [](std::string_view text) {
    std::string out(text);
    for (auto& c : out) c = char(std::tolower(static_cast<unsigned char>(c)));
    return out;
  };
  const auto term = lower(search);
  std::erase_if(rows, [&](const ListRow& row) {
    const bool state = outcome.empty() || (outcome == "live" ? !row.done : row.state == outcome);
    return !state || !lower(row.id).contains(term);
  });
  return rows;
}

Sample take_sample(const Overview& now, const Overview* before, double seconds, double time) {
  Sample out;
  out.time = time;
  const auto& device = now.device;
  const bool rates = before && seconds > 0;
  const auto power = [&](std::optional<double> watts, std::optional<double> joules, std::optional<double> previous) {
    if (watts) return *watts;
    if (rates && joules && previous && *joules >= *previous) return (*joules - *previous) / seconds;
    return double(NAN);
  };
  constexpr double gib = double(1ULL << 30);
  out.clock = device.clock_mhz.value_or(NAN);
  if (device.own_memory) out.resident = double(*device.own_memory) / gib;
  if (device.memory_available) out.available = double(*device.memory_available) / gib;
  out.gpu_temperature = device.temperature_celsius.value_or(NAN);
  out.package_temperature = device.cpu_package_celsius.value_or(NAN);
  out.gpu_power = power(device.power_watts, device.energy_joules, before ? before->device.energy_joules : std::nullopt);
  out.package_power = power({}, device.cpu_package_joules, before ? before->device.cpu_package_joules : std::nullopt);
  if (now.experts_loaded) out.experts = double(*now.experts_loaded);
  if (now.expert_loads) out.expert_loads = double(*now.expert_loads);
  out.throttled = device.throttled.value_or(false);
  for (const auto& slot : now.slots)
    if (slot.busy && !slot.request.empty()) out.active.push_back(slot.request);
  if (!rates) return out;
  // Each engine's share of its clock cycles between the samples; `load` is the compute one's.
  for (const auto& [name, cycles] : device.engines) {
    const auto old = before->device.engines.find(name);
    if (old == before->device.engines.end() || cycles.total <= old->second.total || cycles.busy < old->second.busy) continue;
    out.engines[name] = 100.0 * double(cycles.busy - old->second.busy) / double(cycles.total - old->second.total);
  }
  for (const auto* name : {"ccs", "compute", "rcs"})
    if (const auto found = out.engines.find(name); found != out.engines.end()) {
      out.load = found->second;
      break;
    }
  // Only requests already past their start in the earlier sample count towards the rates.
  uint64_t read = 0, written = 0;
  for (const auto& slot : now.slots)
    for (const auto& old : before->slots) {
      if (!slot.busy || !old.start || old.id != slot.id || old.request != slot.request) continue;
      const uint32_t prompt = slot.processed - std::min(old.processed, slot.processed);
      const uint32_t decoded = slot.decoded - std::min(old.decoded, slot.decoded);
      read += prompt;
      written += decoded;
      out.slot_rates[slot.id] = double(decoded ? decoded : prompt) / seconds;
    }
  out.prefill = double(read) / seconds;
  out.decode = double(written) / seconds;
  return out;
}
}
