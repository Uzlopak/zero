#include "runner/vision_upload.hpp"
#include "model/projector.hpp"
#include <algorithm>
#include <array>

namespace zero {
Status check_vision_device_buffer(ZeContext& ctx,const ZeBuffer& buffer) {
  if (buffer.allocation_context()!=ctx.context() || !buffer.mapped() ||
      uintptr_t(buffer.mapped())%sizeof(float) || buffer.size()%sizeof(float))
    return failure("invalid Qwen4 image row context or buffer");
  ze_memory_allocation_properties_t properties{};
  properties.stype=ZE_STRUCTURE_TYPE_MEMORY_ALLOCATION_PROPERTIES;
  ze_device_handle_t device{};
  ZERO_CHECK(ze_check(zeMemGetAllocProperties(ctx.context(),buffer.mapped(),&properties,&device),
                      "zeMemGetAllocProperties"));
  if (properties.type!=ZE_MEMORY_TYPE_DEVICE || device!=ctx.device())
    return failure("image rows are not device memory in the decoder context");
  void* base{};
  size_t size{};
  ZERO_CHECK(ze_check(zeMemGetAddressRange(ctx.context(),buffer.mapped(),&base,&size),"zeMemGetAddressRange"));
  const auto begin=uintptr_t(base), pointer=uintptr_t(buffer.mapped());
  if (pointer<begin || pointer-begin>size || buffer.size()>size-(pointer-begin))
    return failure("image row view exceeds its device allocation");
  return {};
}

Result<VisionUpload> plan_vision_upload(ZeContext& ctx,const VisionPrompt& input,size_t rows) {
  const auto& spans=input.identity.spans;
  if (!input.device || input.device->context.get()!=&ctx || !input.embeddings.empty() ||
      spans.empty() || spans.size()>max_images || spans.size()!=input.device->buffers.size() ||
      input.tokens.size()>input.positions.size())
    return failure("invalid device image ranges");
  VisionUpload plan;
  std::array<size_t,max_images> offsets{};
  size_t logical=0;
  constexpr size_t stride=vision_device_width*sizeof(float);
  for (size_t i=0;i<spans.size();++i) {
    const auto& b=input.device->buffers[i];
    const auto [start,width,height]=spans[i];
    const uint64_t count=uint64_t(width)*height;
    if (!b || !count || count>1024 || b->size()!=count*stride ||
        start>input.tokens.size() || count>input.tokens.size()-start)
      return failure("invalid projected image size or span");
    const auto found=std::ranges::find(plan.unique,b.get());
    const size_t index=size_t(found-plan.unique.begin());
    if (found==plan.unique.end()) {
      ZERO_CHECK(check_vision_device_buffer(ctx,*b));
      offsets[index]=plan.bytes/stride;
      plan.bytes+=b->size();
      plan.unique.push_back(b.get());
    } else if (plan.remapped.empty()) plan.remapped=input.positions;
    for (size_t j=0;j<count;++j) {
      if (input.positions[start+j].row!=++logical) return failure("invalid projected image order");
      if (!plan.remapped.empty()) plan.remapped[start+j].row=uint32_t(offsets[index]+j+1);
    }
  }
  if (logical!=rows) return failure("image row count mismatch");
  return plan;
}
}
