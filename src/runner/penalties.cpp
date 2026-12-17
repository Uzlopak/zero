#include "runner/penalties.hpp"
#include <cstring>

namespace zero {
Result<std::unique_ptr<Qwen4Penalties>> Qwen4Penalties::create(ZeContext& context,const std::string& directory,
    uint32_t vocab,uint32_t positions,uint32_t max_rows) {
  if (!vocab || !positions || !max_rows || max_rows>8 || vocab>INT32_MAX)
    return failure("invalid penalty buffer dimensions");
  ZERO_ASSIGN(adjust,Qwen4ZeKernel::load(context,directory,"penalties"));
  ZERO_ASSIGN(greedy,Qwen4ZeKernel::load(context,directory,"greedy"));
  auto p=std::unique_ptr<Qwen4Penalties>(new Qwen4Penalties(context,vocab,std::move(adjust),std::move(greedy)));
  ZERO_ASSIGN(history,ZeBuffer::create(context,size_t(positions)*4,ZeMemory::shared));
  ZERO_ASSIGN(params,ZeBuffer::create(context,5*4));
  const size_t bytes=size_t(max_rows)*vocab*4;
  ZERO_ASSIGN(counts,ZeBuffer::create(context,bytes,ZeMemory::device));
  ZERO_ASSIGN(original,ZeBuffer::create(context,bytes,ZeMemory::device));
  p->history_=std::move(history);
  p->params_=std::move(params);
  p->counts_=std::move(counts);
  p->original_=std::move(original);
  return p;
}

Status Qwen4Penalties::update(std::span<const uint32_t> tokens,uint32_t rows,PenaltyParams p) {
  if (!p.enabled() || !rows || rows>tokens.size() || tokens.size()>history_.size()/4 ||
      mirrored_>tokens.size() || rows>counts_.size()/(size_t(vocab_)*4))
    return failure("invalid penalty history");
  // All inputs were validated at admission. A verifier appends tentative IDs
  // and rewinds this cursor to the accepted prefix before the next upload.
  const auto added=tokens.subspan(mirrored_);
  // The host appends IDs before each synchronous selection. Write the shared suffix directly
  // to avoid a separate blocking Level Zero copy for a handful of tokens.
  if (!added.empty()) std::memcpy(history_.data<uint32_t>()+mirrored_,added.data(),added.size_bytes());
  mirrored_=tokens.size();
  auto* words=params_.data<uint32_t>();
  words[0]=uint32_t(mirrored_);
  words[1]=uint32_t(p.repeat_last_n);  // -1 becomes the unbounded window
  words[2]=std::bit_cast<uint32_t>(p.repeat_penalty);
  words[3]=std::bit_cast<uint32_t>(p.presence_penalty);
  words[4]=std::bit_cast<uint32_t>(p.frequency_penalty);
  return {};
}

Status Qwen4Penalties::prepare(std::optional<ZeBatch>& slot,const ZeBuffer& logits,const ZeBuffer& partials,
                              const ZeBuffer& picks,uint32_t rows) {
  if (slot) return {};
  const uint32_t tiles=(vocab_+1023)/1024;
  if (!rows || rows>counts_.size()/(size_t(vocab_)*4) || logits.size()<size_t(rows)*vocab_*4 ||
      partials.size()<size_t(rows)*tiles*8 || picks.size()<size_t(rows)*64)
    return failure("invalid penalty selection buffers");
  ZERO_ASSIGN(batch,ZeBatch::create(context_,5));
  batch.set_section("penalties");
  const auto u=ZeArg::u32;
  const char* names[]{"penalty_clear","penalty_count","penalty_adjust"};
  for (uint32_t mode=0;mode<3;++mode)
    ZERO_CHECK(batch.add(names[mode],adjust_.kernel,{mode==1?16u:(vocab_+127)/128,rows,1},{128,1,1},
        {history_,params_,counts_,logits,original_,u(vocab_),u(mode)}));
  // The head reduced the unadjusted projection. Refresh both the winner and
  // its score before either greedy readback or the sampler's first pass.
  for (uint32_t pass=0;pass<2;++pass)
    ZERO_CHECK(batch.add("greedy",greedy_.kernel,{pass?1:tiles,rows,1},{128,1,1},
        {logits,partials,picks,u(vocab_),u(pass),u(tiles)}));
  ZERO_CHECK(batch.prepare());
  slot.emplace(std::move(batch));
  return {};
}
}
