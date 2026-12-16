#pragma once
#include "serve/device.hpp"
#include <string_view>

namespace zero::serve {
void read_gpu_sensors(const std::filesystem::path& device, const std::filesystem::path& drm,
                      std::string_view pci, DeviceStats& stats);
}
