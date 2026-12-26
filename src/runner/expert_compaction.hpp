#pragma once
#include <cstdint>
#include <span>
#include <vector>

namespace zero {
struct ExpertMove { uint32_t from,to; };

// Which slots of a layer move so that its `keep` best-scored residents all sit below `keep`, best first.
// `owners` are one-based experts by slot, 0 or anything out of range for none, and `scores` are by expert.
// On return `owners` is the table after the moves: every other slot is empty.
[[nodiscard]] std::vector<ExpertMove> compact_experts(std::span<uint32_t> owners,std::span<const float> scores,
                                                      uint32_t keep);

// For layers that share the slots (owners are layer*256+expert+1): empties every slot but each layer's `keep`
// best-scored.
void keep_per_layer(std::span<uint32_t> owners,std::span<const float> scores,uint32_t keep);
}
