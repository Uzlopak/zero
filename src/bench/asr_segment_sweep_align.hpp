#pragma once
#include "core/status.hpp"
#include <vector>
namespace zero::asr_sweep {
[[nodiscard]] Result<std::string> compare(std::string_view reference, const std::vector<std::string> &pieces);
}
