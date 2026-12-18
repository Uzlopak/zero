#pragma once
#include "model/vision.hpp"
#include <algorithm>
#include <list>

namespace zero {
// One cache per projector, accessed under the encoder lock. A lookup borrows
// the stored rows until the next insertion. Positions belong to each prompt.
class ProjectionCache {
 public:
  explicit ProjectionCache(size_t limit=64u<<20):limit_(limit) {}

  struct Hit { VisionGrid grid{}; std::span<const float> rows; };

  // Each projector fixes the preprocessing settings, so exact bytes also identify the grid.
  [[nodiscard]] Hit get(const ImageBytes& image) {
    for (auto it=entries_.begin();it!=entries_.end();++it) {
      if (it->image!=image) continue;
      entries_.splice(entries_.begin(),entries_,it);
      return {it->grid,it->rows};
    }
    return {};
  }

  void put(const ImageBytes& image,VisionGrid grid,std::span<const float> rows) {
    if (rows.empty() || rows.size_bytes()>limit_ || image.size()>limit_-rows.size_bytes()) return;
    const size_t bytes=image.size()+rows.size_bytes();
    while (entries_.size()>=16 || used_>limit_-bytes) {
      const auto& old=entries_.back();
      used_-=old.image.size()+old.rows.size()*sizeof(float);
      entries_.pop_back();
    }
    entries_.push_front({image,grid,{rows.begin(),rows.end()}});
    used_+=bytes;
  }

 private:
  struct Entry {
    ImageBytes image;
    VisionGrid grid;
    std::vector<float> rows;
  };
  std::list<Entry> entries_;
  size_t limit_,used_=0;
};
}
