#include "runner/group.hpp"
#include "model/ple_hash.hpp"
#include <algorithm>

namespace zero {
Result<bool> Qwen4Ze::prefill_pair(Qwen4Ze& peer,std::span<const uint32_t> left,std::span<const uint32_t> right) {
  if (this==&peer || !sequence_group() || sequence_group()!=peer.sequence_group() ||
      profiling_!=peer.profiling_ || c_.hidden!=2048 || c_.key_heads!=16 || c_.value_heads!=32) return false;
  auto& cache=group_->prompt;
  if (cache.first==&peer && cache.second==this) return peer.prefill_pair(*this,right,left);
  Qwen4Ze* slots[]={this,&peer};
  std::span<const uint32_t> ids[]={left,right};
  uint32_t widths[2],starts[2];
  Qwen4ZeWeights::StateWrite writes[2];
  for (unsigned i:{0u,1u}) {
    auto& s=*slots[i];
    if (!s.packed_trunk() || s.weights_->experts() || s.taps_ || s.dflash_ || s.options_.ngram ||
        s.bound_prefix_ || s.weights_->prefix() || (s.draft_block_ && !s.draft_cache_)) return false;
    const auto pos=s.tokens_.size();
    if (s.failed_ || ids[i].size()>s.positions_-pos ||
        std::ranges::any_of(ids[i],[&](uint32_t id){return id>=s.c_.vocab;}))
      return failure("invalid paired prompt state, token or position");
    widths[i]=Qwen4ZePrefill::pair_width(uint32_t(pos),ids[i].size(),s.qsa_blocks());
    if (!widths[i]) return false;
    starts[i]=uint32_t(pos);
    writes[i]={s.weights_.get(),s.draft_block_ && pos?pos-1:pos,pos+ids[i].size()};
  }
  const uint32_t total=widths[0]+widths[1];
  if (total>chunks_.front()->capacity() || qwen4_qsa_selects_at(starts[0],qsa_blocks())!=
      qwen4_qsa_selects_at(starts[1],peer.qsa_blocks())) return false;
  for (auto* s:slots) {
    ZERO_CHECK(s->ensure_private_layout());
    ZERO_CHECK(s->settle());
  }
  ZERO_CHECK(Qwen4ZeWeights::prepare_writes(writes));
  if (cache.first!=this || cache.second!=&peer || cache.split!=widths[0] || cache.graph->width!=total) {
    ZERO_ASSIGN(graph,Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
        total,chunks_.front().get(),true,nullptr,options_.qsa_pair,nullptr,false,{peer.weights_.get(),widths[0]}));
    Group::Prompt next{this,&peer,widths[0],std::move(graph),{}};
    for (unsigned i:{0u,1u}) if (auto& s=*slots[i]; s.draft_cache_) {
      const auto stride=c_.hidden*c_.hc_count;
      const size_t bytes=size_t(stride)*4;
      ZERO_ASSIGN(view,ZeBuffer::view(next.graph->residuals(),i*widths[0]*bytes,widths[i]*bytes));
      ZERO_ASSIGN(mtp,Qwen4ZeMtpPrefill::create(*context_,view,widths[i],stride,positions_,
          [&s](ZeBatch& batch,const ZeBuffer& input,const ZeBuffer& step,const ZeBuffer& residual,uint32_t n) {
            return s.draft_cache_->record(batch,input,step,residual,n);
          },c_.epsilon,c_.rope_base));
      next.mtp[i]=std::move(mtp);
    }
    cache=std::move(next);
  }
  const auto execute=[&]()->Status {
    auto& graph=*cache.graph;
    for (unsigned i:{0u,1u}) {
      auto& s=*slots[i];
      s.selected_=false;
      ZERO_CHECK(s.follow(ids[i].front(),starts[i]));
      s.tokens_.insert(s.tokens_.end(),ids[i].begin(),ids[i].end());
      std::vector<uint32_t> rows;
      ZERO_CHECK(qwen4_ple_rows(c_.ple,s.tokens_,starts[i],rows));
      const size_t heads=c_.ple.heads();
      for (uint32_t t=0;t<widths[i];++t)
        ZERO_CHECK(s.engram_.read(std::span(rows).subspan(t*heads,heads),graph.rows(i*widths[0]+t)));
    }
    ZERO_CHECK(graph.run(ids[0],starts[0],profiling_?&profile_:nullptr,{},ids[1],starts[1]));
    if (activity_) ZERO_CHECK(collect_prompt(graph));
    for (unsigned i:{0u,1u}) if (cache.mtp[i]) {
      auto& s=*slots[i];
      ZERO_CHECK(cache.mtp[i]->run(ids[i],starts[i],profiling_?&s.profile_:nullptr));
      s.draft_position_+=widths[i]-1;
      ZERO_CHECK(s.adopt(graph.residual(i*widths[0]+widths[i]-1)));
    }
    return {};
  };
  if (auto status=execute();!status) {
    failed_=peer.failed_=true;
    return std::unexpected(status.error());
  }
  return true;
}
}
