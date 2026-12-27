#pragma once
#include <string_view>
#include <vector>

namespace zero {
// For each line of an Xe assembly file, whether it can run again: whether its block lies on a cycle of the jumps.
[[nodiscard]] std::vector<bool> lines_in_loops(std::string_view assembly);
}
