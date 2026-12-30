#include "dflash2/ze_draft.hpp"

#include <algorithm>

namespace zero {
Status Dflash2ZeDraft::check(const Dflash2Config& c, const Qwen4Config& t, uint32_t slots, uint32_t width) {
  if (c.hidden!=t.hidden || c.vocab!=t.vocab || c.targets.size()!=slots || width!=c.hidden)
    return failure("DFlash2: the drafter does not fit the target (hidden, vocabulary or taps)");
  // dflash2_topk_ze and dflash2_select_ze fix both, and the mask's row is read from the target's table.
  if (c.top_k!=16 || c.rank!=256 || c.mask_id>=c.vocab) return failure("DFlash2: unsupported selector or mask token");
  return {};
}

Result<Dflash2ZeDraft> Dflash2ZeDraft::create(ZeContext& context, const std::string& kernels, const std::string& directory,
                                              Qwen4ZeWeights& target, const Qwen4Config& t, const Qwen4ZeTaps& taps) {
  ZERO_ASSIGN(model,Dflash2Model::open(directory));
  const auto& c=model.config();
  ZERO_CHECK(check(c,t,taps.slots(),taps.width()));
  ZERO_ASSIGN(weights,model.weights());
  ZERO_ASSIGN(books,model.codebooks());
  ZERO_ASSIGN(drafter,Dflash2Ze::create(context,kernels,weights,2048));
  ZERO_ASSIGN(embed_batch,ZeBatch::create(context,16));
  ZERO_ASSIGN(head_batch,ZeBatch::create(context,16));
  Dflash2ZeDraft d(std::move(drafter),taps,std::move(embed_batch),std::move(head_batch));
  const uint32_t rows=c.block-1, hidden=c.hidden, vocab=c.vocab, top=c.top_k, rank=c.rank;
  for (const char* name:{"embed_q5k","dense_q6k_m8","dflash2_topk_ze","dflash2_topk_merge_ze","dflash2_select_ze"}) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,kernels,name));
    d.drafter_.adopt(name,std::move(kernel));
  }
  ZERO_ASSIGN(words,ZeBuffer::create(context,16));
  ZERO_ASSIGN(picks,ZeBuffer::create(context,rows*4));
  ZERO_ASSIGN(confidence,ZeBuffer::create(context,rows*4));
  ZERO_ASSIGN(draws,ZeBuffer::create(context,rows*4));
  d.draws_=std::move(draws);
  std::fill_n(d.draws_.data<float>(),rows,-1.f);
  d.words_=std::move(words);
  d.picks_=std::move(picks);
  d.confidence_=std::move(confidence);
  d.words_.data<uint32_t>()[1]=c.mask_id;
  ZERO_ASSIGN(table,target.packed("token_embd.weight",GgufType::Q5_K,vocab,hidden));
  ZERO_ASSIGN(output,target.packed("output.weight",GgufType::Q6_K,vocab,hidden));
  const auto upload=[&](std::span<const uint16_t> values)->Result<const ZeBuffer*> {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,values.size()*2,ZeMemory::device));
    ZERO_CHECK(context.copy(buffer.mapped(),values.data(),values.size()*2));
    buffer.mark_weights();
    return d.drafter_.own(std::move(buffer));
  };
  ZERO_ASSIGN(predecessor,upload(books.predecessor));
  ZERO_ASSIGN(successor,upload(books.successor));
  ZERO_ASSIGN(gate_weights,d.drafter_.keep(weights.selector_gate,true));
  ZERO_ASSIGN(logits,d.drafter_.scratch(size_t(rows)*vocab));
  ZERO_ASSIGN(best,d.drafter_.scratch(size_t(rows)*2));   // the head writes each row's best score; the top-k below replaces it
  constexpr uint32_t groups=32;   // each row's logits split over this many workgroups, then merged (the merge takes <= 32)
  ZERO_ASSIGN(cand_ids,d.drafter_.scratch(size_t(rows)*groups*top));
  ZERO_ASSIGN(cand_scores,d.drafter_.scratch(size_t(rows)*groups*top));
  ZERO_ASSIGN(ids,d.drafter_.scratch(size_t(rows)*top));
  ZERO_ASSIGN(scores,d.drafter_.scratch(size_t(rows)*top));
  ZERO_ASSIGN(gates,d.drafter_.scratch(size_t(rows)*rank));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // Row 0 is the anchor's embedding, rows 1 .. 7 the mask's.
  for (uint32_t r=0;r<c.block;++r)
    ZERO_CHECK(d.embed_.add("embedding",d.drafter_.kernel("embed_q5k").kernel,{hidden/32,1,1},{32,1,1},
        {ZeArg(d.words_,r?4:0),*table,ZeArg(d.drafter_.input(),size_t(r)*hidden*4),u(hidden),u(1),u(vocab)},r+1==c.block));
  ZERO_CHECK(d.embed_.prepare());
  // The head on rows 1 .. 7 in one pass over the matrix, then the top-16, the gates and the walk.
  const ZeBuffer& normed=d.drafter_.hidden();
  ZERO_CHECK(d.head_.add("output",d.drafter_.kernel("dense_q6k_m8").kernel,{(vocab+15)/16,1,1},{128,1,1},
      {ZeArg(normed,size_t(hidden)*4),*output,*logits,u(hidden),u(vocab),u(rows),*best}));
  ZERO_CHECK(d.head_.add("topk",d.drafter_.kernel("dflash2_topk_ze").kernel,{groups,rows,1},{16,1,1},
      {*logits,*cand_ids,*cand_scores,u(vocab),u(groups)}));
  ZERO_CHECK(d.head_.add("merge",d.drafter_.kernel("dflash2_topk_merge_ze").kernel,{rows,1,1},{8,1,1},
      {*cand_ids,*cand_scores,*ids,*scores,u(groups)}));
  ZERO_CHECK(d.head_.add("gates",d.drafter_.kernel("dflash2_bf16").kernel,{(rows+7)/8,rank/32,1},{256,1,1},
      {ZeArg(normed,size_t(hidden)*4),*gate_weights,*gates,u(rows),u(hidden),u(rank)}));
  ZERO_CHECK(d.head_.add("select",d.drafter_.kernel("dflash2_select_ze").kernel,{1,1,1},{256,1,1},
      {*ids,*scores,*gates,*predecessor,*successor,d.words_,d.picks_,d.confidence_,u(rows),d.draws_},true));
  ZERO_CHECK(d.head_.prepare());
  return d;
}

