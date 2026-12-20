#pragma once
#include "model/projector.hpp"
#include <algorithm>
#include <utility>
#include <vector>
namespace zero::vl {
// A group uses the same workspace bound as a single maximum-size image.
// Sub-32-patch attention produces FP32 instead of the grouped packed layout.
[[nodiscard]] inline Result<uint32_t> tower_cells(std::span<const VisionGrid> grids) {
  if(grids.empty() || grids.size()>max_images) return failure("invalid tower group size");
  uint32_t total=0;
  for(auto grid:grids) {
    const auto cells=uint64_t(grid.width)*grid.height;
    if(!cells || (grids.size()>1 && cells<8) || cells>1024-total) return failure("invalid tower segment");
    total+=uint32_t(cells);
  }
  return total;
}
// One instance belongs to a fixed context, kernel/weight set and workspace generation.
template<class T> class TowerCache {
 public:
  explicit TowerCache(size_t capacity) : capacity_(capacity) {}
  [[nodiscard]] Status insert(VisionGrid grid,T value) { return insert_group({&grid,1},std::move(value)); }
  T* find(VisionGrid grid) { return find_group({&grid,1}); }
  [[nodiscard]] Status insert_group(std::span<const VisionGrid> grids,T value) {
    if(!capacity_) return failure("invalid tower cache capacity");
    ZERO_CHECK(tower_cells(grids));
    auto it=locate(grids);
    if(it!=entries_.end()) entries_.erase(it);
    if(entries_.size()==capacity_) entries_.erase(entries_.begin());
    entries_.push_back(Entry{{grids.begin(),grids.end()},std::move(value)});
    return {};
  }
  T* find_group(std::span<const VisionGrid> grids) {
    auto it=locate(grids);
    if(it==entries_.end()) return nullptr;
    std::rotate(it,it+1,entries_.end());
    return &entries_.back().value;
  }
  void clear() { entries_.clear(); }
  size_t size() const { return entries_.size(); }
 private:
  struct Entry { std::vector<VisionGrid> grids; T value; };
  auto locate(std::span<const VisionGrid> grids) {
    return std::ranges::find_if(entries_,[&](const Entry& entry) {
      return std::ranges::equal(entry.grids,grids,[](VisionGrid a,VisionGrid b) {
        return a.width==b.width && a.height==b.height;
      });
    });
  }
  size_t capacity_;
  std::vector<Entry> entries_;
};
}
