#include "ze/copy_batch.hpp"
#include "ze/buffer.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <stop_token>

namespace {
enum class Fault { none, append, submit, wait, cancel };
Fault fault{};
unsigned appends=0, submissions=0, waits=0;
std::stop_source cancellation;
}

// Inject submission and wait failures after forwarding real work to the GPU.
extern "C" {
extern decltype(zeCommandListAppendMemoryCopy) __real_zeCommandListAppendMemoryCopy;
ze_result_t ZE_APICALL __wrap_zeCommandListAppendMemoryCopy(ze_command_list_handle_t list,void* dst,
    const void* src,size_t n,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  ++appends;
  if(fault==Fault::append && appends==2) return ZE_RESULT_ERROR_UNKNOWN;
  return __real_zeCommandListAppendMemoryCopy(list,dst,src,n,signal,count,events);
}
extern decltype(zeCommandQueueExecuteCommandLists) __real_zeCommandQueueExecuteCommandLists;
ze_result_t ZE_APICALL __wrap_zeCommandQueueExecuteCommandLists(ze_command_queue_handle_t queue,
    uint32_t count,ze_command_list_handle_t* lists,ze_fence_handle_t fence) {
  ++submissions;
  auto result=__real_zeCommandQueueExecuteCommandLists(queue,count,lists,fence);
  if(fault==Fault::cancel) cancellation.request_stop();
  return fault==Fault::submit ? ZE_RESULT_ERROR_UNKNOWN : result;
}
extern decltype(zeCommandQueueSynchronize) __real_zeCommandQueueSynchronize;
ze_result_t ZE_APICALL __wrap_zeCommandQueueSynchronize(ze_command_queue_handle_t queue,uint64_t timeout) {
  if(++waits==1 && fault==Fault::wait) return ZE_RESULT_ERROR_UNKNOWN;
  return __real_zeCommandQueueSynchronize(queue,timeout);
}
}

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create());
  auto device=test_value(ZeBuffer::create(*ctx,128,ZeMemory::device));
  auto host=test_value(ZeBuffer::create(*ctx,128,ZeMemory::host));
  auto d=std::span(device.data<uint8_t>(),device.size());
  auto h=std::span(host.data<uint8_t>(),host.size());
  for(size_t i=0;i<64;++i) h[i]=uint8_t(i+1);
  // The second segment replaces the last byte of the first, like an MTP boundary.
  std::array copies{ZeCopyRegion{d,h,32},ZeCopyRegion{d.subspan(31),h.subspan(32),32,true},
                    ZeCopyRegion{d.subspan(64),d,63,true},ZeCopyRegion{h.subspan(64),d.subspan(64),63,true}};
  ZeCopyBatch batch;
  test_ok(batch.run(*ctx,{}));
  test_ok(batch.run(*ctx,std::array{ZeCopyRegion{}}));
  auto bad=copies;
  bad.back()={h,d.last(1),2};
  test_require(!batch.run(*ctx,bad),"out of range source accepted");
  bad.back()={h.last(1),d,2};
  test_require(!batch.run(*ctx,bad),"out of range destination accepted");
  bad.back()={d,d.subspan(1),4};
  test_require(!batch.run(*ctx,bad),"overlapping source and destination accepted");
  test_require(!appends && !submissions && !waits,"invalid or empty list touched the GPU");
  for(auto failure:{Fault::append,Fault::submit,Fault::wait,Fault::cancel}) {
    appends=submissions=waits=0;
    fault=failure;
    test_require(!batch.run(*ctx,copies,cancellation.get_token()),"failed transfer appeared complete");
    if(failure==Fault::append) test_require(!submissions && !waits,"submitted a partial list");
    else test_require(submissions==1 && waits==(failure==Fault::wait?2u:1u),"submitted work was not drained");
    fault=Fault::none;
    appends=submissions=waits=0;
    std::ranges::fill(h.subspan(64),uint8_t{0xff});
    ++h[0];
    test_ok(batch.run(*ctx,copies));
    test_require(appends==4 && submissions==1 && waits==1,"wrong transfer counts");
    for(size_t i=0;i<63;++i) test_require(h[64+i]==h[i+(i>=31)],"copy order or host reuse mismatch");
    test_require(h[127]==0xff,"copy overran its range");
  }
  submissions=0;
  test_require(!batch.run(*ctx,copies,cancellation.get_token()) && !submissions,"cancelled work submitted");
}
