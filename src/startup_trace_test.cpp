#include "startup_trace.hpp"
#include "test_support.hpp"
#include <limits>

int main() {
  using namespace zero;
  StartupMetadata meta{"model<&\".gguf","revision","clean","test device",4096,7,9,64,8};
  StartupScope disabled("disabled");
  StartupTrace trace;
  StartupScope total("Startup");
  { StartupScope phase("Map file"); phase.add({.mapped_bytes=4096,.files=1}); }
  { StartupScope phase("Allocate"); phase.add({.buffer_bytes=3,.allocated_bytes=16,.allocations=1,
      .read_bytes=12,.preparation_dispatches=3,.preparation_submissions=1}); }
  { StartupScope phase("Allocate"); phase.add({.buffer_bytes=5,.allocated_bytes=16,.allocations=1}); }
  test_require(!trace.mermaid(meta),"exported an unfinished startup");
  {
    StartupTrace inner;
    StartupScope separate("separate recorder"); separate.finish();
    test_require(inner.entries().size()==1,"nested recorder leaked events");
  }
  total.finish(); total.finish();
  const auto& events=trace.entries();
  test_require(events.size()==3 && events[0].parent==StartupEntry::no_parent && events[1].parent==0,
      "startup hierarchy or nested recorder restoration changed");
  test_require(events[2].calls==2 && events[2].metrics.buffer_bytes==8 &&
      events[2].metrics.allocated_bytes==32 && events[2].metrics.allocations==2,"allocation aggregation lost bytes");
  test_require(events[0].inclusive_ms>=events[0].self_ms && events[0].self_ms>=0,"nested timing counted twice");
  const auto graph=test_value(trace.mermaid(meta));
  for(auto text:{"flowchart TD","mode=startup","inference_dispatches=0","cumulative_allocated_bytes=32",
                 "mapped_virtual_bytes=4096","model&lt;&amp;&quot;.gguf","calls=2","self_ms=",
                 "read_bytes=12","preparation_dispatches=3","preparation_submissions=1","expert_prefill=0"})
    test_require(graph.find(text)!=graph.npos,"startup export missing measured field or escaping");
  StartupTrace overflow;
  StartupScope large("overflow");
  large.add({.allocated_bytes=std::numeric_limits<uint64_t>::max()}); large.add({.allocated_bytes=1});
  large.finish();
  test_require(!overflow.mermaid(meta),"startup byte counter wrapped");
}
