#include "ze_context.hpp"
#include <cstdio>

namespace zero {
Status ze_check(ze_result_t result, std::string_view what) {
  if (result==ZE_RESULT_SUCCESS) return {};
  char code[16];
  std::snprintf(code,sizeof code,"0x%x",static_cast<unsigned>(result));
  return failure(std::string(what)+" failed with "+code,ErrorCode::level_zero,static_cast<int32_t>(result));
}

Result<std::unique_ptr<ZeContext>> ZeContext::create() {
  std::unique_ptr<ZeContext> self(new ZeContext);
  ZERO_CHECK(ze_check(zeInit(ZE_INIT_FLAG_GPU_ONLY),"zeInit"));
  uint32_t drivers=1;
  ZERO_CHECK(ze_check(zeDriverGet(&drivers,&self->driver_),"zeDriverGet"));
  if (!drivers) return failure("no Level Zero driver",ErrorCode::unsupported);
  uint32_t devices=1;
  ZERO_CHECK(ze_check(zeDeviceGet(self->driver_,&devices,&self->device_),"zeDeviceGet"));
  if (!devices) return failure("no Level Zero GPU device",ErrorCode::unsupported);

  ze_device_properties_t properties{ZE_STRUCTURE_TYPE_DEVICE_PROPERTIES};
  ZERO_CHECK(ze_check(zeDeviceGetProperties(self->device_,&properties),"zeDeviceGetProperties"));
  self->name_=properties.name;
  self->device_id_=properties.deviceId;
  self->simd_width_=properties.physicalEUSimdWidth;
  // With this structure type the driver reports the timer resolution in nanoseconds.
  self->timer_resolution_ns_=double(properties.timerResolution);
  self->timestamp_bits_=properties.kernelTimestampValidBits;

  ze_device_compute_properties_t compute{ZE_STRUCTURE_TYPE_DEVICE_COMPUTE_PROPERTIES};
  ZERO_CHECK(ze_check(zeDeviceGetComputeProperties(self->device_,&compute),"zeDeviceGetComputeProperties"));
  self->max_workgroup_size_=compute.maxTotalGroupSize;
  self->slm_bytes_=compute.maxSharedLocalMemory;
  self->subgroup_sizes_.assign(compute.subGroupSizes,compute.subGroupSizes+compute.numSubGroupSizes);

  uint32_t groups=0;
  ZERO_CHECK(ze_check(zeDeviceGetCommandQueueGroupProperties(self->device_,&groups,nullptr),"zeDeviceGetCommandQueueGroupProperties"));
  std::vector<ze_command_queue_group_properties_t> queues(groups,{ZE_STRUCTURE_TYPE_COMMAND_QUEUE_GROUP_PROPERTIES});
  ZERO_CHECK(ze_check(zeDeviceGetCommandQueueGroupProperties(self->device_,&groups,queues.data()),"zeDeviceGetCommandQueueGroupProperties"));
  bool found=false;
  for (uint32_t i=0;i<groups && !found;++i)
    if (queues[i].flags&ZE_COMMAND_QUEUE_GROUP_PROPERTY_FLAG_COMPUTE) { self->compute_ordinal_=i; found=true; }
  if (!found) return failure("device has no compute queue group",ErrorCode::unsupported);

  ze_context_desc_t description{ZE_STRUCTURE_TYPE_CONTEXT_DESC};
  ZERO_CHECK(ze_check(zeContextCreate(self->driver_,&description,&self->context_),"zeContextCreate"));
  return self;
}

ZeContext::~ZeContext() {
  if (context_) zeContextDestroy(context_);
}
}
