// Prompt execution, including the exact leading rows and checkpoint-only feeds.
#include "runner/shared.hpp"
#include "model/ple_hash.hpp"
#include "core/memory.hpp"

#include <algorithm>

namespace zero {
Status Qwen4Ze::chunk(Qwen4ZePrefill& graph,std::span<const uint32_t> tokens,const std::function<void()>& yield,bool decode) {
  if (!graph.lazy_state()) ZERO_CHECK(settle());
  const uint32_t start=uint32_t(tokens_.size());
  ZERO_CHECK(follow(tokens[0],start));
  tokens_.insert(tokens_.end(),tokens.begin(),tokens.end());
  // One read for the whole piece: the disk then gets every row's request before the first wait.
  std::vector<uint32_t> rows;
  ZERO_CHECK(qwen4_ple_rows(c_.ple,tokens_,start,rows));
  // One token's graph waits before the engram's layer: its rows are read while the GPU runs the layers before it.
  const bool overlap=graph.holds() && !profiling_ && !yield && engram_reader_;
  const auto into=graph.rows(0,uint32_t(tokens.size()));
  if (overlap) ZERO_CHECK(engram_reader_->start(rows,into));
  else ZERO_CHECK(engram_.read(rows,into));
  bool reading=overlap;
  const std::function<Status()> arrive=[&]() -> Status {
    reading=false;
    return engram_reader_->finish();
  };
  const Status ran=graph.run(tokens,start,profiling_?&profile_:nullptr,yield,{},0,
                             profiling_ && prefill_observer_?&prefill_observer_:nullptr,overlap?&arrive:nullptr);
  // A run that stopped before it submitted leaves the read under way, and it borrows `rows`.
  const Status drained=reading?engram_reader_->finish():Status{};
  ZERO_CHECK(ran);
  ZERO_CHECK(drained);
  if (activity_) {
    if (tokens.size()==1) ZERO_CHECK(collect_experts(1,decode?0u:1u));
    else ZERO_CHECK(collect_prompt(graph));
  }
  if (!draft_block_) return {};
  // The block follows the chunk: token t + 1 with the residual after token t, then the last residual stays
  // for the next token's turn.
  const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
  if(tokens.size()>2 && !draft_prefill_.empty()) {
    // Visual tails have arbitrary widths. All visual graphs borrow the
    // widest graph's residuals, so these recordings survive image changes.
    const auto index=std::ranges::find(draft_prefill_,graph.width,&Qwen4ZeMtpPrefill::width);
    Qwen4ZeMtpPrefill* follow_graph=nullptr;
    if (index!=draft_prefill_.end()) follow_graph=index->get();
    else if (vision_) {
      ZERO_ASSIGN(made,vision_follow_.get(graph.width,[&] {
        return Qwen4ZeMtpPrefill::create(*context_,graph.residuals(),graph.width,c_.hidden*c_.hc_count,positions_,
            [&](ZeBatch& batch,const ZeBuffer& ids,const ZeBuffer& step,const ZeBuffer& residual,uint32_t count) {
              return draft_cache_->record(batch,ids,step,residual,count);
            },c_.epsilon,c_.rope_base);
      }));
      follow_graph=made;
    } else return failure("Qwen4: unknown MTP prefill chunk",ErrorCode::internal);
    ZERO_CHECK(follow_graph->run(tokens,start,profiling_?&profile_:nullptr));
    draft_position_+=uint32_t(tokens.size())-1;
    return adopt(graph);
  }
  for (uint32_t t=0;t+1<tokens.size();++t) {
    ZERO_CHECK(context_->copy(s_->residual->mapped(),graph.residual(t),bytes));
    ZERO_CHECK(follow(tokens[t+1],start+t+1));
  }
  return adopt(graph);
}

Status Qwen4Ze::exact_prefix(std::span<const uint32_t> tokens,bool select_last) {
  const uint32_t start=uint32_t(tokens_.size()),width=uint32_t(tokens.size());
  ZERO_ASSIGN(prefix,prefixes_.get(width,[&] {
    return Qwen4ZeVerify::create(*context_,kernel_directory_,*weights_,c_,engram_,positions_,
        width,options_.nvfp4_kv,taps_?&*taps_:nullptr,{},Qwen4ZeVerify::Mode::prefix);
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
  ZERO_CHECK(prefix->commit(width,profile));
  if (!select_last) return {};
  ZERO_CHECK(adopt(prefix->residual(width-1)));
  return select();
}

Status Qwen4Ze::prefill(std::span<const uint32_t> tokens, size_t following) {
  return prefill_impl(tokens,following,true);
}

Status Qwen4Ze::prefill_only(std::span<const uint32_t> tokens, size_t following) {
  return prefill_impl(tokens,following,false);
}

Result<bool> Qwen4Ze::prefill_layers(std::span<const uint32_t> tokens,size_t following,
                                     const std::function<void()>& yield) {
  if (!yield || !following || !options_.batched || tokens.size()!=prefill_piece || chunks_.empty() ||
      !chunks_.front()->can_yield() || profiling_ || vision_ || draft_block_ || dflash_ || options_.ngram ||
      bound_prefix_ || !sequence_group()) return false;
  ZERO_CHECK(prefill_impl(tokens,following,false,false,yield));
  return true;
}

// Whether two full chunks of one call can share their expert reads.
bool Qwen4Ze::pairs_chunks() const {
  return options_.batched && !chunks_.empty() && chunks_.front()->width==adjacent_chunk &&
      layers_==c_.layers && adjacent_supported(c_,positions_) && !draft_block_ && !options_.ngram && !dflash_ &&
      !taps_ && !vision_ && !options_.vision_server && !weights_->paged_state() &&
      !weights_->prefix() && !bound_prefix_ && !prefill_observer_;
}

Status Qwen4Ze::prefill_impl(std::span<const uint32_t> tokens,size_t following,bool select_last,bool decode,
                             const std::function<void()>& yield) {
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  // Validate the whole request first so a rejected call leaves the sequence intact.
  if (tokens.empty() || tokens.size()>positions_-tokens_.size() ||
      std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c_.vocab; }))
    return failure("Qwen4: tokens or positions out of range");
  ZERO_CHECK(ensure_private_layout());
  ZERO_CHECK(weights_->prepare_write(tokens_.size(),tokens_.size()+tokens.size()));
  const auto failed=[&](Status status) { failed_=!status; return status; };
  if (vision_) return failed(vision_prefill(tokens,select_last,decode));
  const bool packed=packed_trunk()!=nullptr;
  // Leading remainders and optional exact tails commit every row and select only at the call boundary.
  const auto exact_rows=[&](std::span<const uint32_t> rows,bool select_end)->Status {
    if (packed && !rows.empty()) {
      ZERO_ASSIGN(graph,combined_.get(1,[&] {
        return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
            1,chunks_.front().get(),true,taps_?&*taps_:nullptr,options_.qsa_pair);
      }));
      for (const auto& id:rows) ZERO_CHECK(chunk(*graph,{&id,1},{},decode));
      if (!draft_block_ && select_end) ZERO_CHECK(adopt(*graph));
      return select_end?select():Status{};
    }
    while (!rows.empty()) {
      const uint32_t width=dflash_ && !options_.trace && options_.batched?
          Qwen4ZePrefill::exact_width(uint32_t(tokens_.size()),uint32_t(rows.size()),qsa_blocks()):1;
      const bool last=select_end && width==rows.size();
      if (width==1) ZERO_CHECK(step(rows.front(),last,decode));
      else ZERO_CHECK(exact_prefix(rows.first(width),last));
      rows=rows.subspan(width);
    }
    return {};
  };
  const size_t exact=dflash_ && options_.batched?
      Qwen4ZePrefill::exact_tokens(options_.dflash2_exact_tail,tokens.size(),following):0;
  if (exact) {
    const size_t head=tokens.size()-exact;
    // Only the exact tail produces an output. Preserve legacy draw consumption
    // for neutral sampling while keeping penalty draws independent of this split.
    if (head) ZERO_CHECK(prefill_impl(tokens.first(head),following+exact,select_last && !penalties_.enabled()));
    selected_=false;
    return failed(exact_rows(tokens.last(exact),select_last));
  }
  selected_=false;
  size_t i=0;
  // Keep the original division between exact prefix tokens and batched projections.
  const uint32_t narrowest=chunks_.empty()?0:chunks_.back()->width;
  if (options_.batched && narrowest && tokens.size()>=narrowest) {
    const size_t remainder=tokens.size()%narrowest;
    const bool can_combine=layers_==c_.layers && !draft_block_ && !options_.ngram;
    const auto plan=can_combine?Qwen4ZePrefill::plan(uint32_t(tokens.size()),uint32_t(tokens_.size()),qsa_blocks(),
        chunks_.front()->capacity()):Qwen4ZePrefill::Plan{};
    if (plan.prefix && !packed) {
      if (const Status status=exact_prefix(tokens.first(plan.prefix));!status) return failed(status);
      i=plan.prefix;
    }
    ZERO_CHECK(failed(exact_rows(tokens.subspan(i,remainder-i),false)));
    i=remainder;
    Qwen4ZePrefill* last=nullptr;
    // Both chunks must already be in this call. Never delay a scheduler
    // yield, cross a saved prefix or change the leading exact rows.
    if (!yield && tokens.size()-i>=adjacent_width && pairs_chunks()) {
      if (!adjacent_) {
        const auto free=available_memory();
        const auto reserve=std::max(minimum_sequence_free_bytes,uint64_t(options_.expert_cache_memory_reserve_mib)<<20);
        const auto bytes=adjacent_bytes(c_,uint64_t(c_.ple.heads())*engram_.row_bytes());
        if (free && adjacent_fits(*free,reserve,bytes)) {
          auto graph=Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
              adjacent_width,chunks_.front().get(),options_.nvfp4_kv,nullptr,options_.qsa_pair);
          if (graph) adjacent_=std::move(*graph);
          else if (graph.error().native_code!=ZE_RESULT_ERROR_OUT_OF_DEVICE_MEMORY &&
                   graph.error().native_code!=ZE_RESULT_ERROR_OUT_OF_HOST_MEMORY)
            return failed(std::unexpected(graph.error()));
        }
        adjacent_refused_=!adjacent_;
      }
      for (;adjacent_ && tokens.size()-i>=adjacent_width;i+=adjacent_width) {
        last=adjacent_.get();
        ZERO_CHECK(failed(chunk(*last,tokens.subspan(i,adjacent_width))));
      }
    }
    if (chunks_.front()->flexible()) {
      while (i<tokens.size()) {
        const auto piece=Qwen4ZePrefill::flexible_piece(uint32_t(tokens_.size()),uint32_t(tokens.size()-i),qsa_blocks());
        last=(piece==narrowest?chunks_.back():chunks_.front()).get();
        ZERO_CHECK(failed(chunk(*last,tokens.subspan(i,piece),yield)));
        i+=piece;
      }
    } else if (plan.combined && !last) {
      auto graph=combined_.get(plan.combined,[&] {
        return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
            plan.combined,chunks_.front().get(),options_.nvfp4_kv,taps_?&*taps_:nullptr,options_.qsa_pair);
      });
      if (!graph) return failed(std::unexpected(graph.error()));
      last=*graph;
      if (const Status status=chunk(**graph,tokens.subspan(i));!status) return failed(status);
    } else for (const auto& graph:chunks_)
      for (;tokens.size()-i>=graph->width;i+=graph->width) {
        last=graph.get();
        if (bound_prefix_) {
          auto split=split_chunks_.get(graph->width,[&] {
            return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
                graph->width,chunks_.front().get(),true,nullptr,options_.qsa_pair);
          });
          if (!split) return failed(std::unexpected(split.error()));
          last=*split;
        }
        if (const Status status=chunk(*last,tokens.subspan(i,graph->width),yield);!status)
          return failed(status);
      }
    if (!select_last) return {};
    if (!draft_block_) ZERO_CHECK(failed(adopt(*last)));
    return failed(select());
  }
  return failed(exact_rows(tokens,select_last));
}
}
