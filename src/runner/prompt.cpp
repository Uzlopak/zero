// Prompt execution, including the exact leading rows and checkpoint-only feeds.
#include "runner/shared.hpp"
#include "model/ple_hash.hpp"

#include <algorithm>

namespace zero {
Status Qwen4Ze::chunk(Qwen4ZePrefill& graph, std::span<const uint32_t> tokens) {
  const uint32_t start=uint32_t(tokens_.size());
  ZERO_CHECK(follow(tokens[0],start));
  std::vector<uint32_t> rows;
  for (uint32_t t=0;t<tokens.size();++t) {
    tokens_.push_back(tokens[t]);
    rows.clear();
    ZERO_CHECK(qwen4_ple_rows(c_.ple,tokens_,start+t,rows));
    ZERO_CHECK(engram_.read(rows,graph.rows(t)));
  }
  ZERO_CHECK(graph.run(tokens,start,profiling_?&profile_:nullptr));
  if (activity_) ZERO_CHECK(collect_experts(uint32_t(tokens.size()),0,true));
  if (!draft_block_) return {};
  // The block follows the chunk: token t + 1 with the residual after token t, then the last residual stays
  // for the next token's turn.
  const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
  uint32_t first=0;
  if(!draft_prefill_.empty()) {
    const auto index=std::ranges::find_if(chunks_,[&](const auto& candidate){return candidate.get()==&graph;});
    if(index==chunks_.end()) return failure("Qwen4: unknown MTP prefill chunk",ErrorCode::internal);
    const size_t at=size_t(index-chunks_.begin());
    if(at>=draft_prefill_.size()) return failure("Qwen4: missing MTP prefill graph",ErrorCode::internal);
    ZERO_CHECK(draft_prefill_[at]->run(tokens,start,profiling_?&profile_:nullptr));
    draft_position_+=uint32_t(tokens.size())-2;
    first=uint32_t(tokens.size())-2;
  }
  // The interior only builds caches. Keep the final full block so its residual and the shared scratch
  // match scalar follow(), including checkpoints and the first chained draft after this prompt.
  for (uint32_t t=first;t+1<tokens.size();++t) {
    ZERO_CHECK(context_->copy(s_->residual->mapped(),graph.residual(t),bytes));
    ZERO_CHECK(follow(tokens[t+1],start+t+1));
  }
  return adopt(graph);
}

Status Qwen4Ze::exact_prefix(std::span<const uint32_t> tokens) {
  const uint32_t start=uint32_t(tokens_.size()),width=uint32_t(tokens.size());
  ZERO_ASSIGN(prefix,prefixes_.get(width,[&] {
    return Qwen4ZeVerify::create(*context_,kernel_directory_,*weights_,c_,engram_.row_bytes(),positions_,
        width,options_.nvfp4_kv,nullptr,{},Qwen4ZeVerify::Mode::prefix);
  }));
  tokens_.insert(tokens_.end(),tokens.begin(),tokens.end());
  const auto read_rows=[&]() -> Status {
    std::vector<uint32_t> rows;
    for (uint32_t t=0;t<width;++t) {
      rows.clear();
      ZERO_CHECK(qwen4_ple_rows(c_.ple,std::span(tokens_).first(start+t+1),start+t,rows));
      ZERO_CHECK(engram_.read(rows,prefix->rows(t)));
    }
    return {};
  };
  auto* profile=profiling_?&profile_:nullptr;
  ZERO_CHECK(prefix->run(tokens,start,read_rows,{},profile));
  if (activity_) ZERO_CHECK(collect_experts(width,(1u<<width)-1));
  return prefix->commit(width,profile);
}

Status Qwen4Ze::prefill(std::span<const uint32_t> tokens, size_t following) {
  return prefill_impl(tokens,following,true);
}

Status Qwen4Ze::prefill_only(std::span<const uint32_t> tokens, size_t following) {
  return prefill_impl(tokens,following,false);
}

Status Qwen4Ze::prefill_impl(std::span<const uint32_t> tokens, size_t following, bool select_last, bool decode) {
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  // Validate the whole request first so a rejected call leaves the sequence intact.
  if (tokens.empty() || tokens.size()>positions_-tokens_.size() ||
      std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c_.vocab; }))
    return failure("Qwen4: tokens or positions out of range");
  ZERO_CHECK(weights_->commit_state(tokens_.size()+tokens.size()));
  const auto failed=[&](Status status) { failed_=!status; return status; };
  // DFlash 2 reads the taps of the positions before it: the prompt's last tokens run one at a time, the rest in chunks.
  const size_t exact=dflash_ && options_.batched?
      Qwen4ZePrefill::exact_tokens(options_.dflash2_exact_tail,tokens.size(),following):0;
  if (exact) {
    const size_t head=tokens.size()-exact;
    if (head) ZERO_CHECK(prefill_impl(tokens.first(head),following+exact,select_last));
    selected_=false;
    for (size_t j=head;j<tokens.size();++j)
      if (const Status status=step(tokens[j],select_last && j+1==tokens.size(),decode);!status) return failed(status);
    return {};
  }
  selected_=false;
  size_t i=0;
  // Keep the original division between exact prefix tokens and batched projections.
  const uint32_t narrowest=chunks_.empty()?0:chunks_.back()->width;
  if (options_.batched && narrowest && tokens.size()>=narrowest) {
    const size_t remainder=tokens.size()%narrowest;
    const bool plain=layers_==c_.layers && !draft_block_ && !taps_ && !options_.ngram;
    const auto plan=plain?Qwen4ZePrefill::plan(uint32_t(tokens.size()),uint32_t(tokens_.size()),qsa_blocks(),
        chunks_.front()->capacity()):Qwen4ZePrefill::Plan{};
    if (plan.prefix) {
      if (const Status status=exact_prefix(tokens.first(plan.prefix));!status) return failed(status);
      i=plan.prefix;
    }
    for (;i<remainder;++i)
      if (const Status status=step(tokens[i],false);!status) return failed(status);
    const Qwen4ZePrefill* last=nullptr;
    if (plan.combined) {
      auto graph=combined_.get(plan.combined,[&] {
        return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_.row_bytes(),positions_,
            plan.combined,chunks_.front().get(),options_.nvfp4_kv,nullptr,options_.qsa_pair);
      });
      if (!graph) return failed(std::unexpected(graph.error()));
      last=*graph;
      if (const Status status=chunk(**graph,tokens.subspan(i));!status) return failed(status);
    } else for (const auto& graph:chunks_)
      for (;tokens.size()-i>=graph->width;i+=graph->width) {
        if (const Status status=chunk(*graph,tokens.subspan(i,graph->width));!status) return failed(status);
        last=graph.get();
      }
    if (!select_last) return {};
    if (const Status status=adopt(*last);!status) return failed(status);
    return failed(select());
  }
  for (;i<tokens.size();++i)
    if (const Status status=step(tokens[i],select_last && i+1==tokens.size(),decode);!status) return failed(status);
  return {};
}
}
