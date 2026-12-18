#pragma once
#include "core/status.hpp"
#include <span>

namespace zero {
// Arguments after "zero download". Fetches one public file on explicit request.
[[nodiscard]] Result<int> run_download(std::span<const std::string_view> args);
}
