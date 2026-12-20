#include "qwen-vl/tower_cache.hpp"
#include "core/test_support.hpp"
#include <memory>
#include <utility>
using namespace zero;
using namespace zero::vl;
struct Tracked {
  int* live;
  explicit Tracked(int& n) : live(&n) { ++n; }
  Tracked(Tracked&& other) noexcept : live(std::exchange(other.live,nullptr)) {}
  Tracked& operator=(Tracked&& other) noexcept {
    if(live) --*live;
    live=std::exchange(other.live,nullptr); return *this;
  }
  ~Tracked() { if(live) --*live; }
};
int main() {
  TowerCache<std::unique_ptr<int>> zero(0);
  test_require(!zero.insert({1,1},std::make_unique<int>(1)),"reject zero cache capacity");
  TowerCache<std::unique_ptr<int>> cache(2);
  test_ok(cache.insert({20,15},std::make_unique<int>(10)));
  test_ok(cache.insert({15,20},std::make_unique<int>(20)));
  test_require(cache.size()==2 && **cache.find({20,15})==10 && **cache.find({15,20})==20,"transposed grids stay distinct");
  test_require(cache.find({20,15})!=nullptr,"touch most recent");
  test_ok(cache.insert({16,16},std::make_unique<int>(30)));
  test_require(cache.find({15,20})==nullptr && cache.find({20,15}) && cache.find({16,16}),"LRU eviction");
  test_ok(cache.insert({20,15},std::make_unique<int>(40)));
  test_require(cache.size()==2 && **cache.find({20,15})==40,"replace existing recording");
  cache.clear(); test_require(cache.size()==0 && cache.find({16,16})==nullptr,"invalidate on growth");
  int live=0;
  TowerCache<Tracked> tracked(2);
  test_ok(tracked.insert({20,15},Tracked(live))); test_ok(tracked.insert({15,20},Tracked(live)));
  test_require(live==2,"both recordings retained");
  test_ok(tracked.insert({16,16},Tracked(live))); test_require(live==2,"eviction destroys recording");
  tracked.clear(); test_require(live==0,"growth invalidation destroys every recording");
  std::vector<VisionGrid> ab{{3,4},{4,3}},ba{{4,3},{3,4}},other{{3,3},{5,3}};
  test_ok(cache.insert_group(ab,std::make_unique<int>(11)));
  test_ok(cache.insert_group(ba,std::make_unique<int>(12)));
  test_require(**cache.find_group(ab)==11 && **cache.find_group(ba)==12 && !cache.find_group(other) &&
               !cache.find({6,4}),"cache distinguishes ordered partitions with equal patch counts");
  ab[1]={32,32};
  test_require(!cache.insert_group(ab,std::make_unique<int>(13)) && cache.size()==2,"reject aggregate overflow");
}
