#pragma once
#include "core/status.hpp"
#include "model/config.hpp"

#include <span>
#include <vector>

namespace zero {
// Appends the table rows (ple.heads() per token) of tokens[first..]; earlier
// tokens are context, and anything before an EOS or the start reads as EOS.
[[nodiscard]] Status qwen4_ple_rows(const Qwen4Ple&, std::span<const uint32_t> tokens, size_t first,
                                    std::vector<uint32_t>& rows);
}
