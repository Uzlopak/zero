// Hardware counters around a batch's dispatches. argv[1] is shaders/common/add, assembled. Skips (77) where the
// Metrics Library cannot make queries.
#include "ze/batch.hpp"
#include "ze/metrics.hpp"
#include "core/dispatch_trace.hpp"
#include "core/test_support.hpp"

#include <cstdlib>
#include <iostream>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: ze_metrics_test add.bin");
  setenv("ZET_ENABLE_METRICS","1",1);
  auto ctx=test_value(ZeContext::create());
  if (!ctx->metrics()) {
    test_require(!ctx->metrics_note().empty(),"counters that were asked for and are off need a reason");
    std::cout<<ctx->metrics_note()<<'\n';
    return 77;
  }
  auto module=test_value(ZeModule::load(*ctx,argv[1]));
  auto add=test_value(module.kernel("add"));
  constexpr size_t bytes=size_t(256)<<20;
  auto a=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device)), b=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device)),
       c=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
  const std::array<uint32_t,3> grid{uint32_t(bytes/4/8),1,1}, group{8,1,1};
  auto gate=test_value(ZeGate::create(*ctx,false,1));
  auto batch=test_value(ZeBatch::create(*ctx,4));
  test_ok(batch.add("alone",add,grid,group,{a,b,c}));
  test_ok(batch.add("first",add,grid,group,{a,b,c},false));
  test_ok(batch.add("second",add,grid,group,{a,b,c}));
  batch.set_gate(&gate);
  test_ok(batch.add("skipped counters",add,grid,group,{a,b,c}));
  batch.set_gate(nullptr);test_ok(gate.close());
  test_ok(batch.prepare());
  DispatchTrace trace;
  for (int round=0;round<2;++round) test_ok(batch.run(true));  // a query is reset and used again
  const auto graph=trace.mermaid("test",1,0.0);
  // a and b are read once, c written once; the two that overlap are not counted.
  test_require(graph.find("rd=536.9MB wr=268.")!=std::string::npos,graph);
  test_require(graph.find("no counters: runs beside others")!=std::string::npos,graph);
  test_require(graph.find("compute=")==graph.rfind("compute="),graph);
}
