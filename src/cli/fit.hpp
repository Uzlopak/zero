#pragma once
#include "cli/options.hpp"
#include <span>
#include <string>
#include <string_view>
#include <string>

namespace zero {
// True means a dry run completed, so the caller should skip model loading.
// `text` as one shell word.
std::string shell_quote(std::string_view text);
[[nodiscard]] Result<bool> apply_memory_fit(CliOptions&,uint32_t parallel,std::span<const char* const> original_argv);
[[nodiscard]] std::string fit_command(std::span<const char* const> original_argv,const CliOptions&);
}
