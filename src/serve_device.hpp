#pragma once
// What the machine says about the GPU, for /metrics: the clock the xe driver reports and system memory, which the
// integrated GPU shares. A value that cannot be read is absent, never guessed.
#include <cstdint>
#include <filesystem>
#include <optional>

namespace zero::serve {
struct DeviceStats {
  std::optional<double> clock_mhz, max_clock_mhz;
  std::optional<uint64_t> memory_available, memory_total;  // bytes
};
// `drm` is /sys/class/drm and `meminfo` /proc/meminfo, or stand-ins for a test.
[[nodiscard]] DeviceStats read_device_stats(const std::filesystem::path& drm = "/sys/class/drm",
                                            const std::filesystem::path& meminfo = "/proc/meminfo");
}
