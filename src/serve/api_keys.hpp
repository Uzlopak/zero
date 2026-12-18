#pragma once
#include "core/status.hpp"
#include <vector>

namespace zero::serve {
[[nodiscard]] Result<std::vector<std::string>> read_api_keys(const std::string& path);
}
