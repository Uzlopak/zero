#include "serve_device.hpp"

#include "status.hpp"

#include <algorithm>
#include <fstream>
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

// The xe driver's frequency folder of the first Intel card: <drm>/card<N>/device/tile0/gt0/freq0.
std::optional<fs::path> intel_clock_folder(const fs::path& drm) {
  std::error_code error;
  std::vector<fs::path> cards;
  for (fs::directory_iterator entry(drm, error), end; !error && entry != end; entry.increment(error)) {
    const std::string name = entry->path().filename().string();
    if (name.size() > 4 && name.starts_with("card") && name.find_first_not_of("0123456789", 4) == std::string::npos)
      cards.push_back(entry->path());
  }
  std::ranges::sort(cards);
  for (const auto& card : cards) {
    if (first_line(card / "device" / "vendor") != "0x8086") continue;
    const auto folder = card / "device" / "tile0" / "gt0" / "freq0";
    if (fs::exists(folder / "act_freq", error)) return folder;
  }
  return {};
}
}

// An integrated GPU has no memory of its own: it shares the RAM. What it can still take is what the system can give
// (MemAvailable) plus the freed pages the GPU driver keeps pooled for its next allocation (GPUReclaim), as Strata reads it.
DeviceStats read_device_stats(const fs::path& drm, const fs::path& meminfo) {
  DeviceStats stats;
  if (const auto folder = intel_clock_folder(drm)) {
    if (const auto clock = number(first_line(*folder / "act_freq"))) stats.clock_mhz = double(*clock);
    if (const auto limit = number(first_line(*folder / "max_freq"))) stats.max_clock_mhz = double(*limit);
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
