#include "serve/device.hpp"
#include "serve/gpu_sensors.hpp"

#include "core/status.hpp"

#include <algorithm>
#include <fstream>
#include <map>
#include <set>
#include <string>
#include <vector>

namespace zero::serve {
namespace {
namespace fs = std::filesystem;

std::optional<std::string> first_line(const fs::path& path) {
  std::ifstream input(path);
  std::string line;
  if (!std::getline(input, line)) return {};
  return line;
}

std::optional<uint64_t> number(const std::optional<std::string>& text) {
  if (!text) return {};
  std::string_view digits = *text;
  digits = digits.substr(0, digits.find_first_not_of("0123456789"));
  if (digits.empty()) return {};
  const auto parsed = parse_number<uint64_t>(digits, "device value");
  if (!parsed) return {};
  return *parsed;
}

// A size as fdinfo prints it: bytes, or a number with its unit.
std::optional<uint64_t> size_bytes(const std::optional<std::string>& text) {
  const auto value = number(text);
  if (!value) return {};
  uint64_t unit = 1;
  if (text->ends_with("KiB")) unit = 1024;
  else if (text->ends_with("MiB")) unit = 1024 * 1024;
  else if (text->ends_with("GiB")) unit = 1024 * 1024 * 1024;
  return *value * unit;
}

// The first Intel card with an xe frequency folder: its device directory, as <drm>/card<N>/device.
std::optional<fs::path> intel_card(const fs::path& drm) {
  std::error_code error;
  std::vector<fs::path> cards;
  for (fs::directory_iterator entry(drm, error), end; !error && entry != end; entry.increment(error)) {
    const std::string name = entry->path().filename().string();
    if (name.size() > 4 && name.starts_with("card") && name.find_first_not_of("0123456789", 4) == std::string::npos)
      cards.push_back(entry->path());
  }
  // By card number: a shorter name is a smaller one.
  std::ranges::sort(cards, {}, [](const fs::path& card) { return std::pair(card.native().size(), card.native()); });
  for (const auto& card : cards) {
    if (first_line(card / "device" / "vendor") != "0x8086") continue;
    if (fs::exists(card / "device" / "tile0" / "gt0" / "freq0" / "act_freq", error)) return card / "device";
  }
  return {};
}

// The card's PCI address, which fdinfo calls drm-pdev: the name of the directory its device link points to.
std::string pci_address(const fs::path& device) {
  std::error_code error;
  const auto real = fs::canonical(device, error);
  return error ? std::string() : real.filename().string();
}

// throttle/status is 1 while the card is held below its limit, and each reason_<name> file says whether that reason holds.
void read_throttle(const fs::path& folder, DeviceStats& stats) {
  if (const auto status = number(first_line(folder / "status"))) stats.throttled = *status != 0;
  std::error_code error;
  for (fs::directory_iterator entry(folder, error), end; !error && entry != end; entry.increment(error)) {
    const std::string name = entry->path().filename().string();
    if (!name.starts_with("reason_")) continue;
    if (const auto held = number(first_line(entry->path()))) stats.throttle_reasons[name.substr(7)] = *held != 0;
  }
}

// The DRM clients of this process on the card (fdinfo names it by PCI address, drm-pdev), each client once however many
// descriptors hold it: the memory they keep resident (system and GTT, which is where an integrated GPU's lives, as
// Strata reads it) and each engine's busy cycles against the card's total.
void read_clients(const fs::path& proc, const std::string& pci, DeviceStats& stats) {
  std::error_code error;
  std::set<std::string> seen;
  uint64_t resident = 0;
  bool any = false;
  for (fs::directory_iterator entry(proc / "fdinfo", error), end; !error && entry != end; entry.increment(error)) {
    std::ifstream input(entry->path());
    std::map<std::string, std::string> fields;
    for (std::string line; std::getline(input, line);) {
      const auto colon = line.find(':');
      if (colon == std::string::npos) continue;
      const auto value = line.find_first_not_of(" \t", colon + 1);
      fields[line.substr(0, colon)] = value == std::string::npos ? "" : line.substr(value);
    }
    if (!fields.contains("drm-client-id") || fields["drm-pdev"] != pci || !seen.insert(fields["drm-client-id"]).second) continue;
    any = true;
    for (const auto& key : {"drm-resident-system", "drm-resident-gtt"})
      if (const auto size = size_bytes(fields.contains(key) ? std::optional(fields[key]) : std::nullopt)) resident += *size;
    for (const auto& [key, value] : fields) {
      if (!key.starts_with("drm-cycles-")) continue;
      const auto engine = key.substr(11);
      const auto busy = number(value), total = number(fields.contains("drm-total-cycles-" + engine) ? std::optional(fields["drm-total-cycles-" + engine]) : std::nullopt);
      if (!busy || !total) continue;
      stats.engines[engine].busy += *busy;
      stats.engines[engine].total = std::max(stats.engines[engine].total, *total);
    }
  }
  if (any) stats.own_memory = resident;
}
}

// An integrated GPU has no memory of its own: it shares the RAM. What it can still take is what the system can give
// (MemAvailable) plus the freed pages the GPU driver keeps pooled for its next allocation (GPUReclaim), as Strata reads it.
DeviceStats read_device_stats(const fs::path& drm, const fs::path& meminfo, const fs::path& proc) {
  DeviceStats stats;
  if (const auto card = intel_card(drm)) {
    const auto folder = *card / "tile0" / "gt0" / "freq0";
    read_throttle(folder / "throttle", stats);
    const auto pci = pci_address(*card);
    read_gpu_sensors(*card, drm, pci, stats);
    // Without the address, a client that names none would count as this card's.
    if (!pci.empty()) read_clients(proc, pci, stats);
    if (const auto clock = number(first_line(folder / "act_freq"))) stats.clock_mhz = double(*clock);
    if (const auto limit = number(first_line(folder / "max_freq"))) stats.max_clock_mhz = double(*limit);
  }
  std::ifstream input(meminfo);
  std::string line;
  std::optional<uint64_t> total, available, reclaim;
  while (std::getline(input, line)) {
    const auto colon = line.find(':');
    if (colon == std::string::npos) continue;
    const auto key = std::string_view(line).substr(0, colon);
    const auto kib = number(line.substr(line.find_first_not_of(" \t", colon + 1) == std::string::npos ? line.size() : line.find_first_not_of(" \t", colon + 1)));
    if (!kib) continue;
    if (key == "MemTotal") total = *kib * 1024;
    else if (key == "MemAvailable") available = *kib * 1024;
    else if (key == "GPUReclaim") reclaim = *kib * 1024;
  }
  stats.memory_total = total;
  if (available) stats.memory_available = *available + reclaim.value_or(0);
  return stats;
}
}
