// Only the diagnostic executable links these wrappers. Count successful operations at the driver boundary.
#include "bench/agent_memory.hpp"
#include <level_zero/ze_api.h>

using namespace zero::agent;
extern "C" {
#define DRIVER_CALL(name) extern decltype(ze##name) __real_ze##name; ze_result_t ZE_APICALL __wrap_ze##name
DRIVER_CALL(MemAllocHost)(ze_context_handle_t c,const ze_host_mem_alloc_desc_t* h,size_t n,size_t a,void** p) {
  auto rc=__real_zeMemAllocHost(c,h,n,a,p);
  if(!rc) ledger().add(*p,n,Kind::host);
  return rc;
}
DRIVER_CALL(MemAllocDevice)(ze_context_handle_t c,const ze_device_mem_alloc_desc_t* d,size_t n,size_t a,
    ze_device_handle_t gpu,void** p) {
  auto rc=__real_zeMemAllocDevice(c,d,n,a,gpu,p);
  if(!rc) ledger().add(*p,n,Kind::device);
  return rc;
}
DRIVER_CALL(MemAllocShared)(ze_context_handle_t c,const ze_device_mem_alloc_desc_t* d,const ze_host_mem_alloc_desc_t* h,
    size_t n,size_t a,ze_device_handle_t gpu,void** p) {
  auto rc=__real_zeMemAllocShared(c,d,h,n,a,gpu,p);
  if(!rc) ledger().add(*p,n,Kind::host);
  return rc;
}
DRIVER_CALL(MemFree)(ze_context_handle_t c,void* p) {
  auto rc=__real_zeMemFree(c,p);
  if(!rc) ledger().remove(p);
  return rc;
}
DRIVER_CALL(VirtualMemReserve)(ze_context_handle_t c,const void* hint,size_t n,void** p) {
  auto rc=__real_zeVirtualMemReserve(c,hint,n,p);
  if(!rc) ledger().add(*p,n,Kind::reservation);
  return rc;
}
DRIVER_CALL(VirtualMemFree)(ze_context_handle_t c,const void* p,size_t n) {
  auto rc=__real_zeVirtualMemFree(c,p,n);
  if(!rc) ledger().remove(p);
  return rc;
}
DRIVER_CALL(VirtualMemMap)(ze_context_handle_t c,const void* p,size_t n,ze_physical_mem_handle_t h,
    size_t off,ze_memory_access_attribute_t access) {
  auto rc=__real_zeVirtualMemMap(c,p,n,h,off,access);
  if(!rc) ledger().map(p,n,uintptr_t(h));
  return rc;
}
DRIVER_CALL(VirtualMemUnmap)(ze_context_handle_t c,const void* p,size_t n) {
  auto rc=__real_zeVirtualMemUnmap(c,p,n);
  if(!rc) ledger().unmap(p);
  return rc;
}
DRIVER_CALL(CommandListAppendMemoryCopy)(ze_command_list_handle_t list,void* dst,const void* src,size_t n,
    ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  auto rc=__real_zeCommandListAppendMemoryCopy(list,dst,src,n,signal,count,events);
  if(!rc) ledger().copy(dst,src,n);
  return rc;
}
DRIVER_CALL(CommandListAppendMemoryFill)(ze_command_list_handle_t list,void* p,const void* pattern,size_t width,
    size_t n,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  auto rc=__real_zeCommandListAppendMemoryFill(list,p,pattern,width,n,signal,count,events);
  if(!rc) ledger().fill(n);
  return rc;
}
DRIVER_CALL(CommandQueueSynchronize)(ze_command_queue_handle_t queue,uint64_t timeout) {
  auto rc=__real_zeCommandQueueSynchronize(queue,timeout);
  if(!rc) ledger().wait();
  return rc;
}
#undef DRIVER_CALL
}
