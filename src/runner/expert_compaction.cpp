#include "runner/expert_compaction.hpp"
#include <algorithm>

namespace zero {
namespace {
// The slots that hold an expert, the best-scored first and ties by slot.
std::vector<uint32_t> ranked(std::span<const uint32_t> owners,std::span<const float> scores) {
  std::vector<uint32_t> residents;
  for (uint32_t s=0;s<owners.size();++s) if (owners[s] && owners[s]<=scores.size()) residents.push_back(s);
  std::ranges::stable_sort(residents,[&](uint32_t a,uint32_t b){return scores[owners[a]-1]>scores[owners[b]-1];});
  return residents;
}
}

void keep_per_layer(std::span<uint32_t> owners,std::span<const float> scores,uint32_t keep) {
  std::vector<uint32_t> after(owners.size()),held((scores.size()+255)/256);
  for (auto s:ranked(owners,scores)) if (held[(owners[s]-1)/256]++<keep) after[s]=owners[s];
  std::ranges::copy(after,owners.begin());
}

std::vector<ExpertMove> compact_experts(std::span<uint32_t> owners,std::span<const float> scores,uint32_t keep) {
  auto residents=ranked(owners,scores);
  residents.resize(std::min<size_t>(residents.size(),std::min<size_t>(keep,owners.size())));
  std::vector<uint32_t> after(owners.size());
  for (auto s:residents) if (s<keep) after[s]=owners[s];
  std::vector<ExpertMove> moves;
  // Those above the limit take the free slots below it, in order. There is one for each.
  uint32_t free=0;
  for (auto s:residents) if (s>=keep) {
    while (after[free]) ++free;
    after[free]=owners[s];
    moves.push_back({s,free});
  }
  std::ranges::copy(after,owners.begin());
  return moves;
}
}
