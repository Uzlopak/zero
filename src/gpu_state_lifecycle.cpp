#include "gpu_state_lifecycle.hpp"

namespace zero {
Result<std::unique_ptr<GpuStateLifecycle>> GpuStateLifecycle::create(
    VkDeviceContext& ctx, std::span<const GpuClearRange> ranges) {
  if (ranges.size()>UINT32_MAX-1) return failure("too many state ranges");
  const auto& limits=ctx.properties().limits;
  for (const auto& range:ranges) {
    if (!range.buffer || !range.buffer->handle() || !range.bytes || range.offset%4 || range.bytes%4 ||
        range.buffer->size()>limits.maxStorageBufferRange || range.offset>range.buffer->size() ||
        range.bytes>range.buffer->size()-range.offset || range.buffer->size()/4>UINT32_MAX)
      return failure("invalid GPU state range");
  }
  auto out=std::unique_ptr<GpuStateLifecycle>(new GpuStateLifecycle(limits.maxComputeWorkGroupCount[0]));
  out->ranges_.assign(ranges.begin(),ranges.end());
  ZERO_CHECK(out->initialize(ctx));
  return out;
}

Status GpuStateLifecycle::initialize(VkDeviceContext& ctx) {
  ZERO_ASSIGN(result,kernel_buffer(ctx,4)); result_=std::move(result);
  ZERO_ASSIGN(clear,KernelBatch::create(ctx,std::max(1u,uint32_t(ranges_.size()))));
  clear_.emplace(std::move(clear));
  ZERO_CHECK(record_clear(*clear_));
  if (!ranges_.empty()) ZERO_CHECK(clear_->prepare(0,true));
  // Even an empty bank has one dispatch, so its scan result is GPU initialized.
  ZERO_ASSIGN(scan,KernelBatch::create(ctx,uint32_t(ranges_.size())+1));
  scan_.emplace(std::move(scan));
  ZERO_CHECK(record_zero_check(*scan_,result_));
  ZERO_CHECK(scan_->prepare(0,true));
  return {};
}

std::array<uint32_t,3> GpuStateLifecycle::grid(uint64_t bytes) const {
  return {uint32_t(std::min<uint64_t>((bytes/4+127)/128,max_groups_)),1,1};
}

Status GpuStateLifecycle::record_clear(KernelBatch& batch) const {
  for (const auto& range:ranges_)
    ZERO_CHECK(batch.add("clear state","state_clear",{1,uint32_t(range.bytes/4),uint32_t(range.offset/4)+1,1,0},
        grid(range.bytes),{{0,*range.buffer,true}},range.bytes));
  return {};
}

Status GpuStateLifecycle::record_zero_check(KernelBatch& batch, const Buffer& result) const {
  if (!result.handle() || result.size()!=4) return failure("invalid GPU zero-check result");
  for (const auto& range:ranges_)
    if (range.buffer->handle()==result.handle()) return failure("state scan result aliases its input");
  ZERO_CHECK(batch.add("initialize zero-check","state_clear",{1,1,1,1,0},{1,1,1},{{0,result,true}}));
  for (const auto& range:ranges_)
    ZERO_CHECK(batch.add("scan state","state_zero_check",{1,uint32_t(range.bytes/4),uint32_t(range.offset/4)+1,1,0},
        grid(range.bytes),{{0,*range.buffer},{1,result,true}},range.bytes));
  return {};
}

Result<bool> GpuStateLifecycle::read_zero_result(const Buffer& result) {
  if (!result.handle() || !result.mapped() || result.size()!=4)
    return failure("invalid completed GPU zero-check result");
  const auto flag=*result.data<uint32_t>();
  if (flag>1) return failure("invalid GPU zero-check status",ErrorCode::validation);
  return flag==0;
}

Status GpuStateLifecycle::clear() {
  if (ranges_.empty()) return {};
  return clear_->run();
}
Result<bool> GpuStateLifecycle::zero() {
  ZERO_CHECK(scan_->run());
  return read_zero_result(result_);
}
}
