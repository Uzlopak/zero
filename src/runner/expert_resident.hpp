#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <span>
#include <string>
#include <vector>

namespace zero {
// One expert a cache held, and how worth keeping the planner scored it.
struct ResidentExpert { uint32_t layer,expert; float score; };

// The list a cache leaves behind: a line "zero-experts 1 LAYERS EXPERTS", then "LAYER EXPERT SCORE" each.
// It names experts only, so a list that is out of date costs reads and cannot change what is computed.
[[nodiscard]] Status write_residents(const std::string& path,uint32_t layers,uint32_t experts,
                                     std::span<const ResidentExpert>);
// Fails on a missing file, another shape of model, and anything it cannot read whole.
[[nodiscard]] Result<std::vector<ResidentExpert>> read_residents(const std::string& path,uint32_t layers,
                                                                 uint32_t experts);
}
