#pragma once
#include "status.hpp"
#include <array>
#include <optional>
#include <span>
#include <cstdint>

namespace zero {
// Unknown constant expressions remain unavailable, rather than inventing a size.
[[nodiscard]] Result<std::optional<std::array<uint32_t,3>>> spirv_workgroup_size(
    std::span<const uint32_t> code, std::span<const std::pair<uint32_t,uint32_t>> specialization);
}
