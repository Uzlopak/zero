#pragma once
#include "asm_info.hpp"
#include <string>
#include <vector>

namespace zero {
// The kernel files a path names: the file itself, or every `.text.*.asm` in a folder and in the folders below it, sorted
// (links to folders are not followed).
[[nodiscard]] Result<std::vector<std::string>> asm_paths(const std::string& path);
struct AsmKernel { std::string text; AsmInfo info; };
// A `.text.<name>.asm` with the entry of `<name>` in the `.ze_info` beside it.
[[nodiscard]] Result<AsmKernel> load_kernel(const std::string& path);
}
