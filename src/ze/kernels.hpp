#pragma once
#include <filesystem>
#include <string>
#include <string_view>

namespace zero {
// Where the assembled kernels live: ZERO_KERNELS, else `ze` next to the executable.
// Set ZERO_KERNELS at startup; do not mutate the process environment concurrently
// with this call. Linux executable discovery falls back to `build/ze` on failure.
[[nodiscard]] std::string ze_kernel_directory();
// Preserve explicit paths verbatim: whitespace and symlink/.. can be meaningful.
// An empty executable denotes failed discovery and selects `build/ze`.
[[nodiscard]] std::string ze_kernel_directory_from(
    std::string_view override_path, const std::filesystem::path& executable);
}
