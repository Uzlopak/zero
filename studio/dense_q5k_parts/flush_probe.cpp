// What a studio time of dense_q5k_prefill includes besides the kernel: times one dispatch with its timestamp event
// signalled at host scope (as ZeBatch does for --profile and the studio, which writes the GPU's caches back) and at no
// scope (no write-back). The two alternate in one process. Buffers as in bench/m512-n8192.yaml.
//
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/dense_q5k_parts/flush_probe.cpp build/libzero_ze.a \
//       build/libzero_core.a build/librapidyaml.a -lze_loader -o build/probe-xmx/flush_probe
//   build/probe-xmx/flush_probe build/ze/dense_q5k_prefill.bin [tokens] [kernel name]
#include "ze/buffer.hpp"
#include "ze/context.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <charconv>
#include <cstdio>
#include <cstring>
#include <vector>

using namespace zero;

namespace {
bool fine(ze_result_t result, const char* call) {
  if (result==ZE_RESULT_SUCCESS) return true;
  std::fprintf(stderr,"%s failed: 0x%x\n",call,unsigned(result));
  return false;
}
#define CHECK(call) if (!fine(call,#call)) return 1
#define TAKE(name,value) auto name##_result=value; if (!name##_result) { std::fprintf(stderr,"%s\n",name##_result.error().message.c_str()); return 1; } auto& name=*name##_result
}

int main(int argc, char** argv) {
  if (argc<2) { std::fprintf(stderr,"usage: flush_probe KERNEL.bin [tokens] [kernel name]\n"); return 2; }
  uint32_t m=512;
  if (argc>2) std::from_chars(argv[2],argv[2]+std::strlen(argv[2]),m);
  const uint32_t k=2048, n=8192;
  if (m==0 || m>512) { std::fprintf(stderr,"tokens: 1..512\n"); return 2; }
  TAKE(ze,ZeContext::create(false));
  TAKE(module,ZeModule::load(*ze,argv[1]));
  TAKE(kernel,module.kernel(argc>3?argv[3]:"dense_q5k_prefill"));
  TAKE(x16,ZeBuffer::create(*ze,size_t(512)*k*2,ZeMemory::device));
  TAKE(x16lo,ZeBuffer::create(*ze,size_t(512)*k*2,ZeMemory::device));
  TAKE(weights,ZeBuffer::create(*ze,11534336,ZeMemory::device));
  TAKE(y,ZeBuffer::create(*ze,size_t(512)*n*4,ZeMemory::device));
  std::vector<uint16_t> ones(x16.size()/2,0x3c00);
  std::vector<uint8_t> pattern(weights.size(),0x55);
  if (auto s=ze->copy(x16.mapped(),ones.data(),x16.size()); !s) return 1;
  if (auto s=ze->copy(x16lo.mapped(),ones.data(),x16lo.size()); !s) return 1;
  if (auto s=ze->copy(weights.mapped(),pattern.data(),weights.size()); !s) return 1;

  CHECK(zeKernelSetGroupSize(kernel.handle(),128,1,1));
  void* buffers[]={x16.mapped(),x16lo.mapped(),weights.mapped(),y.mapped()};
  for (uint32_t i=0;i<4;++i) CHECK(zeKernelSetArgumentValue(kernel.handle(),i,sizeof(void*),&buffers[i]));
  const uint32_t values[]={m,k,n};
  for (uint32_t i=0;i<3;++i) CHECK(zeKernelSetArgumentValue(kernel.handle(),4+i,sizeof(uint32_t),&values[i]));

  const ze_device_handle_t device=ze->device();
  ze_event_pool_desc_t pool_desc{ZE_STRUCTURE_TYPE_EVENT_POOL_DESC};
  pool_desc.flags=ZE_EVENT_POOL_FLAG_HOST_VISIBLE|ZE_EVENT_POOL_FLAG_KERNEL_TIMESTAMP;
  pool_desc.count=2;
  ze_event_pool_handle_t pool{};
  CHECK(zeEventPoolCreate(ze->context(),&pool_desc,1,const_cast<ze_device_handle_t*>(&device),&pool));
  ze_command_queue_desc_t queue_desc{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue_desc.ordinal=ze->compute_ordinal();
  queue_desc.mode=ZE_COMMAND_QUEUE_MODE_ASYNCHRONOUS;
  ze_command_queue_handle_t queue{};
  CHECK(zeCommandQueueCreate(ze->context(),device,&queue_desc,&queue));

  const ze_group_count_t groups{(m+63)/64,(n+255)/256,1};
  ze_event_handle_t events[2]{};
  ze_command_list_handle_t lists[2]{};
  for (uint32_t i=0;i<2;++i) {
    ze_event_desc_t desc{ZE_STRUCTURE_TYPE_EVENT_DESC};
    desc.index=i;
    desc.signal=i==0?ZE_EVENT_SCOPE_FLAG_HOST:ze_event_scope_flags_t{0};
    CHECK(zeEventCreate(pool,&desc,&events[i]));
    ze_command_list_desc_t list_desc{ZE_STRUCTURE_TYPE_COMMAND_LIST_DESC};
    list_desc.commandQueueGroupOrdinal=ze->compute_ordinal();
    CHECK(zeCommandListCreate(ze->context(),device,&list_desc,&lists[i]));
    CHECK(zeCommandListAppendLaunchKernel(lists[i],kernel.handle(),&groups,events[i],0,nullptr));
    CHECK(zeCommandListAppendBarrier(lists[i],nullptr,0,nullptr));
    CHECK(zeCommandListClose(lists[i]));
  }

  std::vector<double> ms[2];
  const uint64_t mask=ze->timestamp_valid_bits()>=64?~uint64_t{0}:(uint64_t{1}<<ze->timestamp_valid_bits())-1;
  for (uint32_t round=0;round<60+4;++round)
    for (uint32_t turn=0;turn<2;++turn) {
      const uint32_t i=(round+turn)%2;
      CHECK(zeEventHostReset(events[i]));
      CHECK(zeCommandQueueExecuteCommandLists(queue,1,&lists[i],nullptr));
      CHECK(zeCommandQueueSynchronize(queue,UINT64_MAX));
      ze_kernel_timestamp_result_t stamps{};
      CHECK(zeEventQueryKernelTimestamp(events[i],&stamps));
      if (round<4) continue;  // warm-up
      ms[i].push_back(double((stamps.global.kernelEnd-stamps.global.kernelStart)&mask)*ze->timer_resolution_ns()/1e6);
    }
  const char* names[]={"host scope (as the studio)","no scope"};
  for (uint32_t i=0;i<2;++i) {
    std::sort(ms[i].begin(),ms[i].end());
    const size_t c=ms[i].size();
    std::printf("%-28s median %.3f ms  p10 %.3f  p90 %.3f\n",names[i],ms[i][c/2],ms[i][c/10],ms[i][c*9/10]);
  }
  for (uint32_t i=0;i<2;++i) { zeCommandListDestroy(lists[i]); zeEventDestroy(events[i]); }
  zeCommandQueueDestroy(queue);
  zeEventPoolDestroy(pool);
  return 0;
}
