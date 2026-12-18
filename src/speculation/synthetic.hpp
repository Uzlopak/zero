#pragma once
#include "ze/buffer.hpp"

#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// Benchmark only. Each rate is the unconditional probability of accepting
// a prefix that extends through this position.
[[nodiscard]] Result<std::vector<double>> synthetic_probabilities(uint32_t width,
    std::optional<double> length,std::string_view rates);
[[nodiscard]] Result<ZeBuffer> synthetic_table(ZeContext& context,const std::string& directory,
    std::span<const double> rates,uint64_t seed,uint32_t positions);
}
