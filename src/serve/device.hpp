#pragma once
// What the machine says about the GPU, for /metrics: the clock the xe driver reports and system memory, which the
// integrated GPU shares. A value that cannot be read is absent, never guessed.
#include <cstdint>
#include <filesystem>
#include <map>
#include <optional>
#include <string>

namespace zero::serve {
struct DeviceStats {
  std::optional<double> clock_mhz, max_clock_mhz;
  std::optional<double> temperature_celsius, power_watts, energy_joules;
  std::optional<double> power_limit_watts, cpu_package_celsius, cpu_package_joules;
  std::optional<uint64_t> memory_available, memory_total;  // bytes
  std::optional<bool> throttled;                 // the card is held below its clock limit
  std::map<std::string, bool> throttle_reasons;  // by name (pl1, thermal, ...): which hold it
  std::optional<uint64_t> own_memory;            // bytes this process holds on the card (its DRM clients' fdinfo)
  struct Cycles {
    uint64_t busy = 0, total = 0;
  };
  std::map<std::string, Cycles> engines;  // this process's engine cycles by engine (rcs, ccs, ...), against the card's
};
// `drm` is /sys/class/drm and `meminfo` /proc/meminfo, or stand-ins for a test.
[[nodiscard]] DeviceStats read_device_stats(const std::filesystem::path& drm = "/sys/class/drm",
                                            const std::filesystem::path& meminfo = "/proc/meminfo",
                                            const std::filesystem::path& proc = "/proc/self");
}
