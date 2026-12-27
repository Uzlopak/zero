// The Qwen4 graph: buffers, weights and dispatch order.
#include "runner/state_rows.hpp"
#include "core/startup_trace.hpp"
#include "runner/ze.hpp"
#include "runner/expert_file.hpp"
#include "runner/expert_reader.hpp"
#include "runner/shared.hpp"
#include "runner/model_sampler.hpp"
#include "runner/sampling.hpp"
#include "speculation/gdn_pending.hpp"
#include <iostream>

namespace zero {

Status Qwen4Ze::record_layer(ZeBatch& batch, uint32_t i) {
  batch.set_section("layer "+std::to_string(i));
  auto& w=*weights_;
  const Shared& s=*s_;
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t wide=c_.hidden*c_.hc_count;
  const Qwen4ZeHcShape shape{c_.hidden,c_.hc_count,c_.hc_rank,c_.epsilon};
  if (i==c_.ple.layer) {
    ZERO_ASSIGN(key,w.plain(p+"ple_key.weight",GgufType::BF16,wide,c_.hidden));
    ZERO_ASSIGN(value,w.plain(p+"ple_value.weight",GgufType::BF16,c_.hidden,c_.hidden));
    ZERO_ASSIGN(nk,w.plain(p+"ple_norm_key.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nq,w.plain(p+"ple_norm_query.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nc,w.plain(p+"ple_norm_conv.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(conv,w.widened(p+"ple_conv1d.weight",wide,c_.ple.conv_taps));
    ZERO_ASSIGN(history,w.state(p+"ple_history",size_t(wide)*(c_.ple.conv_taps-1)*c_.ple.ngram*4));
    ZERO_CHECK(ple_->record(batch,{c_.hidden,c_.hc_count,c_.ple.conv_taps,c_.ple.ngram,c_.epsilon},*s.residual,rows_,
        {*key,*value,*nk,*nq,*nc,*conv},*history,
        {*s.embedding,*s.key,*s.value,*s.ple_gated,*s.ple_normed}));
  }
  const bool project_residual=c_.recurrent[i] && c_.hidden==2048 && c_.value_heads==32 &&
                              c_.hc_count==4 && c_.hc_rank==256;
  const auto connect=[&](const std::string& prefix, auto&& block, bool combined=false)->Status {
    ZERO_ASSIGN(norm,w.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w.q8(prefix+"_down_inject.weight",c_.hc_rank+c_.hc_count,wide));
    ZERO_ASSIGN(up,w.packed(prefix+"_up.weight",GgufType::Q6_K,wide,c_.hc_rank));
    ZERO_CHECK(hc_->mix(batch,shape,*s.residual,
        {*norm,Qwen4ZeMatrix::q8(*down.words,*down.scales),Qwen4ZeMatrix::q6k(*up)},
        {*s.normed,*s.low,*s.gate,*s.mixed,*s.norms},true));
    if (taps_ && prefix.ends_with("hc_attn")) ZERO_CHECK(taps_->record(batch,i,*s.mixed,step_,1));
    ZERO_CHECK(block());
    if (combined) return {};
    return hc_->combine(batch,shape,*s.residual,*s.block,*s.low);
  };
  const auto delta_net=[&]()->Status {
    const uint32_t channels=2*c_.key_heads*c_.state_size+c_.inner;
    ZERO_ASSIGN(qkv,w.interleaved(p+"attn_qkv_gate.weight",channels+c_.inner,c_.hidden));
    ZERO_ASSIGN(rates,w.q8_tiled(p+"ssm_beta_alpha.weight",2*c_.value_heads,c_.hidden));
    ZERO_ASSIGN(out,w.q8_tiled(p+"ssm_out.weight",c_.hidden,c_.inner));
    ZERO_ASSIGN(conv,w.plain(p+"ssm_conv1d.weight",GgufType::F32,channels,c_.conv_taps));
    ZERO_ASSIGN(dt,w.plain(p+"ssm_dt.bias",GgufType::F32,1,c_.value_heads));
    ZERO_ASSIGN(a,w.plain(p+"ssm_a",GgufType::F32,1,c_.value_heads));
    ZERO_ASSIGN(norm,w.plain(p+"ssm_norm.weight",GgufType::F32,1,c_.state_size));
    ZERO_ASSIGN(history,w.state(p+"history",size_t(channels)*(c_.conv_taps-1)*4));
    ZERO_ASSIGN(memory,w.state(p+"memory",size_t(c_.value_heads)*c_.state_size*c_.state_size*4));
    std::optional<Qwen4ZeGdn::Lazy> lazy;
    if (gdn_lazy_) {
      ZERO_ASSIGN(args,gdn_lazy_->lazy(p,{dt,a,memory}));
      lazy.emplace(Qwen4ZeGdn::Lazy{args.log,args.pending});
    }
    return gdn_->record(batch,{c_.hidden,c_.key_heads,c_.value_heads},*s.mixed,project_residual?*s.residual:*s.block,
        {*qkv,*rates.words,*rates.scales,*out.words,*out.scales,*conv,*dt,*a,*norm},{*history,*memory},
        {*s.projected,*s.rates,*s.conv,*s.delta,*s.gated},step_,project_residual?s.low:nullptr,
        lazy?&*lazy:nullptr);
  };
  const auto attention=[&]()->Status {
    const uint32_t d=c_.head_dim;
    ZERO_ASSIGN(q,w.q8_tiled(p+"attn_q.weight",2*d*c_.heads,c_.hidden));
    ZERO_ASSIGN(k,w.q8_tiled(p+"attn_k.weight",d*c_.kv_heads,c_.hidden));
    ZERO_ASSIGN(v,w.q8_tiled(p+"attn_v.weight",d*c_.kv_heads,c_.hidden));
    ZERO_ASSIGN(out,w.q8_tiled(p+"attn_output.weight",c_.hidden,d*c_.heads));
    ZERO_ASSIGN(qn,w.plain(p+"attn_q_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(kn,w.plain(p+"attn_k_norm.weight",GgufType::F32,1,d));
    // The attention kernels address the cache with 32-bit offsets (stateful addressing).
    if (size_t(positions_)*c_.kv_heads*qwen4_kv_row_bytes(options_.nvfp4_kv)>UINT32_MAX)
      return failure("Qwen4: the KV cache of one layer must stay under 4 GB for the stateful attention kernels");
    // Keys are overwritten before they are read, so reset leaves them.
    ZERO_ASSIGN(keys,w.state(p+"keys",size_t(positions_)*c_.kv_heads*qwen4_kv_row_bytes(options_.nvfp4_kv)));
    ZERO_ASSIGN(values,w.state(p+"values",size_t(positions_)*c_.kv_heads*qwen4_kv_row_bytes(options_.nvfp4_kv)));
    ZERO_ASSIGN(qsa,indexer(p,true));
    return attn_->record(batch,{c_.hidden,c_.heads,c_.kv_heads,c_.rope_dims},*s.mixed,*s.block,
        {Qwen4ZeMatrix::q8(*q.words,*q.scales),Qwen4ZeMatrix::q8(*k.words,*k.scales),
         Qwen4ZeMatrix::q8(*v.words,*v.scales),Qwen4ZeMatrix::q8(*out.words,*out.scales),*qn,*kn},
        {*keys,*values},{*s.qg,*s.k,*s.v,*s.q,*s.partials,*s.attended},qsa,step_);
  };
  const auto experts=[&]()->Status {
    ZERO_ASSIGN(router,w.router(p+"ffn_gate_inp.weight",c_.experts,c_.hidden));
    ZERO_ASSIGN(shared_row,w.router(p+"ffn_gate_inp_shexp.weight",1,c_.hidden));
    ZERO_ASSIGN(planes,w.expert_planes(c_,i,true));
    auto* cache=w.experts();
    const auto& routes=w.expert_buffer(i,*s.routes);
    ZERO_ASSIGN(sg,w.q8_tiled(p+"ffn_gate_shexp.weight",c_.shared_width,c_.hidden));
    ZERO_ASSIGN(su,w.q8_tiled(p+"ffn_up_shexp.weight",c_.shared_width,c_.hidden));
    ZERO_ASSIGN(sd,w.q8_tiled(p+"ffn_down_shexp.weight",c_.hidden,c_.shared_width));
    return moe_->record(batch,{c_.hidden,c_.experts,c_.experts_used,c_.expert_width,c_.shared_width},*s.mixed,*s.block,
        {*router,*shared_row,*planes.gate,*planes.up,*planes.down,
         Qwen4ZeMatrix::q8(*sg.words,*sg.scales),Qwen4ZeMatrix::q8(*su.words,*su.scales),
         Qwen4ZeMatrix::q8(*sd.words,*sd.scales),false,
         cache?&cache->slots():nullptr,cache?cache->plane_slots(i):0,
         [&]{return cache->record(batch,i,routes,1);}},
        {*s.logits,routes,*s.gate_sum,*s.e_act,*s.outputs,*s.s_gate,*s.s_up,*s.s_act,*s.shared},
        step_);
  };
  ZERO_CHECK(connect(p+"hc_attn",[&]()->Status { return c_.recurrent[i]?delta_net():attention(); },project_residual));
  return connect(p+"hc_ffn",experts);
}

Result<Qwen4ZeAttn::Qsa> Qwen4Ze::indexer(const std::string& p, bool gated) {
  auto& w=*weights_;
  const Shared& s=*s_;
  constexpr uint32_t width=qwen4_qsa_width;
  ZERO_ASSIGN(q,w.plain(p+"indexer.q_proj.weight",GgufType::BF16,qwen4_qsa_heads*width,c_.hidden));
  ZERO_ASSIGN(k,w.plain(p+"indexer.k_proj.weight",GgufType::BF16,width,c_.hidden));
  ZERO_ASSIGN(qn,w.plain(p+"indexer.q_norm.weight",GgufType::F32,1,width));
  ZERO_ASSIGN(kn,w.plain(p+"indexer.k_norm.weight",GgufType::F32,1,width));
  // Each raw key and pooled block is written before a token reads it, so reset leaves them, as the KV cache.
  ZERO_ASSIGN(keys,w.state(p+"index_keys",size_t(positions_)*width*4));
  ZERO_ASSIGN(pooled,w.state(p+"index_pooled",size_t(qsa_stride())*width*qwen4_qsa_pooled_bytes(options_.nvfp4_kv)));
  return Qwen4ZeAttn::Qsa{*q,*k,*qn,*kn,*keys,*pooled,*s.index_q,*s.index_k,*s.scores,*s.cells,qsa_blocks(),
      qsa_stride(),gated?&*dense_gate_:nullptr,gated?&*sparse_gate_:nullptr};
}

Status Qwen4Ze::record_logits(ZeBatch& batch) {
  batch.set_section("head");
  auto& w=*weights_;
  const Shared& s=*s_;
  const uint32_t wide=c_.hidden*c_.hc_count;
  ZERO_ASSIGN(norm,w.plain("output_hc_norm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(down,w.q8("output_hc_down.weight",c_.hc_rank,wide));
  ZERO_ASSIGN(up,w.q8_tiled("output_hc_up.weight",wide,c_.hc_rank));
  ZERO_CHECK(head_->record(batch,*hc_,{c_.hidden,c_.hc_count,c_.hc_rank,c_.epsilon},*s.residual,
      {*norm,Qwen4ZeMatrix::q8(*down.words,*down.scales),Qwen4ZeMatrix::q8(*up.words,*up.scales)},
      {*s.normed,*s.low,*s.gate,*s.mixed,*s.norms},
      {*s.output,*s.vocab_logits,*s.vocab_partials,state_},c_.vocab));
  return {};
}

Status Qwen4Ze::initialize(const std::string& directory) {
  kernel_directory_ = directory;
  StartupScope initializing("Initialize GPU");
  std::optional<StartupScope> phase;
  phase.emplace("Create Level Zero context");
  if (!context_) { ZERO_ASSIGN(context,ZeContext::create());context_=std::move(context); }
  if (!weights_) { ZERO_ASSIGN(weights,Qwen4ZeWeights::create(*context_,file_));weights_=std::move(weights); }
  if (activity_) ZERO_CHECK(prepare_experts());
  if (options_.max_expert_cache && !weights_->experts()) {
    ZERO_ASSIGN(reader,ExpertReader::create(file_,c_,layers_,options_.expert_cache_read_threads,expert_file_));
    auto source=std::shared_ptr<ExpertReader>(std::move(reader));
    ExpertCache::Fill fill=[source](auto layer,auto ids,auto out) { return source->read(layer,ids,out); };
    ExpertCache::Place place;
    if (expert_file_) place=[source](auto layer,auto ids,auto out) { return source->place(layer,ids,out); };
    ExpertCachePolicy policy{.eviction_idle_seconds=options_.eviction_idle_seconds,
                                   .memory_reserve_mib=options_.expert_cache_memory_reserve_mib,
                                   .idle_core_slots=options_.idle_core_slots,
                                   .core_idle_seconds=options_.core_idle_seconds};
    // The list sits beside the packed experts, or beside the model without them.
    if (options_.remember_experts)
      policy.resident_path=(expert_file_?expert_file_->path():options_.model_path)+".resident";
    auto cache=ExpertCache::create(*context_,directory,c_,layers_,options_.max_expert_cache,fill,policy,place);
    if (!cache && place && cache.error().code==ErrorCode::unsupported) {
      std::cerr<<"Direct expert placement unavailable ("<<cache.error().message<<"). Using host staging.\n";
      cache=ExpertCache::create(*context_,directory,c_,layers_,options_.max_expert_cache,fill,policy);
    }
    if (!cache) return std::unexpected(cache.error());
    weights_->experts_=std::move(*cache);
  }
  if (options_.paged_state) weights_->page_state(positions_,qsa_stride(),c_.pool);
  initialize_group();
  auto& ze=*context_;
  phase.emplace("Load kernels and record graphs");
  ZERO_ASSIGN(hc,Qwen4ZeHc::create(ze,directory)); hc_.emplace(std::move(hc));
  ZERO_ASSIGN(gdn,Qwen4ZeGdn::create(ze,directory)); gdn_.emplace(std::move(gdn));
  if (Qwen4ZeGdn::lazy_heads(c_.key_heads,c_.value_heads)) {
    ZERO_ASSIGN(owed,weights_->pending_gdn(directory,c_));
    gdn_lazy_=owed;
  }
  ZERO_ASSIGN(attn,Qwen4ZeAttn::create(ze,directory,options_.nvfp4_kv)); attn_.emplace(std::move(attn));
  ZERO_ASSIGN(moe,Qwen4ZeMoe::create(ze,directory)); moe_.emplace(std::move(moe));
  ZERO_ASSIGN(ple,Qwen4ZePle::create(ze,directory,engram_.type())); ple_.emplace(std::move(ple));
  ZERO_ASSIGN(head,Qwen4ZeHead::create(ze,directory)); head_.emplace(std::move(head));
  ZERO_ASSIGN(sample,Qwen4ZeKernel::load(ze,directory,"sample")); sample_.emplace(std::move(sample));
  ZERO_ASSIGN(mass,Qwen4ZeKernel::load(ze,directory,"sample_mass"));sample_mass_.emplace(std::move(mass));
  ZERO_ASSIGN(pick,Qwen4ZeKernel::load(ze,directory,"sample_pick_pairs"));sample_pick_.emplace(std::move(pick));
  if (!options_.taps.empty()) {
    ZERO_ASSIGN(taps,Qwen4ZeTaps::create(ze,directory,*weights_,options_.taps,layers_,uint32_t(qwen4_tap_rows(positions_)),c_.hidden));
    taps_.emplace(std::move(taps));
  }
  ZERO_ASSIGN(dense,ZeGate::create(ze)); dense_gate_.emplace(std::move(dense));
  ZERO_ASSIGN(sparse,ZeGate::create(ze,false,qwen4_qsa_gate_slots)); sparse_gate_.emplace(std::move(sparse));
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(ze,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(ids_,4));
  ZERO_CHECK(host(step_,16));
  ZERO_CHECK(host(rows_,size_t(c_.ple.heads())*engram_.row_bytes()));
  ZERO_CHECK(host(state_,64));
  ZERO_CHECK(host(params_,sizeof(SampleParams)));
  ZERO_CHECK(host(token_,4));
  if(!options_.trace) {
    ZERO_ASSIGN(reader,Qwen4EngramReader::create(engram_));
    engram_reader_=std::move(reader);
  }

  s_=std::make_shared<Shared>();
  Shared& s=*s_;
  const size_t hidden=c_.hidden, wide=hidden*c_.hc_count, channels=size_t(2)*c_.key_heads*c_.state_size+c_.inner;
  const size_t d=c_.head_dim, acts=size_t(c_.experts_used)*c_.expert_width;
  const auto floats=[&](const ZeBuffer*& buffer, size_t count)->Status {
    ZERO_ASSIGN(made,weights_->zeros(count*4));
    buffer=made;
    return {};
  };
  const std::pair<const ZeBuffer**,size_t> sizes[]{
      {&s.residual,wide},{&s.block,hidden},{&s.normed,wide},{&s.low,c_.hc_rank+16},{&s.gate,wide},{&s.mixed,hidden},
      {&s.norms,16},{&s.projected,channels+c_.inner},{&s.rates,2*c_.value_heads+16},{&s.conv,channels},{&s.delta,c_.inner},
      {&s.gated,c_.inner},{&s.qg,2*d*c_.heads},{&s.k,d*c_.kv_heads},{&s.v,d*c_.kv_heads},{&s.q,d*c_.heads},
      {&s.partials,size_t(c_.heads)*qwen4_attn_segments*(d+2)},{&s.attended,d*c_.heads},
      {&s.index_q,qwen4_qsa_heads*qwen4_qsa_width},{&s.index_k,qwen4_qsa_width},{&s.scores,qsa_stride()},
      {&s.cells,qwen4_qsa_row(c_.indexer_top_k/c_.pool)},
      {&s.logits,c_.experts},{&s.routes,2*c_.experts_used},{&s.gate_sum,16},
      {&s.e_act,acts},{&s.outputs,c_.experts_used*hidden},{&s.s_gate,c_.shared_width},{&s.s_up,c_.shared_width},
      {&s.s_act,c_.shared_width},{&s.shared,hidden},{&s.embedding,hidden},{&s.key,wide},
      {&s.value,hidden},{&s.ple_gated,wide},{&s.ple_normed,wide},{&s.vocab_logits,c_.vocab},
      {&s.vocab_partials,(c_.vocab+1023)/1024*2},
      {&s.sample_partials,size_t((c_.vocab+kSampleChunk-1)/kSampleChunk)*kSampleBins}};
  for (const auto& [buffer,count]:sizes) ZERO_CHECK(floats(*buffer,count));

  // Each layer's tensors are read while the one before is uploaded.
  ZERO_CHECK(weights_->read_ahead("blk.0."));
  // The output matrix is allocated before the other weights.
  if (layers_==c_.layers) {
    ZERO_ASSIGN(output,weights_->packed("output.weight",GgufType::Q6_K,c_.vocab,c_.hidden));
    s.output=output;
  }
  ZERO_ASSIGN(table,weights_->packed("token_embd.weight",GgufType::Q5_K,c_.vocab,c_.hidden));
  // A layer records at most 50 dispatches, including optional expert streaming.
  ZERO_ASSIGN(first,batch(options_.trace?1:1+50*layers_));
  first->set_section("embed");
  ZERO_CHECK(head_->embed(*first,ids_,*table,*s.residual,c_.hidden,c_.hc_count,c_.vocab));
  ZeBatch* current=first;
  for (uint32_t i=0;i<layers_;++i) {
    if (options_.trace) { ZERO_ASSIGN(next,batch(50)); current=next; }
    // Decode reads the engram rows on the CPU while the GPU runs the layers before the PLE (see step()).
    if (!options_.trace && i==c_.ple.layer) ZERO_CHECK(current->hold());
    if (i+1<layers_) ZERO_CHECK(weights_->read_ahead("blk."+std::to_string(i+1)+"."));
    ZERO_CHECK(record_layer(*current,i));
  }
  if(layers_==c_.layers && !options_.trace) {
    ZERO_ASSIGN(gate,ZeGate::create(ze));decode_head_gate_.emplace(std::move(gate));
    current->set_gate(&*decode_head_gate_);
    ZERO_CHECK(record_logits(*current));
    current->set_gate(nullptr);
  }
  for (auto& b:trunk_) ZERO_CHECK(b.prepare());
  // The other modes keep one graph a width: their blocks follow each graph by its width, or need buffers of their own.
  const bool flexible=Qwen4ZePrefill::flexible_for(positions_) && layers_==c_.layers && !options_.draft && !options_.ngram &&
      options_.dflash2.empty() && !taps_ && !options_.vision_server && !weights_->experts() && !weights_->paged_state();
  if (!options_.trace) for (const uint32_t width:Qwen4ZePrefill::widths_for(positions_)) {
    if (flexible && width!=Qwen4ZePrefill::widths.front() && width!=Qwen4ZePrefill::widths.back()) continue;
    ZERO_ASSIGN(chunks,Qwen4ZePrefill::create(ze,directory,*weights_,c_,layers_,engram_,positions_,width,
        chunks_.empty()?nullptr:chunks_.front().get(),options_.nvfp4_kv,taps_?&*taps_:nullptr,options_.qsa_pair,
        nullptr,options_.vision_server,{nullptr,0},flexible));
    chunks_.push_back(std::move(chunks));
  }
  if (layers_==c_.layers) {
    ZERO_ASSIGN(tail,ZeBatch::create(ze,32));
    tail_.emplace(std::move(tail));
    ZERO_CHECK(record_logits(*tail_));
    ZERO_CHECK(tail_->prepare());
    const Qwen4SampleBuffers sampling{*s.vocab_logits,state_,*s.sample_partials,params_,token_};
    ZERO_ASSIGN(nucleus,ZeBatch::create(ze,16));sample_nucleus_.emplace(std::move(nucleus));
    ZERO_CHECK(qwen4_record_sample(*sample_nucleus_,sample_->kernel,sampling,c_.vocab,true,&sample_mass_->kernel,
        &sample_pick_->kernel));
    ZERO_CHECK(sample_nucleus_->prepare());
    ZERO_ASSIGN(categorical,ZeBatch::create(ze,4));sample_categorical_.emplace(std::move(categorical));
    ZERO_CHECK(qwen4_record_sample(*sample_categorical_,sample_->kernel,sampling,c_.vocab,false,&sample_mass_->kernel,
        &sample_pick_->kernel));
    ZERO_CHECK(sample_categorical_->prepare());
    if (options_.draft) ZERO_CHECK(initialize_draft(directory));
    if (!options_.dflash2.empty()) ZERO_CHECK(initialize_dflash2(directory));
    if (options_.ngram) ZERO_CHECK(initialize_ngram(directory));
  }
  return weights_->finish();
}

Status Qwen4Ze::read(const ZeBuffer& device, std::vector<float>& out) {
  if (staging_.size()<device.size()) {
    ZERO_ASSIGN(staging,ZeBuffer::create(*context_,device.size()));
    staging_=std::move(staging);
  }
  ZERO_CHECK(context_->copy(staging_.mapped(),device.mapped(),device.size()));
  out.assign(staging_.data<float>(),staging_.data<float>()+device.size()/4);
  return {};
}

Status Qwen4Ze::read_taps(uint32_t position, std::vector<float>& out) const {
  if (!taps_) return failure("Qwen4: no taps were requested");
  return taps_->read(*context_,position,out);
}

Status Qwen4Ze::keep_residual(uint32_t layer) { return read(*s_->residual,residuals_[layer]); }

Status Qwen4Ze::adopt(const void* last) {
  if (!last) return failure("Qwen4: no chunk residual");
  return context_->copy(s_->residual->mapped(),last,size_t(c_.hidden)*c_.hc_count*4);
}

Result<std::span<const float>> Qwen4Ze::logits() {
  if (!selected_) return failure("Qwen4: no logits");
  if (speculated_) return failure("Qwen4: speculate() keeps no logits");
  if (penalized_) {
    ZERO_ASSIGN(raw,ZeBuffer::view(penalty_state_->original(),0,size_t(c_.vocab)*4));
    ZERO_CHECK(read(raw,logits_));
  } else ZERO_CHECK(read(*s_->vocab_logits,logits_));
  return std::span<const float>(logits_);
}

Result<std::span<const float>> Qwen4Ze::residual(uint32_t layer) const {
  if (layer>=residuals_.size() || residuals_[layer].empty()) return failure("Qwen4: no residual was kept");
  return std::span<const float>(residuals_[layer]);
}
}
