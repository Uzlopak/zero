// The staging pipeline of the weight upload: the CPU writes a tensor into one host slot, repacked,
// while the GPU copies the other to device memory. Nothing is staged in pageable memory, whose first
// touch faults once per 4 KiB page.
#include "runner/weights.hpp"
#include "core/parallel.hpp"
#include "core/startup_trace.hpp"

#include <algorithm>
#include <optional>

namespace zero {
Result<const ZeBuffer*> Qwen4ZeWeights::upload(size_t bytes, size_t unit, const Fill& fill) {
  StartupScope uploading("Upload weights");
  uploading.add({.uploaded_bytes=bytes});
  if (!copier_.capacity()) { ZERO_ASSIGN(copier,ZeCopier::create(context_,staging_)); copier_=std::move(copier); }
  const size_t chunk=unit?copier_.capacity()/unit*unit:0;
  if (!chunk || bytes%unit) return failure("Qwen4: a tensor does not split into staging chunks",ErrorCode::unsupported);
  std::optional<StartupScope> phase;
  phase.emplace("Allocate weight memory");
  ZERO_ASSIGN(buffer,weights_.take(bytes));
  phase.reset();
  constexpr size_t per_thread=size_t(1)<<20;  // bytes below which another thread is not worth starting
  for (size_t at=0;at<bytes;at+=chunk) {
    const size_t count=std::min(chunk,bytes-at);
    phase.emplace("Wait for GPU copy");
    ZERO_ASSIGN(slot,copier_.acquire());
    phase.reset();
    phase.emplace("Read and repack");
    ZERO_CHECK(parallel_ranges(count/unit,per_thread/unit,[&](size_t first,size_t last) {
      return fill(at+first*unit,slot.subspan(first*unit,(last-first)*unit));
    }));
    phase.reset();
    ZERO_CHECK(copier_.submit(static_cast<char*>(buffer.mapped())+at,count));
  }
  total_+=bytes;
  buffer.mark_weights();
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Status Qwen4ZeWeights::finish() {
  StartupScope waiting("Finish weight uploads");
  reader_.reset();  // its buffers are not needed past the load
  return copier_.wait();
}
}
