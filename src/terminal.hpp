#pragma once
#include <cstdio>

namespace zero {
[[nodiscard]] bool is_terminal(std::FILE* stream) noexcept;
}
