#pragma once
#include "core/status.hpp"

#include <span>
#include <string_view>

namespace zero {
// `zero [--model-dir DIR] [--dflash2-dir DIR]` on a terminal: a menu for the settings of `zero serve`, which it then
// runs. Returns the exit code.
[[nodiscard]] Result<int> run_launch(std::span<const char* const> args,const char* executable);
}
