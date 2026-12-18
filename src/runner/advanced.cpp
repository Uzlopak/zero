#include "runner/advanced.hpp"
#include "core/advanced.hpp"

#include <algorithm>
#include <bit>
#include <cmath>

namespace zero {
namespace {
constexpr size_t inline_tokens=1024,control_bytes=5*8;
// The two extra dispatches after slots 0 and 2 cover all adjacent pairs.
// Each has its own (k, log(min_p)) words in the cached command list.
constexpr uint32_t first_pair=13,settings_words=first_pair+4;
uint32_t bits(float value) {return std::bit_cast<uint32_t>(value);}
uint64_t address(const ZeBuffer& buffer) {return uint64_t(reinterpret_cast<uintptr_t>(buffer.mapped()));}
}

Result<std::unique_ptr<Qwen4Advanced>> Qwen4Advanced::create(ZeContext& ctx,const std::string& directory,
    uint32_t vocab,const ZeBuffer& metadata,const ZeBuffer& bytes) {
  if (!vocab || vocab>INT32_MAX || metadata.size()<size_t(vocab)*12 || !bytes.size())
    return failure("invalid advanced sampler vocabulary");
  const auto load=[&](const char* name)->Result<Qwen4ZeKernel> {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(ctx,directory,name));
    const auto& info=kernel.kernel.info();
    if (info.subgroup_size!=8 || info.registers!=128 || info.spill_bytes || info.private_bytes)
      return failure("advanced sampler needs SIMD8, 128 registers and zero spills",ErrorCode::validation);
    return kernel;
  };
  ZERO_ASSIGN(dry,load("advanced_dry"));
  ZERO_ASSIGN(compact_kernel,load("sampler_compact"));
  ZERO_ASSIGN(typical_kernel,load("typical_probe"));
  auto obj=std::unique_ptr<Qwen4Advanced>(new Qwen4Advanced(ctx,vocab,metadata,bytes,
      std::move(dry),std::move(compact_kernel),std::move(typical_kernel)));
  // One partial maximum per block, a count and up to 256 IDs per row.
  ZERO_ASSIGN(candidates,ZeBuffer::create(ctx,8*(256+1+256)*4,ZeMemory::device));
  ZERO_ASSIGN(fallback,ZeBuffer::create(ctx,settings_words*4,ZeMemory::device));
  obj->candidates_=std::move(candidates);obj->fallback_=std::move(fallback);
  ZERO_ASSIGN(settings,ZeBuffer::create(ctx,settings_words*4,ZeMemory::device));
  ZERO_ASSIGN(control,ZeBuffer::create(ctx,control_bytes+inline_tokens*4));
  // Standalone typical sampling reuses the inactive DRY buffer for a
  // 256-word header and 128 partial histograms per row.
  ZERO_ASSIGN(lengths,ZeBuffer::create(ctx,size_t(std::max(vocab,129u*256))*8*4,ZeMemory::device));
  obj->settings_=std::move(settings);obj->control_=std::move(control);obj->lengths_=std::move(lengths);
  return obj;
}

Status Qwen4Advanced::configure(const SamplingFilters& filters) {
  const auto& a=filters.advanced;
  ZERO_CHECK(a.validate());
  if (!(filters.min_p>=0 && filters.min_p<=1)) return failure("invalid min_p");
  uint32_t order=0;
  constexpr std::array<std::string_view,5> names{"dry","top_k","min_p","typical_p","xtc"};
  for (size_t i=0;i<names.size();++i) {
    const auto id=std::ranges::find(names,a.samplers[i])-names.begin();
    order|=uint32_t(id)<<(4*i);
  }
  std::vector<uint32_t> patterns{uint32_t(a.dry_sequence_breakers.size())};
  for (const auto& pattern:a.dry_sequence_breakers) {
    patterns.push_back(uint32_t(pattern.size()));
    for (char c:pattern) patterns.push_back(static_cast<unsigned char>(c));
  }
  ZERO_ASSIGN(device,ZeBuffer::create(context_,patterns.size()*4,ZeMemory::device));
  ZERO_CHECK(context_.copy(device.mapped(),patterns.data(),device.size()));
  // Longer matches cannot alter the FP32 penalty once its magnitude saturates.
  const float base=float(a.dry_base);
  const double exponent=base==1 || !a.dry_enabled()?0:
      std::ceil((std::log(double(std::numeric_limits<float>::max()))-std::log(double(float(a.dry_multiplier))))/
        std::log(double(base)));
  const auto limit=uint32_t(std::min(double(UINT32_MAX),double(a.dry_allowed_length)+exponent));
  std::array<uint32_t,settings_words> settings{filters.top_k,bits(filters.min_p?float(std::log(filters.min_p)):-INFINITY),
      bits(float(a.typical_p)),bits(float(a.xtc_threshold)),uint32_t(std::ceil(a.xtc_probability*16777216.0)),
      bits(a.dry_enabled()?float(a.dry_multiplier):0.f),bits(base),uint32_t(a.dry_allowed_length),uint32_t(a.dry_penalty_last_n),
      uint32_t(a.seed)*0x9e3779b9u,uint32_t(a.seed>>32)*0x85ebca6bu,order,limit,0,bits(-INFINITY),0,bits(-INFINITY)};
  // Both operations keep the maximum. With no intervening filter their
  // intersection is independent of order, including ties at the kth score.
  const auto k=std::ranges::find(a.samplers,"top_k")-a.samplers.begin();
  const auto p=std::ranges::find(a.samplers,"min_p")-a.samplers.begin();
  if (filters.top_k && std::abs(k-p)==1) {
    const auto offset=first_pair+(std::min(k,p)<2?0u:2u);
    std::swap(settings[0],settings[offset]);
    std::swap(settings[1],settings[offset+1]);
  }
  ZERO_CHECK(context_.copy(settings_.mapped(),settings.data(),sizeof settings));
  // The compact kernel fuses DRY, top-k, min-p, typical and XTC in this order.
  compact_=order==0x43210 && filters.top_k && filters.min_p>0;
  dense_typical_=!filters.top_k && filters.min_p==0 && !a.dry_enabled() &&
      a.xtc_probability==0 && float(a.typical_p)<1.f;
  patterns_=std::move(device);
  control_.data<uint64_t>()[2]=address(patterns_);
  window_=a.dry_enabled()?uint32_t(a.dry_penalty_last_n):0;
  return {};
}

