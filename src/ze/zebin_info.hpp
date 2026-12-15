#pragma once
// What a native binary's .ze_info section says about a kernel and the driver's kernel properties do not.
#include <cstdint>
#include <string_view>

namespace zero {
// GRFs per hardware thread from kernels[].execution_env.grf_count in .ze_info.
// Missing metadata, invalid ELF/YAML or an invalid count yields 0 (unknown).
[[nodiscard]] uint32_t zebin_grf_count(std::string_view binary, std::string_view kernel);
}
