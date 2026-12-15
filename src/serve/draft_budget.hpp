#pragma once
#include <cstdint>
#include <span>
#include <vector>

namespace zero::serve {
// Host scheduling only: reserve one target row per ready decode, then share speculative
// rows. Rotate remainder rows across virtual rounds. Zero rows disables this policy.
[[nodiscard]] uint32_t draft_budget(uint32_t rows,uint32_t ready,uint64_t turn,uint32_t configured);
[[nodiscard]] std::vector<uint32_t> share_drafts(uint32_t rows,std::span<const uint32_t> ceilings,uint64_t round);
}