Status Qwen4Advanced::update(std::span<const uint32_t> tokens,uint32_t rows) {
  if (!rows || rows>8 || rows>tokens.size() || tokens.size()>INT32_MAX) return failure("invalid advanced sampling history");
  // Include enough preceding IDs for the earliest verification row. Copying
  // the current window also replaces any rejected or rewound proposal IDs.
  const size_t count=window_?std::min(tokens.size(),size_t(window_)+rows-1):0;
  if (count>breaks_.size()) {
    ZERO_ASSIGN(breaks,ZeBuffer::create(context_,std::bit_ceil(count),ZeMemory::device));
    breaks_=std::move(breaks);
  }
  auto* p=control_.data<uint64_t>();
  // Small windows travel in the directly bound control allocation. A separate
  // shared pointer reached only indirectly need not be resident on the GPU.
  if (count<=inline_tokens) {
    std::ranges::copy(tokens.last(count),control_.data<uint32_t>()+control_bytes/4);
    p[0]=address(control_)+control_bytes;
  } else {
    if (count>history_.size()/4) {
      ZERO_ASSIGN(history,ZeBuffer::create(context_,std::bit_ceil(count)*4,ZeMemory::device));
      history_=std::move(history);
    }
    ZERO_CHECK(context_.copy(history_.mapped(),tokens.last(count).data(),count*4));
    p[0]=address(history_);
  }
  p[1]=address(breaks_);p[3]=count;p[4]=tokens.size();
  return {};
}

Status Qwen4Advanced::record(ZeBatch& batch,const ZeKernel& chain,const ZeKernel& shortlist,
                              const ZeBuffer& logits,uint32_t rows) {
  if (!rows || rows>8 || logits.size()<size_t(vocab_)*rows*4) return failure("invalid advanced filter dimensions");
  const auto u=ZeArg::u32;
  if (dense_typical_) {
    constexpr std::array<uint32_t,9> groups{256,1,128,1,128,1,128,1,1};
    for (uint32_t phase=0;phase<groups.size();++phase)
      ZERO_CHECK(batch.add("typical_probe",typical_kernel_.kernel,{groups[phase],rows,1},{256,1,1},
          {logits,settings_,lengths_,u(vocab_),u(phase)}));
    return {};
  }
  for (uint32_t phase=0;phase<2;++phase)
    ZERO_CHECK(batch.add(phase?"dry_match":"dry_breakers",dry_.kernel,{64,phase?rows:1,1},{128,1,1},
        {settings_,control_,metadata_,bytes_,lengths_,u(vocab_),u(rows),u(phase)}));
  if (compact_) {
    constexpr std::array names{"dry_max","min_p_gather","compact_select"};
    for (uint32_t phase=0;phase<names.size();++phase)
      ZERO_CHECK(batch.add(names[phase],compact_kernel_.kernel,{phase==2?1u:256u,rows,1},{256,1,1},
          {logits,settings_,control_,lengths_,candidates_,fallback_,u(vocab_),u(rows),u(phase)}));
    // The GPU disables these three stages only when every row fit.
    ZERO_CHECK(batch.add("sampler_shortlist",shortlist,{rows,1,1},{256,1,1},
        {logits,fallback_,lengths_,u(vocab_),u(first_pair)}));
    for (uint32_t slot:{3u,4u})
      ZERO_CHECK(batch.add("advanced_filter",chain,{rows,kSamplerBlocks,1},{256,1,1},
          {logits,fallback_,control_,lengths_,u(vocab_),u(rows),u(slot)}));
    return {};
  }
  for (uint32_t slot=0;slot<kBasicFilterSlot;++slot) {
    ZERO_CHECK(batch.add("advanced_filter",chain,{rows,kSamplerBlocks,1},{256,1,1},
       {logits,settings_,control_,lengths_,u(vocab_),u(rows),u(slot)}));
    if (slot==0 || slot==2)
      ZERO_CHECK(batch.add("sampler_shortlist",shortlist,{rows,1,1},{256,1,1},
          {logits,settings_,lengths_,u(vocab_),u(first_pair+slot)}));
  }
  return {};
}
}
