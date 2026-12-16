#pragma once
#include "core/status.hpp"

namespace zero {
[[nodiscard]] Result<int> run_split_experts(int argc,char** argv);
}
