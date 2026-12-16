#include "serve/gpu_sensors.hpp"

#include <charconv>
#include <cmath>
#include <fstream>
#include <utility>
#ifdef __linux__
#include <linux/perf_event.h>
#include <sys/syscall.h>
#include <unistd.h>
#endif

namespace zero::serve {
namespace {
namespace fs = std::filesystem;

std::string line(const fs::path& file) {
  std::ifstream in(file);
  std::string text;
  std::getline(in, text);
  return text;
}

template <typename T>
std::optional<T> parse(std::string_view text, auto... options) {
  if (text.empty()) return {};
  T value{};
  const auto* end = text.data() + text.size();
  const auto result = std::from_chars(text.data(), end, value, options...);
  if (result.ec != std::errc{} || result.ptr != end) return {};
  return value;
}

std::optional<double> reading(const fs::path& path, double divisor) {
  if (const auto raw = parse<uint64_t>(line(path))) return double(*raw) / divisor;
  return {};
}

#ifdef __linux__
// Intel's integrated GPU has a dedicated energy event even on machines without
// a GPU hwmon power sensor. Keep the counter open between scrapes. A package
// energy counter would also include the CPU and cannot serve as a substitute.
class EnergyCounter {
 public:
  [[nodiscard]] static std::optional<EnergyCounter> open(const std::string& event_name) {
    const fs::path pmu = "/sys/bus/event_source/devices/power";
    const auto type = parse<uint32_t>(line(pmu / "type"));
    const auto cpu = parse<unsigned>(line(pmu / "cpumask"));
    const auto config = line(pmu / "events" / event_name);
    const auto scale = parse<double>(line(pmu / "events" / (event_name + ".scale")));
    if (!type || !cpu || !config.starts_with("event=0x") || !scale || !std::isfinite(*scale) || *scale <= 0 ||
        line(pmu / "events" / (event_name + ".unit")) != "Joules") return {};
    const auto event = parse<uint64_t>(std::string_view(config).substr(8), 16);
    if (!event) return {};
    perf_event_attr attr{};
    attr.type = *type;
    attr.size = sizeof(attr);
    attr.config = *event;
    const int fd = int(syscall(SYS_perf_event_open, &attr, -1, *cpu, -1, PERF_FLAG_FD_CLOEXEC));
    if (fd < 0) return {};
    return EnergyCounter(fd, *scale);
  }
  EnergyCounter(const EnergyCounter&) = delete;
  EnergyCounter(EnergyCounter&& other) noexcept : fd_(std::exchange(other.fd_, -1)), scale_(other.scale_) {}
  EnergyCounter& operator=(const EnergyCounter&) = delete;
  ~EnergyCounter() { if (fd_ >= 0) close(fd_); }
  std::optional<double> joules() const {
    uint64_t count = 0;
    if (fd_ < 0 || read(fd_, &count, sizeof count) != sizeof count) return {};
    return double(count) * scale_;
  }
 private:
  EnergyCounter(int fd, double scale) : fd_(fd), scale_(scale) {}
  int fd_ = -1;
  double scale_ = 0;
};
#endif

std::optional<double> temperature(const fs::path& folder, std::string_view label) {
  std::error_code error;
  for (fs::directory_iterator file(folder, error), end; !error && file != end; file.increment(error)) {
    const auto name = file->path().filename().string();
    if (!name.starts_with("temp") || !name.ends_with("_label") || line(file->path()) != label) continue;
    if (const auto value = reading(folder / (name.substr(0, name.size() - 6) + "_input"), 1000)) return value;
  }
  return {};
}

void platform_temperature(const fs::path& hwmon, DeviceStats& stats) {
  std::error_code error;
  for (fs::directory_iterator it(hwmon, error), end; !error && it != end; it.increment(error)) {
    const auto& folder = it->path();
    const auto name = line(folder / "name");
    if (name == "thinkpad" && !stats.temperature_celsius) stats.temperature_celsius = temperature(folder, "GPU");
    if (name == "coretemp" && !stats.cpu_package_celsius) stats.cpu_package_celsius = temperature(folder, "Package id 0");
  }
}
}

void read_gpu_sensors(const fs::path& device, const fs::path& drm, std::string_view pci, DeviceStats& stats) {
  std::error_code error;
  for (fs::directory_iterator it(device / "hwmon", error), end; !error && it != end; it.increment(error)) {
    const auto& folder = it->path();
    if (!stats.temperature_celsius) stats.temperature_celsius = temperature(folder, "pkg");
    if (!stats.temperature_celsius) stats.temperature_celsius = reading(folder / "temp1_input", 1000);
    if (!stats.power_watts) stats.power_watts = reading(folder / "power1_average", 1e6);
    if (!stats.power_watts) stats.power_watts = reading(folder / "power1_input", 1e6);
    if (!stats.power_limit_watts) stats.power_limit_watts = reading(folder / "power1_cap", 1e6);
    if (!stats.power_limit_watts) stats.power_limit_watts = reading(folder / "power1_max", 1e6);
    if (!stats.energy_joules) stats.energy_joules = reading(folder / "energy1_input", 1e6);
  }
  if (pci != "0000:00:02.0") return;
  platform_temperature(drm.parent_path() / "hwmon", stats);
#ifdef __linux__
  if (drm != "/sys/class/drm") return;
  if (!stats.power_watts && !stats.energy_joules) {
    static const auto gpu = EnergyCounter::open("energy-gpu");
    if (gpu) stats.energy_joules = gpu->joules();
  }
  static const auto package = EnergyCounter::open("energy-pkg");
  if (package) stats.cpu_package_joules = package->joules();
#endif
}
}
