#pragma once
#include "core/status.hpp"
#include "model/vision.hpp"
#include <algorithm>
#include <utility>
#include <vector>
namespace zero::vl {
// Values are invalidated by cache mutation. One instance belongs to one fixed
// context, immutable kernel/weight set and workspace generation.
template<class T> class TowerCache {
 public:
  explicit TowerCache(size_t capacity) : capacity_(capacity) {}
  [[nodiscard]] Status insert(VisionGrid grid,T value) {
    if(!capacity_ || !grid.width || !grid.height || uint64_t(grid.width)*grid.height>1024) return failure("invalid tower cache entry");
    for(size_t i=0;i<entries_.size();++i) if(equal(entries_[i].grid,grid)) {
      entries_.erase(entries_.begin()+std::ptrdiff_t(i)); break;
    }
    if(entries_.size()==capacity_) entries_.erase(entries_.begin());
    entries_.push_back(Entry{grid,std::move(value)});
    return {};
  }
  T* find(VisionGrid grid) {
    for(size_t i=0;i<entries_.size();++i) if(equal(entries_[i].grid,grid)) {
      std::rotate(entries_.begin()+std::ptrdiff_t(i),entries_.begin()+std::ptrdiff_t(i+1),entries_.end());
      return &entries_.back().value;
    }
    return nullptr;
  }
  void clear() { entries_.clear(); }
  size_t size() const { return entries_.size(); }
 private:
  struct Entry { VisionGrid grid; T value; };
  static bool equal(VisionGrid a,VisionGrid b) { return a.width==b.width && a.height==b.height; }
  size_t capacity_;
  std::vector<Entry> entries_;
};
}
