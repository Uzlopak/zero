#include "qwen-vl/projection_cache.hpp"
#include "core/test_support.hpp"
#include <limits>
#include <memory>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
ProjectionKey key(uint8_t v) { return std::make_shared<const ImageBytes>(ImageBytes{v}); }
std::vector<float> rows(float v) { return std::vector<float>(2048,v); }
}
int main() {
  constexpr size_t entry=1+2048*4;
  auto cache=test_value(ProjectionCache::create(nullptr,entry*2,entry*4,2));
  auto memory=cache.memory();
  auto a=test_value(cache.make_host(key(1),{1,1},rows(1)));
  auto b=test_value(cache.make_host(key(2),{1,1},rows(2)));
  test_ok(cache.publish({a,b}));
  test_require(cache.stats().resident_entries==2 && cache.stats().resident_bytes==2*entry && memory->live_bytes()==2*entry,"cache accounting");
  auto other=test_value(ProjectionCache::create(nullptr,entry*2,entry*4,2));
  auto foreign=test_value(other.make_host(key(7),{1,1},rows(7)));
  test_require(!cache.publish({a,foreign}) && cache.stats().resident_entries==2,"foreign entry fails atomically");
  auto queued=cache.lookup(*key(1)); test_require(queued && queued.host_rows()[0]==1,"host lookup");
  auto c=test_value(cache.make_host(key(3),{1,1},rows(3)));
  test_ok(cache.publish({c}));
  test_require(!cache.lookup(*key(1)) && queued.host_rows()[0]==1,"evicted queued lease survives");
  test_require(cache.stats().resident_entries==2 && memory->live_bytes()==3*entry,"evicted lease stays charged");
  auto d=test_value(cache.make_host(key(4),{1,1},rows(4)));
  test_require(!cache.make_host(key(5),{1,1},rows(5)),"live cap covers pending and evicted leases");
  d={}; queued={}; a={};
  test_require(memory->live_bytes()==2*entry,"release reclaims evicted rows and pending rows");
  auto bad=rows(0); bad[4]=std::numeric_limits<float>::quiet_NaN();
  test_require(!cache.make_host(key(8),{1,1},std::move(bad)),"reject nonfinite rows");
  test_require(!cache.make_host(key(8),{0,1},rows(1)),"reject invalid grid");
  test_require(!cache.make_host(key(8),{1,1},std::vector<float>(2047)),"reject short rows");
  cache.clear(); b={}; c={};
  test_require(memory->live_bytes()==0,"clear releases unleased allocations");
  auto orphan=test_value(cache.make_host(key(9),{1,1},rows(9)));
  test_ok(cache.publish({orphan}));
  cache.clear(); test_require(memory->live_bytes()==entry && orphan.host_rows()[0]==9,"shutdown preserves outstanding lease");
  orphan={}; test_require(memory->live_bytes()==0,"last lease releases shutdown allocation");
  auto oversized=rows(1); oversized.reserve(4096);
  auto charged=test_value(cache.make_host(key(10),{1,1},std::move(oversized)));
  test_require(charged.bytes()==1+4096*4 && memory->live_bytes()==1+4096*4,"charge actual vector capacity");
  charged={};
  auto write=test_value(cache.make_host_write(key(11),{1,1}));
  test_require(memory->live_bytes()==entry && write.rows().size()==2048,"host output reserved before use");
  write.rows()[0]=std::numeric_limits<float>::infinity();
  test_require(!std::move(write).seal() && memory->live_bytes()==0,"nonfinite host write rolls back");
  auto checked=test_value(cache.make_host_write(key(11),{1,1}));
  test_require(!std::move(checked).seal_after_gpu(0) && memory->live_bytes()==0,"failed GPU flag rolls back host write");
  auto x=test_value(cache.make_host(key(12),{1,1},rows(1)));
  auto y=test_value(cache.make_host(key(12),{1,1},rows(2)));
  test_require(!cache.publish({x,y}) && cache.stats().resident_entries==0,"conflicting keys fail without partial publication");
  x={}; y={};
  {
    auto defaults=test_value(ProjectionCache::create(nullptr));
    for(uint8_t i=1;i<=17;++i) {
      auto item=test_value(defaults.make_host(key(i),{1,1},rows(float(i)))); test_ok(defaults.publish({item}));
    }
    test_require(defaults.stats().resident_entries==16 && !defaults.lookup(*key(1)) && defaults.lookup(*key(17)),"default entry limit");
    defaults.clear();
    for(uint8_t i=1;i<=8;++i) {
      auto item=test_value(defaults.make_host(key(i),{32,32},std::vector<float>(1024*2048,float(i))));
      test_ok(defaults.publish({item}));
    }
    test_require(defaults.stats().resident_entries==7 && defaults.stats().resident_bytes<=size_t(64u<<20) && !defaults.lookup(*key(1)),"64 MiB includes compressed keys");
  }
  std::shared_ptr<const ProjectionMemory> after_shutdown;
  ProjectionLease survivor;
  {
    auto temporary=test_value(ProjectionCache::create(nullptr)); after_shutdown=temporary.memory();
    survivor=test_value(temporary.make_host(key(20),{1,1},rows(20))); test_ok(temporary.publish({survivor}));
  }
  test_require(after_shutdown->live_bytes()==entry && survivor.host_rows()[0]==20,"cache destruction preserves queued lease");
  survivor={}; test_require(after_shutdown->live_bytes()==0,"post-shutdown final release");
}
