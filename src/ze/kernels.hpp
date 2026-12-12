#pragma once
#include <string>

namespace zero {
// Where the assembled kernels live: ZERO_KERNELS, else `ze` next to the executable.
std::string ze_kernel_directory();
}
