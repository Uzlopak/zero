#include "runner/expert_compaction.hpp"
#include "core/test_support.hpp"
#include <array>

using namespace zero;
namespace {
std::vector<std::pair<uint32_t,uint32_t>> moved(std::span<uint32_t> owners,std::span<const float> scores,uint32_t keep) {
  std::vector<std::pair<uint32_t,uint32_t>> out;
  for (auto [from,to]:compact_experts(owners,scores,keep)) out.emplace_back(from,to);
  return out;
}
using Moves=std::vector<std::pair<uint32_t,uint32_t>>;
}
int main() {
  constexpr uint32_t off=~0u;
  // Owners are one-based by slot, scores are by expert.
  std::array<float,16> scores{};
  scores[0]=0.5f;scores[1]=3;scores[2]=0.25f;scores[3]=2;
  std::array<uint32_t,4> full{1,2,3,4};
  test_require(moved(full,scores,2)==Moves{{3,0}} && full==std::array<uint32_t,4>{4,2,0,0},
               "the two best stay, the one above the limit moves down");
  scores[4]=1;scores[6]=2;scores[8]=3;
  std::array<uint32_t,5> gaps{0,5,0,7,9};
  test_require(moved(gaps,scores,2)==Moves{{4,0},{3,1}} && gaps==std::array<uint32_t,5>{9,7,0,0,0},
               "the best goes to the first free slot, empty or not kept");
  std::array<uint32_t,4> low{0,0,3,off};
  test_require(moved(low,scores,3).empty() && low==std::array<uint32_t,4>{0,0,3,0},
               "a resident below the limit stays, a disabled slot holds nothing");
  std::array<float,16> equal{};
  equal.fill(1);
  std::array<uint32_t,3> ties{1,2,3};
  test_require(moved(ties,equal,2).empty() && ties==std::array<uint32_t,3>{1,2,0},"ties keep the lower slots");
  std::array<uint32_t,3> none{1,2,3};
  test_require(moved(none,scores,0).empty() && none==std::array<uint32_t,3>{0,0,0},"nothing kept");
  std::array<uint32_t,2> wide{2,4};
  test_require(moved(wide,scores,8).empty() && wide==std::array<uint32_t,2>{2,4},"a limit past the slots keeps all");
  // Layers that share the slots own them as layer*256+expert+1, and each keeps its own best.
  std::vector<float> pool(512,0.f);
  pool[0]=1;pool[1]=5;pool[2]=3;pool[256]=4;pool[257]=2;
  std::array<uint32_t,7> shared{1,2,0,3,257,258,off};
  keep_per_layer(shared,pool,1);
  test_require(shared==std::array<uint32_t,7>{0,2,0,0,257,0,0},"each layer's best stays");
  std::array<uint32_t,5> both{3,2,1,258,257};
  keep_per_layer(both,pool,2);
  test_require(both==std::array<uint32_t,5>{3,2,0,258,257},"a layer with no more than the limit keeps all");
}
