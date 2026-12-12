#include "qwen4/speculation/qwen4_ze_taps.hpp"

#include <algorithm>
#include <cstring>

namespace zero {
Result<Qwen4ZeTaps> Qwen4ZeTaps::create(ZeContext& context, const std::string& directory, Qwen4ZeWeights& weights,
                                        std::vector<uint32_t> targets, uint32_t layers, uint32_t rows, uint32_t width) {
  if (targets.empty() || !rows || width%128) return failure("Qwen4 taps: invalid shape");
  for (const uint32_t t:targets)
    if (t+1>=layers) return failure("Qwen4 taps: layer "+std::to_string(t)+" has no next layer to read it");
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,"tap_copy"));
  // A state buffer, so the prompt cache keeps the rows in use (Qwen4Ze::state_bytes).
  ZERO_ASSIGN(ring,weights.state("taps",size_t(rows)*targets.size()*width*4));
  return Qwen4ZeTaps(std::move(kernel),std::move(targets),ring,rows,width);
}

Status Qwen4ZeTaps::record(ZeBatch& batch, uint32_t layer, const ZeBuffer& mixed, const ZeBuffer& step, uint32_t m) const {
  const auto at=std::ranges::find_if(targets_,[&](uint32_t t) { return t+1==layer; });
  if (at==targets_.end()) return {};
  return batch.add("tap_copy",kernel_.kernel,{width_/128,m,1},{128,1,1},
      {mixed,*ring_,step,ZeArg::u32(width_),ZeArg::u32(rows_),ZeArg::u32(slots()),ZeArg::u32(uint32_t(at-targets_.begin()))});
}

Status Qwen4ZeTaps::read(ZeContext& context, uint32_t position, std::vector<float>& out) const {
  const size_t bytes=size_t(slots())*width_*4;
  ZERO_ASSIGN(staging,ZeBuffer::create(context,bytes));
  const auto* source=static_cast<const uint8_t*>(ring_->mapped())+size_t(position%rows_)*bytes;
  ZERO_CHECK(context.copy(staging.mapped(),source,bytes));
  out.assign(staging.data<float>(),staging.data<float>()+bytes/4);
  return {};
}
}
