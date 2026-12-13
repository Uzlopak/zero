#pragma once
// What a native binary's .ze_info section says about a kernel and the driver's kernel properties do not.
#include <cstdint>
#include <string_view>

namespace zero {
// Registers (GRFs) per hardware thread of `kernel`; 0 if the binary does not say.
uint32_t zebin_grf_count(std::string_view binary, std::string_view kernel);
}
