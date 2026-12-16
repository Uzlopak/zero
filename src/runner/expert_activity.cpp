#include "runner/expert_activity.hpp"
#include <algorithm>
#include <bit>
#include <numeric>

namespace zero {
Result<std::shared_ptr<ExpertActivity>> ExpertActivity::create(uint32_t layers,uint32_t experts,uint32_t used) {
  if (!layers || layers>1024 || !used || used>16 || used>experts || experts>256)
    return failure("unsupported expert activity dimensions");
  return std::shared_ptr<ExpertActivity>(new ExpertActivity(layers,experts,used));
}

ExpertActivity::ExpertActivity(uint32_t layers,uint32_t experts,uint32_t used)
    :data_{layers,experts,used,{},{}} {
  for (auto* phase:{&data_.prefill,&data_.decode}) {
    phase->counts.resize(size_t(layers)*experts);
    phase->latest.resize(phase->counts.size());
  }
}

ExpertActivity::Snapshot ExpertActivity::snapshot() const {
  const std::lock_guard lock(mutex_);
  return data_;
}

// Batched prefill already computed the complete histogram in moe_group.
Status ExpertActivity::groups(std::span<const uint32_t> data,size_t stride,uint32_t rows) {
  const auto n=data_.experts;
  if (!rows || stride<n || data.size()/stride<data_.layers) return failure("invalid expert count buffer");
  for (size_t i=0;i<data_.layers;++i) {
    const auto counts=data.subspan(i*stride,n);
    if (std::accumulate(counts.begin(),counts.end(),uint64_t{0})!=uint64_t(rows)*data_.used ||
        std::ranges::any_of(counts,[rows](auto count){return count>rows;}))
      return failure("invalid expert counts",ErrorCode::validation);
  }
  const std::lock_guard lock(mutex_);
  auto& phase=data_.prefill;
  phase.rows+=rows;
  phase.latest_rows=rows;
  for (size_t i=0;i<data_.layers;++i) for (size_t e=0;e<n;++e) {
    const auto count=data[i*stride+e];
    phase.latest[i*n+e]=count;
    phase.counts[i*n+e]+=count;
  }
  return {};
}

// Scalar, prefix and verifier graphs produce k IDs followed by k weight words per row.
// Count every evaluated draft, even when it is later rejected.
Status ExpertActivity::routes(std::span<const uint32_t> data,size_t stride,uint32_t rows,uint32_t prompt_mask) {
  const auto k=data_.used;
  if (!rows || rows>8 || prompt_mask>>rows || stride<2*k*rows || data.size()/stride<data_.layers)
    return failure("invalid expert route buffer");
  for (size_t i=0;i<data_.layers;++i) for (uint32_t t=0;t<rows;++t)
    for (auto id:data.subspan(i*stride+t*2*k,k))
      if (id>=data_.experts) return failure("invalid routed expert",ErrorCode::validation);
  const std::lock_guard lock(mutex_);
  const auto begin=[](Phase& phase,uint32_t count) {
    if (!count) return;
    phase.rows+=count;
    phase.latest_rows=count;
    std::ranges::fill(phase.latest,0u);
  };
  const auto prompts=uint32_t(std::popcount(prompt_mask));
  begin(data_.prefill,prompts);
  begin(data_.decode,rows-prompts);
  for (uint32_t t=0;t<rows;++t) {
    auto& phase=(prompt_mask&(1u<<t))?data_.prefill:data_.decode;
    for (size_t i=0;i<data_.layers;++i) for (auto id:data.subspan(i*stride+t*2*k,k)) {
      ++phase.counts[i*data_.experts+id];
      ++phase.latest[i*data_.experts+id];
    }
  }
  return {};
}
}
