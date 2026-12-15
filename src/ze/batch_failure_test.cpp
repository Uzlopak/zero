// Inject driver failures into the production recorder/executor; no fake GPU implementation.
#include "ze/batch.hpp"
#include "core/test_support.hpp"
#include <array>
#include <cstring>
using namespace zero;
namespace {
enum class Fault {none,indirect,barrier,synchronize,timestamp};
Fault fault=Fault::none;int countdown=0;
bool fail(Fault kind) {
  if(fault!=kind || countdown--!=0)return false;
  fault=Fault::none;return true;
}
}
extern "C" ze_result_t ZE_APICALL __real_zeCommandListAppendLaunchKernelIndirect(ze_command_list_handle_t,ze_kernel_handle_t,const ze_group_count_t*,ze_event_handle_t,uint32_t,ze_event_handle_t*);
extern "C" ze_result_t ZE_APICALL __wrap_zeCommandListAppendLaunchKernelIndirect(ze_command_list_handle_t l,ze_kernel_handle_t k,const ze_group_count_t* g,ze_event_handle_t e,uint32_t n,ze_event_handle_t* w) {
  return fail(Fault::indirect)?ZE_RESULT_ERROR_UNKNOWN:__real_zeCommandListAppendLaunchKernelIndirect(l,k,g,e,n,w);
}
extern "C" ze_result_t ZE_APICALL __real_zeCommandListAppendBarrier(ze_command_list_handle_t,ze_event_handle_t,uint32_t,ze_event_handle_t*);
extern "C" ze_result_t ZE_APICALL __wrap_zeCommandListAppendBarrier(ze_command_list_handle_t l,ze_event_handle_t e,uint32_t n,ze_event_handle_t* w) {
  return fail(Fault::barrier)?ZE_RESULT_ERROR_UNKNOWN:__real_zeCommandListAppendBarrier(l,e,n,w);
}
extern "C" ze_result_t ZE_APICALL __real_zeCommandQueueSynchronize(ze_command_queue_handle_t,uint64_t);
extern "C" ze_result_t ZE_APICALL __wrap_zeCommandQueueSynchronize(ze_command_queue_handle_t q,uint64_t timeout) {
  return fail(Fault::synchronize)?ZE_RESULT_ERROR_UNKNOWN:__real_zeCommandQueueSynchronize(q,timeout);
}
extern "C" ze_result_t ZE_APICALL __real_zeEventQueryKernelTimestamp(ze_event_handle_t,ze_kernel_timestamp_result_t*);
extern "C" ze_result_t ZE_APICALL __wrap_zeEventQueryKernelTimestamp(ze_event_handle_t e,ze_kernel_timestamp_result_t* t) {
  return fail(Fault::timestamp)?ZE_RESULT_ERROR_UNKNOWN:__real_zeEventQueryKernelTimestamp(e,t);
}
namespace {
constexpr std::array<uint32_t,3> grid{1,1,1},group{8,1,1};
void record(ZeContext& ctx,const ZeKernel& add,const ZeBuffer& data) {
  for(Fault kind:{Fault::indirect,Fault::barrier})for(int at:{0,1}) {
    auto gate=test_value(ZeGate::create(ctx,false,1));
    auto batch=test_value(ZeBatch::create(ctx,1));batch.set_gate(&gate);
    fault=kind;countdown=at;
    const auto rejected=batch.add("fails",add,grid,group,{data,data,data});
    test_require(!rejected&&rejected.error().code==ErrorCode::level_zero&&fault==Fault::none,"recording fault was not reached");
    test_require(gate.used==0&&batch.size()==0&&!batch.prepare(),"failed recording consumed an external gate slot");
    const std::array<uint32_t,4> zero{};
    test_require(std::memcmp(gate.args.mapped(),zero.data(),sizeof(zero))==0&&
        std::memcmp(gate.grids.mapped(),zero.data(),sizeof(zero))==0,"failed recording changed the external gate's grids");
    auto healthy=test_value(ZeBatch::create(ctx,1));healthy.set_gate(&gate);
    test_ok(healthy.add("reused",add,grid,group,{data,data,data}));test_ok(healthy.prepare());test_ok(healthy.run());
    test_require(gate.used==1,"gate could not be reused after a recorder failure");
  }
}
void execute(ZeContext& ctx,const ZeKernel& add,const ZeBuffer& data) {
  auto batch=test_value(ZeBatch::create(ctx,1));test_ok(batch.add("run",add,grid,group,{data,data,data}));test_ok(batch.prepare());
  test_ok(batch.start(true));fault=Fault::synchronize;countdown=0;
  test_require(!batch.finish()&&!batch.start()&&!batch.timings(),"failed synchronization lost the pending execution state");
  test_ok(batch.finish());test_ok(batch.run());
  {
    DispatchTrace trace;test_ok(batch.start(true));fault=Fault::timestamp;countdown=0;
    test_require(!batch.finish()&&fault==Fault::none&&!batch.timings()&&!batch.finish(),"trace read failure left stale profiling state");
    test_ok(batch.run(true));test_require(trace.mermaid("recovered",1,0).contains("run"),"trace failed to recover after a timestamp error");
  }
  std::array batches{test_value(ZeBatch::create(ctx,1)),test_value(ZeBatch::create(ctx,1))};
  for(auto& b:batches){test_ok(b.add("group",add,grid,group,{data,data,data}));test_ok(b.prepare());}
  fault=Fault::synchronize;countdown=0;
  test_require(!ZeBatch::run_all(batches),"group synchronization fault was ignored");
  for(auto& b:batches){test_require(!b.start(),"pending grouped list could be resubmitted");test_ok(b.finish());}
  test_ok(ZeBatch::run_all(batches));
  // The pending group's queue must outlive its original batch when another member still owns submitted work.
  fault=Fault::synchronize;countdown=0;test_require(!ZeBatch::run_all(batches),"second group synchronization fault was ignored");
  batches[0]=test_value(ZeBatch::create(ctx,1));test_ok(batches[1].finish());
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: ze_batch_failure_test add.bin");
  auto ctx=test_value(ZeContext::create());auto module=test_value(ZeModule::load(*ctx,argv[1]));auto add=test_value(module.kernel("add"));
  auto data=test_value(ZeBuffer::create(*ctx,32));record(*ctx,add,data);execute(*ctx,add,data);
}
