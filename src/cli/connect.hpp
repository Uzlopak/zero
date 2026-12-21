#pragma once
#include "core/status.hpp"

#include <span>
#include <string_view>

namespace zero {
// Arguments after "zero connect". Prints or writes the setup for an app that talks to a running server.
[[nodiscard]] Result<int> run_connect(std::span<const std::string_view> args);
}
