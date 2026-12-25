#include "ze/context.hpp"
#include <algorithm>
#include <atomic>
#include <cstdio>
#include <cstdlib>

namespace zero {
namespace {
std::atomic<bool> device_lost=false;
}

bool ze_lost() noexcept { return device_lost; }

Status ze_usable() {
  if (!ze_lost()) return {};
  return failure("the GPU was reset after a fault or a hang (see `journalctl -k`); start zero again",
                 ErrorCode::level_zero,static_cast<int32_t>(ZE_RESULT_ERROR_DEVICE_LOST));
}

Status ze_check(ze_result_t result, std::string_view what) {
  if (result==ZE_RESULT_SUCCESS) return {};
  if (result==ZE_RESULT_ERROR_DEVICE_LOST) {
    device_lost=true;
    return ze_usable();
  }
  char code[16];
  std::snprintf(code,sizeof code,"0x%x",static_cast<unsigned>(result));
  return failure(std::string(what)+" failed with "+code,ErrorCode::level_zero,static_cast<int32_t>(result));
}

namespace {
// The kernels are native Xe binaries written for Arc 140T, so that is the device, wherever it is listed.
constexpr uint32_t kArc140T=0x7d51;  // PCI device ID

Status find_device(ze_driver_handle_t& driver, ze_device_handle_t& device) {
  uint32_t count=0;
  ZERO_CHECK(ze_check(zeDriverGet(&count,nullptr),"zeDriverGet"));
  std::vector<ze_driver_handle_t> drivers(count);
  ZERO_CHECK(ze_check(zeDriverGet(&count,drivers.data()),"zeDriverGet"));
  for (const auto candidate:drivers) {
    uint32_t found=0;
    ZERO_CHECK(ze_check(zeDeviceGet(candidate,&found,nullptr),"zeDeviceGet"));
    std::vector<ze_device_handle_t> devices(found);
    ZERO_CHECK(ze_check(zeDeviceGet(candidate,&found,devices.data()),"zeDeviceGet"));
    for (const auto each:devices) {
      ze_device_properties_t properties{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES};
      ZERO_CHECK(ze_check(zeDeviceGetProperties(each,&properties),"zeDeviceGetProperties"));
      if (properties.deviceId!=kArc140T) continue;
      driver=candidate;
      device=each;
      return {};
    }
  }
  return failure("no Arc 140T (device ID 0x7d51) among the Level Zero GPUs",ErrorCode::unsupported);
}
}

Result<std::unique_ptr<ZeContext>> ZeContext::create(bool query_metrics) {
  std::unique_ptr<ZeContext> self(new ZeContext);
  ZERO_CHECK(ze_check(zeInit(ZE_INIT_FLAG_GPU_ONLY),"zeInit"));
  ZERO_CHECK(find_device(self->driver_,self->device_));

  ze_device_properties_t properties{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES_1_2};
  ZERO_CHECK(ze_check(zeDeviceGetProperties(self->device_,&properties),"zeDeviceGetProperties"));
  self->name_=properties.name;
  self->device_id_=properties.deviceId;
  self->simd_width_=properties.physicalEUSimdWidth;
  // With this structure type the driver reports the timer's cycles a second; the older type gives whole
  // nanoseconds a tick, which shortens every time by 0.16 % here (52 for 52.083).
  if (!properties.timerResolution) return failure("device reports no timer resolution",ErrorCode::unsupported);
  self->timer_resolution_ns_=1e9/double(properties.timerResolution);
  self->timestamp_bits_=properties.kernelTimestampValidBits;
  self->threads_.cores=properties.numSlices*properties.numSubslicesPerSlice;
  self->threads_.threads_per_core=properties.numEUsPerSubslice*properties.numThreadsPerEU;

  ze_device_compute_properties_t compute{ZE_STRUCTURE_TYPE_DEVICE_COMPUTE_PROPERTIES};
  ZERO_CHECK(ze_check(zeDeviceGetComputeProperties(self->device_,&compute),"zeDeviceGetComputeProperties"));
  self->max_workgroup_size_=compute.maxTotalGroupSize;
  self->slm_bytes_=compute.maxSharedLocalMemory;
  self->threads_.slm_bytes=compute.maxSharedLocalMemory;
  const uint32_t sizes=std::min<uint32_t>(compute.numSubGroupSizes,ZE_SUBGROUPSIZE_COUNT);
  self->subgroup_sizes_.assign(compute.subGroupSizes,compute.subGroupSizes+sizes);

  uint32_t groups=0;
  ZERO_CHECK(ze_check(zeDeviceGetCommandQueueGroupProperties(self->device_,&groups,nullptr),"zeDeviceGetCommandQueueGroupProperties"));
  std::vector<ze_command_queue_group_properties_t> queues(groups,{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_GROUP_PROPERTIES});
  ZERO_CHECK(ze_check(zeDeviceGetCommandQueueGroupProperties(self->device_,&groups,queues.data()),"zeDeviceGetCommandQueueGroupProperties"));
  bool found=false;
  for (uint32_t i=0;i<groups && !found;++i)
    if (queues[i].flags&ZE_COMMAND_QUEUE_GROUP_PROPERTY_FLAG_COMPUTE) { self->compute_ordinal_=i; found=true; }
  if (!found) return failure("device has no compute queue group",ErrorCode::unsupported);
  // A group that only copies is the copy engine; without one, the compute group copies.
  self->copy_ordinal_=self->compute_ordinal_;
  for (uint32_t i=0;i<groups;++i)
    if ((queues[i].flags&ZE_COMMAND_QUEUE_GROUP_PROPERTY_FLAG_COPY) &&
        !(queues[i].flags&ZE_COMMAND_QUEUE_GROUP_PROPERTY_FLAG_COMPUTE)) { self->copy_ordinal_=i; break; }

  ze_context_desc_t description{ZE_STRUCTURE_TYPE_CONTEXT_DESC};
  ZERO_CHECK(ze_check(zeContextCreate(self->driver_,&description,&self->context_),"zeContextCreate"));
  ze_command_queue_desc_t queue{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue.ordinal=self->compute_ordinal_;
  queue.mode=ZE_COMMAND_QUEUE_MODE_SYNCHRONOUS;
  ZERO_CHECK(ze_check(zeCommandListCreateImmediate(self->context_,self->device_,&queue,&self->immediate_),"zeCommandListCreateImmediate"));
  const char* stream=std::getenv("ZERO_ZE_METRIC_STREAM");
  // Streaming observes the ordinary lists; per-dispatch event queries must not activate a competing group.
  if (const char* asked=std::getenv("ZET_ENABLE_METRICS");
      query_metrics && !(stream && *stream) && asked && std::string_view(asked)=="1") {
    auto metrics=ZeMetrics::create(self->context_,self->device_);
    self->metrics_note_=metrics ? "counters: ComputeBasic, around the dispatches that run alone"
        : "no counters: "+metrics.error().message;
    if (metrics) self->metrics_=std::move(*metrics);
  }
  return self;
}

Status ZeContext::fill_zero(void* destination, size_t bytes) {
  if (!bytes) return {};
  ZERO_CHECK(ze_usable());
  const std::lock_guard lock(immediate_mutex_);
  const uint8_t zero=0;
  return ze_check(zeCommandListAppendMemoryFill(immediate_,destination,&zero,1,bytes,nullptr,0,nullptr),"zeCommandListAppendMemoryFill");
}

Status ZeContext::copy(void* destination, const void* source, size_t bytes) {
  if (!bytes) return {};
  ZERO_CHECK(ze_usable());
  const std::lock_guard lock(immediate_mutex_);
  return ze_check(zeCommandListAppendMemoryCopy(immediate_,destination,source,bytes,nullptr,0,nullptr),"zeCommandListAppendMemoryCopy");
}

Result<ze_command_list_handle_t> ZeContext::beside() {
  if (beside_) return beside_;
  ze_command_queue_desc_t queue{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_DESC};
  queue.ordinal=copy_ordinal_;
  queue.mode=ZE_COMMAND_QUEUE_MODE_SYNCHRONOUS;
  ZERO_CHECK(ze_check(zeCommandListCreateImmediate(context_,device_,&queue,&beside_),"zeCommandListCreateImmediate"));
  return beside_;
}

Status ZeContext::copy_beside(void* destination, const void* source, size_t bytes) {
  if (!bytes) return {};
  ZERO_CHECK(ze_usable());
  const std::lock_guard lock(beside_mutex_);
  ZERO_ASSIGN(list,beside());
  return ze_check(zeCommandListAppendMemoryCopy(list,destination,source,bytes,nullptr,0,nullptr),"zeCommandListAppendMemoryCopy");
}

Status ZeContext::fill_zero_beside(void* destination, size_t bytes) {
  if (!bytes) return {};
  ZERO_CHECK(ze_usable());
  const std::lock_guard lock(beside_mutex_);
  ZERO_ASSIGN(list,beside());
  const uint8_t zero=0;
  return ze_check(zeCommandListAppendMemoryFill(list,destination,&zero,1,bytes,nullptr,0,nullptr),"zeCommandListAppendMemoryFill");
}

Status ZeContext::copy_rows(void* dst, size_t dst_pitch, const void* src, size_t src_pitch,
                            size_t row_bytes, uint32_t rows) {
  if (!row_bytes || !rows) return {};
  ZERO_CHECK(ze_usable());
  if (!dst || !src || dst_pitch < row_bytes || src_pitch < row_bytes ||
      dst_pitch > UINT32_MAX || src_pitch > UINT32_MAX)
    return failure("invalid pitched copy dimensions",ErrorCode::validation);
  const ze_copy_region_t region{0,0,0,uint32_t(row_bytes),rows,0};
  const std::lock_guard lock(immediate_mutex_);
  return ze_check(zeCommandListAppendMemoryCopyRegion(immediate_,dst,&region,uint32_t(dst_pitch),0,
                  src,&region,uint32_t(src_pitch),0,nullptr,0,nullptr),"zeCommandListAppendMemoryCopyRegion");
}

ZeContext::~ZeContext() {
  metrics_.reset();  // deactivates its group on the context
  if (immediate_) ze_release(zeCommandListDestroy,immediate_);
  if (beside_) ze_release(zeCommandListDestroy,beside_);
  if (context_) ze_release(zeContextDestroy,context_);
}
}