Status Dflash2ZeDraft::catch_up(uint32_t pos) {
  const auto& c=config();
  // Only the last window of positions is ever read; the ring keeps the rest of the taps.
  uint32_t at=std::max(ingested_,pos>c.window?pos-c.window:0u);
  const size_t row_bytes=size_t(taps_.slots())*taps_.width()*4;
  while (at<pos) {
    const uint32_t row=at%taps_.rows();
    const uint32_t n=std::min({Dflash2Ze::ingest_rows,pos-at,taps_.rows()-row});
    ZERO_ASSIGN(view,ZeBuffer::view(taps_.ring(),size_t(row)*row_bytes,size_t(n)*row_bytes));
    ZERO_CHECK(drafter_.ingest(view,n,at));
    at+=n;
  }
  ingested_=pos;
  return {};
}

Status Dflash2ZeDraft::draft(uint32_t anchor, uint32_t pos, std::vector<uint32_t>& ids, std::vector<float>& confidence,
                           std::span<const float> draws) {
  const uint32_t rows=config().block-1;
  if (anchor>=config().vocab) return failure("DFlash2: anchor token out of range");
  if (!draws.empty() && draws.size()!=rows) return failure("DFlash2: one draw per drafted row");
  for (uint32_t r=0;r<rows;++r) draws_.data<float>()[r]=draws.empty()?-1.f:draws[r];
  ZERO_CHECK(catch_up(pos));
  words_.data<uint32_t>()[0]=anchor;
  ZERO_CHECK(drafter_.run_timed(embed_,"dflash embed "));
  ZERO_CHECK(drafter_.run(pos));
  ZERO_CHECK(drafter_.run_timed(head_,"dflash head "));
  ids.assign(picks_.data<uint32_t>(),picks_.data<uint32_t>()+rows);
  confidence.assign(confidence_.data<float>(),confidence_.data<float>()+rows);
  return {};
}
}
