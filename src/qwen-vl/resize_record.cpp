#include "qwen-vl/resize_record.hpp"
#include "qwen-vl/resize.hpp"
#include "qwen-vl/resize_gpu.hpp"

namespace zero::vl {
namespace {
Status reserve(ZeContext& ctx, ZeBuffer& buffer, size_t bytes, ZeMemory memory) {
  if (buffer.size() >= bytes && buffer.allocation_context() == ctx.context()) return {};
  buffer = {};
  ZERO_ASSIGN(allocation, ZeBuffer::create(ctx, bytes, memory));
  buffer = std::move(allocation);
  return {};
}
}

Status ResizeRecording::record(ZeContext& ctx, const ZeKernel& kernel, ResizeShape s,
                               const ZeBuffer& input, const ZeBuffer& output, const ZeKernel* resize_patch) {
  reset();
  if (resize_patch && resize_patch->info().name != "vl_resize_patch")
    return failure("unexpected packed resize kernel");
  ZERO_ASSIGN(mode, select_resize(s));
  if (mode == ResizePlacement::direct) return failure("packed identity requires only a copy");
  const bool vertical = s.source_height != s.target_height;
  const bool horizontal = s.source_width != s.target_width || !vertical;
  if (horizontal && vertical)
    ZERO_CHECK(reserve(ctx, temp_, size_t(s.target_width)*s.source_height*3, ZeMemory::device_unfilled));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, uint32_t(horizontal) + uint32_t(vertical)));
  batch.set_section("vision.resize");
  auto axis = [&](bool y, ZeBuffer& plan, const ZeBuffer& src, const ZeBuffer& dst) -> Status {
    const auto source = y ? s.source_height : s.source_width;
    const auto target = y ? s.target_height : s.target_width;
    ZERO_ASSIGN(bytes, resize_plan_bytes(source, target));
    ZERO_CHECK(reserve(ctx, plan, bytes, ZeMemory::host));
    const auto offset = size_t(target)*2*sizeof(int32_t);
    ResizeWorkspace ws;
    ZERO_CHECK(ws.bounds.borrow({plan.data<uint8_t>(), offset}));
    ZERO_CHECK(ws.weights.borrow({plan.data<uint8_t>() + offset, bytes-offset}));
    ZERO_ASSIGN(coeff, resize_coefficients(source, target, ws));
    ZERO_ASSIGN(bounds, ZeBuffer::view(plan, 0, offset));
    ZERO_ASSIGN(weights, ZeBuffer::view(plan, offset, bytes-offset));
    const bool packed = y && horizontal;
    const auto& pass = resize_patch && (y || !vertical) ? *resize_patch : kernel;
    return record_resize_pass(ctx, batch, pass, src, dst, bounds, weights,
        {y ? s.target_width : s.source_width, s.source_height, s.target_width,
         y ? s.target_height : s.source_height, packed ? s.target_width*3 : s.stride,
         packed ? 3 : s.channels, coeff.stride, y});
  };
  if (horizontal) ZERO_CHECK(axis(false, horizontal_, input, vertical ? temp_ : output));
  if (vertical) ZERO_CHECK(axis(true, vertical_, horizontal ? temp_ : input, output));
  ZERO_CHECK(batch.prepare());
  batch_.emplace(std::move(batch));
  shape_ = s;
  return {};
}

Status ResizeRecording::run() {
  if (!batch_) return failure("no live resize recording");
  auto status = batch_->run(DispatchTrace::current()!=nullptr);
  if (!status) reset();
  return status;
}
}
