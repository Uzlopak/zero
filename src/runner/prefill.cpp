// Creation and execution of the batched prompt graph.
#include "layers/attn_policy.hpp"
#include "runner/prefill.hpp"
#include "runner/prefill_scratch.hpp"
#include "speculation/gdn_pending.hpp"
#include "layers/gdn.hpp"
#include "layers/ple.hpp"

#include <algorithm>
#include <bit>
#include <cstring>
#include <string_view>

namespace zero {
Status Qwen4ZePrefill::check(const Qwen4Config& config, uint32_t layers, uint32_t positions, uint32_t width,
                             const Qwen4ZePrefill* wider) {
  if (!width || (width>1 && width%8) || width>widths.front() || (wider && wider->capacity()<std::max(8u,width)))
    return failure("Qwen4: unsupported chunk width");
  if (!layers || layers>config.layers || !positions) return failure("Qwen4: a prompt graph needs layers and positions");
  // The batched kernels' fixed shapes: one Q6_K block of low rank, four streams, moe_group's one work-group of
  // experts and sixteen choices, and the tiles of the matrix products.
  if (config.hc_rank!=256 || config.hc_count!=4 || config.hidden!=2048 || config.experts>1024 || config.experts_used>16 ||
      config.expert_width%128 || config.head_dim!=256 || config.state_size!=128 || config.inner%256 || config.shared_width%256)
    return failure("Qwen4: unsupported batched layer shape");
  // Q8 projections pack 32 INT16 activations and one FP32 scale per block.
  const size_t widest=std::max<size_t>({config.hidden,config.inner,size_t(config.head_dim)*config.heads,config.shared_width});
  if (widest/32*17>size_t(config.hidden)*config.hc_count/2)
    return failure("Qwen4: packed prefill activations exceed scratch space",ErrorCode::unsupported);
  // The lent buffers hold one score per block, so the lender must have sized them for as many positions.
  if (wider && (&wider->c_!=&config || wider->stride_!=std::max(1u,positions/config.pool)))
    return failure("Qwen4: chunk widths of one model share their buffers");
  return {};
}

Result<std::unique_ptr<Qwen4ZePrefill>> Qwen4ZePrefill::create(ZeContext& context, const std::string& directory,
    Qwen4ZeWeights& weights, const Qwen4Config& config, uint32_t layers, const Qwen4Engram& engram, uint32_t positions,
    uint32_t width, const Qwen4ZePrefill* wider, bool nvfp4, const Qwen4ZeTaps* taps, bool qsa_pair, const VisionBuffers* vision,
    bool vision_server,Pair pair,bool flexible) {
  const bool adjacent=width==adjacent_width;
  if (adjacent && (!wider || wider->width!=adjacent_chunk || !adjacent_supported(config,positions) ||
      layers!=config.layers || pair.peer || vision || vision_server || taps ||
      weights.paged_state() || weights.prefix()))
    return failure("unsupported adjacent expert graph",ErrorCode::unsupported);
  const uint32_t tile=adjacent?adjacent_chunk:(vision || pair.peer) && width>1?projection_width(width):width;
  ZERO_CHECK(check(config,layers,positions,tile,wider));
  auto p=std::unique_ptr<Qwen4ZePrefill>(new Qwen4ZePrefill(context,weights,config,width));
  p->taps_=taps;
  p->vision_=vision;
  if (pair.peer && (!nvfp4 || !wider || vision || taps || pair.split<8 || pair.split>=width || width-pair.split<8 ||
                    pair.peer==&weights || weights.experts() || pair.peer->experts()))
    return failure("invalid paired prompt graph");
  p->pair_=pair;
  if (width==1 && Qwen4ZeGdn::lazy_heads(config.key_heads,config.value_heads)) {
    ZERO_ASSIGN(owed,weights.pending_gdn(directory,config));
    p->gdn_lazy_=owed;
  }
  if (vision) {
    if (config.rope_dims!=64) return failure("unsupported vision attention configuration");
    ZERO_ASSIGN(overlay,Qwen4ZeKernel::load(context,directory,"vision_embed"));
    p->kernels_.emplace("vision_embed",std::move(overlay));
    if (width>1 && weights.experts() && std::has_single_bit(config.experts_used)) {
      ZERO_ASSIGN(rank,Qwen4ZeKernel::load(context,directory,"vision_expert_rank"));
      p->kernels_.emplace("vision_expert_rank",std::move(rank));
    }
  }
  p->ple_decoder_=qwen4_ple_decoder(engram.type());
  p->qsa_pair_=qsa_pair && nvfp4 && width>=128;
  if (width==Qwen4ZeVerify::max_width) {
    for (const char* name:{"q8_xmx_verify","dense_q5k_verify","moe_iq4xs_verify"}) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
      p->kernels_.emplace(name,std::move(kernel));
    }
  }
  if (width==1) {
    for (const char* name:{"hc_down_decode","hc_up_mix_row","hc_up_mix_gdn_decode","q8_xmx_row","dense_q5k_row",
         "moe_route_decode","moe_router_block","f16_pack","moe_iq4xs_row","moe_q4k_row","pack_decode","qsa_select_decode"}) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
      p->kernels_.emplace(name,std::move(kernel));
    }
  }
  if (config.hidden==2048 && config.value_heads==32) {
    ZERO_ASSIGN(rates,Qwen4ZeKernel::load(context,directory,"gdn_rates"));
    p->kernels_.emplace("gdn_rates",std::move(rates));
    if (width==1) {
      ZERO_ASSIGN(one,Qwen4ZeKernel::load(context,directory,"gdn_rates_decode"));
      p->kernels_.emplace("gdn_rates_decode",std::move(one));
    }
    if (width%32==0 && !pair.peer && !taps && !vision) {
      ZERO_ASSIGN(pack,Qwen4ZeKernel::load(context,directory,"hc_up_mix_gdn"));
      p->kernels_.emplace("hc_up_mix_gdn",std::move(pack));
    }
  }
  if (config.key_heads==16 && config.value_heads==32) {
    const auto name=gdn_dispatch(adjacent?adjacent_chunk:width).kernel;
    ZERO_ASSIGN(recurrence,Qwen4ZeKernel::load(context,directory,name));
    p->kernels_.emplace(name,std::move(recurrence));
    if (std::string_view(name)=="gdn_prefill") {
      ZERO_ASSIGN(convolved,Qwen4ZeKernel::load(context,directory,"gdn_conv_prefill"));
      p->kernels_.emplace("gdn_conv_prefill",std::move(convolved));
    }
  }
  for (const char* name:{"embed_q5k","hc_pack","hc_down_prefill","hc_down_prefill_long","hc_up_mix_batch","hc_up_mix_batch16","hc_up_mix_short","hc_combine","dense_q5k_prefill",
       "q16_pack","q8_xmx_a16","conv","gdn","gdn_out_q16","gdn_out_prefill","attn_prep","attn_g8","attn_merge_q16_compact","moe_router_batch",
       "moe_router_decode","moe_top","moe_group","moe_tile_f16","moe_iq4xs_joint","moe_iq4xs_joint_rows","f16_pack","moe_tile_a16","moe_iq4xs_a16","moe_q4k_f16",
       "f16_pack_tiled","moe_sum","moe_combine_decode",p->ple_decoder_,"dense_bf16_prefill","ple_gate","ple_gate_prefill",
       "ple_conv_batch","ple_accept",
       "qsa_keys","qsa_score","qsa_select","attn_qsa"}) {
    const std::string_view op=name;
    auto binary=qwen4_kv_kernel(op,nvfp4);
    if (vision && (op=="attn_prep" || op=="qsa_keys"))
      binary="vision_"+binary;
    if (vision && nvfp4 && (op=="attn_g8" || op=="attn_qsa"))
      binary="vision_"+std::string(op)+"_rows8_nvfp4";
    if (p->qsa_pair_ && op=="qsa_score") binary="qsa_score_e4m3_pair";
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,binary.c_str()));
    p->kernels_.emplace(name,std::move(kernel));
  }
  // Every recording of two tokens or more, the MTP check's included. One token has no use for the norms it takes.
  if (width>1 && !weights.experts() && config.experts_used==8) {
    ZERO_ASSIGN(fused,Qwen4ZeKernel::load(context,directory,"moe_hc_pack"));
    p->kernels_.emplace("moe_hc_pack",std::move(fused));
  }
  // Vision adds its values in another order, and a pair of prompts or a split cache binds other rows.
  if (nvfp4 && !vision && !pair.peer && !weights.prefix() && config.head_dim==256 && config.heads==8*config.kv_heads) {
    const uint32_t chunk=adjacent?adjacent_chunk:width;
    if (qwen4_attn_full_width(chunk)) {
      ZERO_ASSIGN(full,Qwen4ZeKernel::load(context,directory,"attn_full_prefill_nvfp4"));
      p->kernels_.emplace("attn_full_prefill_nvfp4",std::move(full));
    }
    if (qwen4_attn_qsa_width(chunk) && config.indexer_top_k/config.pool==qwen4_attn_qsa_blocks) {
      ZERO_ASSIGN(fused,Qwen4ZeKernel::load(context,directory,"attn_qsa_prefill_nvfp4"));
      p->kernels_.emplace("attn_qsa_prefill_nvfp4",std::move(fused));
    }
  }
  p->row_bytes_=size_t(config.ple.heads())*engram.row_bytes();
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(p->ids_,width*4));
  const uint32_t headers=width+(pair.peer || adjacent?4:2);
  ZERO_CHECK(host(p->step_,headers*16));
  ZERO_CHECK(host(p->rows_,width*p->row_bytes_));
  if (!adjacent) {
    ZERO_ASSIGN(dense,ZeGate::create(context));
    p->dense_gate_.emplace(std::move(dense));
    ZERO_ASSIGN(sparse,ZeGate::create(context,false,qwen4_qsa_gate_slots));
    p->sparse_gate_.emplace(std::move(sparse));
    ZERO_ASSIGN(full,ZeGate::create(context));
    p->full_gate_.emplace(std::move(full));
    ZERO_ASSIGN(merge,ZeGate::create(context));
    p->merge_gate_.emplace(std::move(merge));
    ZERO_ASSIGN(list,ZeGate::create(context,false,qwen4_qsa_gate_slots));
    p->list_gate_.emplace(std::move(list));
  }
  p->stride_=std::max(1u,positions/config.pool);

  p->live_=width;
  p->flexible_=flexible && width==widths.front() && !wider && !vision && !vision_server && !taps && !pair.peer &&
      !weights.experts() && !weights.prefix() && !weights.paged_state();
  if (p->flexible_) {
    ZERO_ASSIGN(base,ZeGate::create(context,false,64*layers));
    p->base_gate_.emplace(std::move(base));
  }

  // Allow a short tail to share the largest graph even in a tight context.
  p->capacity_=wider?wider->capacity():std::max(projection_width(width),std::min({positions/8*8,tile+64,widths.front()}));
  const bool stream=weights.experts()!=nullptr;
  // A queue per layer and width costs several GiB at four slots.
  // Dynamic visual widths borrow their lender's per-layer counts layout.
  const bool grouped=group_layers(weights.paged_state(),nvfp4,
                                  wider ? !wider->layer_counts_.empty() : vision_server);
  const bool together=single_batch(width,stream,grouped);
  const bool per_layer=stream || grouped;
  const size_t lists=config.experts*(stream?2u:1u);
  const bool reuse_partials=!weights.paged_state() && !vision && !vision_server &&
      !taps && p->capacity_==adjacent_chunk && adjacent_supported(config,positions);
  // A cache keeps one row of counts past the last layer, for a paired chunk's second layer zero.
  const auto sizes=prefill_scratch(config,p->capacity_,p->stride_,lists,per_layer?layers+(stream?1u:0u):1,
                                   reuse_partials);
  // Kernels that address a buffer with 32-bit offsets (stateful addressing): the attention kernels, the batched
  // expert kernels (tiles and outputs), hyper-connection buffers, and f16_pack.
  for (const auto& scratch:sizes) {
    const auto name=scratch.name;
    const std::string_view buffer=name;
    const bool stateful=buffer=="q" || buffer=="partials" || buffer=="cells"
        || buffer=="x16_tiles" || buffer=="slot_tiles" || buffer=="outputs"
        || buffer=="mixed" || buffer=="x16" || buffer=="x16lo" || buffer=="wide16"
        || buffer=="shared" || buffer=="gate_sum" || buffer=="routes"
        || buffer=="key_normed" || buffer=="residual" || buffer=="norms" || buffer=="block" || buffer=="low";
    if (stateful && scratch.words>UINT32_MAX/4)
      return failure("Qwen4: prefill buffer "+std::string(name)+" must stay under 4 GB for the stateful kernels");
  }
  // Activations are scratch within a chunk, and chunks run one at a time: all widths share them.
  if (wider) p->buffers_=wider->buffers_;
  else for (const auto& scratch:sizes) {
    if (scratch.capacity) {
      ZERO_ASSIGN(buffer,weights.prefill_buffer(scratch.name,scratch.capacity*4));
      p->buffers_[scratch.name]=buffer;
    } else if (scratch.offset) {
      const auto& owner=*p->buffers_.at(sizes[scratch.owner].name);
      ZERO_ASSIGN(view,ZeBuffer::view(owner,scratch.offset*4,scratch.words*4));
      p->normalized_view_=std::move(view);
      p->buffers_[scratch.name]=&p->normalized_view_;
    } else p->buffers_[scratch.name]=p->buffers_.at(sizes[scratch.owner].name);
  }
  // moe_route_decode adds 256 to this count in every dispatch and takes each 256th arrival as the last, so it starts
  // at zero and is never reset. A dispatch that stops halfway fails the sequence for good.
  if (width==1) {
    ZERO_ASSIGN(count,ZeBuffer::create(context,64,ZeMemory::device));
    ZERO_CHECK(context.fill_zero(count.data<char>(),count.size()));
    p->router_count_=std::move(count);
    p->buffers_["router_count"]=&p->router_count_;
  }

  if (adjacent) {
    p->adjacent_=std::make_unique<AdjacentPrefill>();
    ZERO_CHECK(p->adjacent_->bind(context,config,p->buffers_,p->step_,p->rows_,stream));
  }
  ZERO_ASSIGN(table,weights.packed("token_embd.weight",GgufType::Q5_K,config.vocab,config.hidden));
  // Both lists bind this sequence's existing activations. Submit them
  // together unless the scheduler offers a bounded decode window.
  p->midpoint_=midpoint(width,layers,stream,grouped && nvfp4);
  p->batches_.reserve(together?(p->midpoint_?2:1):layers);
  // All before recording: a paired chunk's layer zero uses the row past the last layer.
  if (per_layer) for (uint32_t i=0;i<layers+(adjacent && stream?1u:0u);++i) {
    const size_t bytes=prefill_count_words(config,lists)*4;
    ZERO_ASSIGN(view,ZeBuffer::view(*p->buffers_.at("counts"),i*bytes,bytes));
    p->layer_counts_.push_back(std::move(view));
  }
  for (uint32_t i=0;i<layers;++i) {
    if (!together || !i || i==p->midpoint_) {
      const auto count=!together?1u:(p->midpoint_ && !i?p->midpoint_:layers-i);
      ZERO_ASSIGN(batch,ZeBatch::create(context,(40*width+64)*count,stream));
      p->batches_.push_back(std::move(batch));
    }
    if (p->flexible_) p->batches_.back().set_base(&*p->base_gate_);
    if (!i) {
      // The adjacent graph keeps two independent residual spans. Embed
      // directly into each so neither a contiguous copy nor a gather is needed.
      const auto count=adjacent?adjacent_chunk:width;
      for (uint32_t start=0;start<width;start+=count) {
        const auto& buffers=adjacent?p->adjacent_->halves[start/count].buffers:p->buffers_;
        p->batches_.back().spread({.axis=1});
        ZERO_CHECK(p->batches_.back().add("embedding",p->kernels_.at("embed_q5k").kernel,{config.hidden/32,count,1},
            {32,1,1},{ZeArg(p->ids_,start*4),ZeArg(*table).reads(table->size()/config.vocab*count),
             *buffers.at("residual"),ZeArg::u32(config.hidden),ZeArg::u32(config.hc_count),ZeArg::u32(config.vocab)}));
      }
    }
    if (!i && vision)
      ZERO_CHECK(p->batches_.back().add("vision_embed",p->kernels_.at("vision_embed").kernel,{config.hidden/128,width,1},
          {128,1,1},{*p->buffers_.at("residual"),vision->embeddings,vision->positions,p->step_,
          ZeArg::u32(config.hidden),ZeArg::u32(config.hc_count)}));
    // One token's GPU time before the engram's layer covers the read of its rows (Qwen4Ze::chunk).
    if (width==1 && together && !p->midpoint_ && i==config.ple.layer) {
      ZERO_CHECK(p->batches_.back().hold());
      p->holds_=true;
    }
    if (adjacent) ZERO_CHECK(p->record_adjacent(p->batches_.back(),i,layers));
    else ZERO_CHECK(p->record_layer(p->batches_.back(),i,layers));
    if (!together || i+1==layers || i+1==p->midpoint_) ZERO_CHECK(p->batches_.back().prepare());
  }
  const float epsilon=config.epsilon, base=config.rope_base;
  for (uint32_t at=0;at<headers;++at) {
    const auto local=at%adjacent_steps;
    // The last header of an adjacent graph is for moe_group, which takes both chunks.
    const uint32_t tokens=adjacent?(at+1==headers?adjacent_width:local && local<=adjacent_chunk?1:adjacent_chunk):
                          at==0?width:at<=width?1:at==width+1?projection_width(width):
                          at==width+2?pair.split:width-pair.split;
    const uint32_t start=adjacent?(at/adjacent_steps)*adjacent_chunk+(local?local-1:0):0;
    const uint32_t values[4]{start,tokens,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
    std::memcpy(p->step_.data<uint8_t>()+at*16,values,sizeof values);
  }
  return p;
}

std::span<uint8_t> Qwen4ZePrefill::rows(uint32_t t, uint32_t count) {
  if (t>=width || count>width-t) return {};
  return {rows_.data<uint8_t>()+t*row_bytes_,count*row_bytes_};
}

const void* Qwen4ZePrefill::residual(uint32_t t) const {
  if (t>=width) return nullptr;
  const auto& buffers=adjacent_?adjacent_->halves[t/adjacent_chunk].buffers:buffers_;
  if (adjacent_) t%=adjacent_chunk;
  const auto it=buffers.find("residual");
  if (it==buffers.end()) return nullptr;
  return static_cast<const char*>(it->second->mapped())+size_t(t)*c_.hidden*c_.hc_count*4;
}

Status Qwen4ZePrefill::run(std::span<const uint32_t> tokens, uint32_t position,
                           ZeProfile* profile,const std::function<void()>& yield,
                           std::span<const uint32_t> peer,uint32_t peer_position,const Observer* observer,
                           const std::function<Status()>* arrive) {
  if (arrive && (!holds_ || profile || yield))
    return failure("Qwen4: this prompt graph cannot wait for its engram rows",ErrorCode::internal);
  const bool part=flexible_ && !peer.size() && tokens.size() && tokens.size()<width && tokens.size()%widths.back()==0;
  if (!part && (tokens.size()!=(pair_.peer?pair_.split:width) || peer.size()!=width-tokens.size()))
    return failure("Qwen4: a prompt chunk has a fixed width");
  if ((!gdn_lazy_ && w_.gdn_owed()) || (pair_.peer && pair_.peer->gdn_owed()))
    return failure("Qwen4: unsettled delta-net state",ErrorCode::internal);
  std::memcpy(ids_.mapped(),tokens.data(),tokens.size_bytes());
  uint32_t* step=step_.data<uint32_t>();
  if (adjacent_ && (observer || yield)) return failure("invalid adjacent prompt submission");
  live_=part?uint32_t(tokens.size()):width;
  if (flexible_) {
    step[1]=live_;
    for (const auto* gate:{&*base_gate_,&*dense_gate_,&*sparse_gate_,&*full_gate_,&*merge_gate_,&*list_gate_}) gate->resize(live_);
    ZERO_CHECK(base_gate_->open());
  }
  // Each half of an adjacent graph has its own step header, followed by its tokens' entries.
  const uint32_t rows=adjacent_?adjacent_chunk:uint32_t(tokens.size());
  for (uint32_t first=0;first<tokens.size();first+=rows) {
    uint32_t* header=step+first/rows*adjacent_steps*4;
    header[0]=position+first;
    for (uint32_t t=0;t<rows;++t) header[(t+1)*4]=position+first+t;
  }
  uint32_t end=position+uint32_t(tokens.size());
  if (pair_.peer) {
    std::memcpy(ids_.data<uint32_t>()+pair_.split,peer.data(),peer.size_bytes());
    step[(width+2)*4]=position; step[(width+3)*4]=peer_position;
    for (uint32_t t=0;t<peer.size();++t) step[(pair_.split+t+1)*4]=peer_position+t;
    end=std::max(end,peer_position+uint32_t(peer.size()));
  }
  // All dense gate slots dispatch attn_g8. On each replay set Z before
  // opening the gate, including when a short prompt follows a long one.
  const auto open=[&](ZeGate& dense,const ZeGate& sparse,const ZeGate& full,const ZeGate& merge,const ZeGate& list,
                      uint32_t count,uint32_t last)->Status {
    const bool selects=qwen4_qsa_selects_at(last,c_.indexer_top_k/c_.pool);
    const bool listed=list.used && (selects || qwen4_attn_qsa_early(count,last));
    ZERO_CHECK(listed?list.open():list.close());
    if (listed && !selects) {
      ZERO_CHECK(dense.close());
      ZERO_CHECK(sparse.close());
      ZERO_CHECK(full.close());
      return merge.close();
    }
    if (full.used && qwen4_attn_full_at(last,c_.indexer_top_k/c_.pool)) {
      ZERO_CHECK(dense.close());
      ZERO_CHECK(sparse.close());
      ZERO_CHECK(merge.close());
      return full.open();
    }
    ZERO_CHECK(full.close());
    ZERO_CHECK(listed?merge.close():merge.open());
    const uint32_t runs=dense_segments(0,last+1);
    auto* grids=dense.grids.data<uint32_t>();
    for (uint32_t slot=0;slot<dense.used;++slot) grids[slot*(ZeGate::kStrideBytes/sizeof(uint32_t))+2]=runs;
    return qwen4_qsa_open(dense,sparse,last,c_.indexer_top_k/c_.pool);
  };
  // Each chunk of a pair takes the path of its own last row, as it would alone.
  if (adjacent_) for (uint32_t i=0;i<adjacent_->halves.size();++i) {
    auto& half=adjacent_->halves[i];
    ZERO_CHECK(open(*half.dense,*half.sparse,*half.full,*half.merge,*half.list,adjacent_chunk,position+(i+1)*adjacent_chunk-1));
  } else ZERO_CHECK(open(*dense_gate_,*sparse_gate_,*full_gate_,*merge_gate_,*list_gate_,live_,end-1));
  if (gdn_lazy_) gdn_lazy_->before_decode(position);
  ZERO_CHECK(submit(position,end,profile,yield,observer,arrive));
  if (gdn_lazy_) gdn_lazy_->decoded();
  return {};
}

Status Qwen4ZePrefill::submit(uint32_t position,uint32_t end,ZeProfile* profile,const std::function<void()>& yield,
                              const Observer* observer,const std::function<Status()>* arrive) {
  if (arrive) {
    ZeBatch& batch=batches_.front();
    ZERO_CHECK(batch.start());
    const Status arrived=(*arrive)();
    // Release and drain even when the read failed: the GPU waits for both.
    ZERO_CHECK(batch.release());
    ZERO_CHECK(batch.finish());
    return arrived;
  }
  if (yield) {
    if (!midpoint_ || profile) return failure("invalid prefill layer yield",ErrorCode::internal);
    ZERO_CHECK(batches_.front().run());
    yield();
    return batches_.back().run();
  }
  // A streaming graph shares a single request loop across layers, including
  // on all-hit runs where only completion wakes the host.
  if (!profile) return batches_.size()==1?batches_.front().run():ZeBatch::run_all(batches_);
  // A single token selects distinct experts. Direct row projections leave
  // counts untouched, and a streamed row always uses the cached planes.
  const bool single=width==1;
  if (observer && !single && (batches_.size()!=c_.layers || w_.experts() || pair_.peer))
    return failure("prefill observation needs separate resident layer submissions",ErrorCode::unsupported);
  std::vector<uint32_t> selected;
  if (!single && !counts_.size()) {
    ZERO_ASSIGN(counts,ZeBuffer::create(context_,buffers_.at("counts")->size()));
    counts_=std::move(counts);
  }
  for (size_t layer=0;layer<batches_.size();++layer) {
    auto& batch=batches_[layer];
    ZERO_CHECK(batch.run(true));
    ZERO_ASSIGN(times,batch.timings());
    // One list per resident layer, or two (cached and overflow) when streaming.
    const uint32_t* counts=nullptr;
    if (!single) {
      const auto& scratch=*buffers_.at("counts");
      const auto& source=layer_counts_.empty()?w_.expert_buffer(layer,scratch):scratch;
      if (adjacent_ && layer_counts_.empty() && w_.captures_experts()) {
        const size_t bytes=c_.experts*sizeof(uint32_t);
        ZERO_CHECK(context_.copy(counts_.mapped(),source.mapped(),bytes));
        if (!layer) ZERO_CHECK(context_.copy(counts_.data<uint32_t>()+c_.experts,
            w_.expert_buffer(c_.layers,scratch).mapped(),bytes));
      } else ZERO_CHECK(context_.copy(counts_.mapped(),source.mapped(),counts_.size()));
      counts=counts_.data<uint32_t>();
      if (observer) {
        // The next layer reuses both scratch buffers. Copy only live sparse rows before it runs.
        const auto blocks=c_.indexer_top_k/c_.pool;
        std::span<const uint32_t> cells;
        if (!c_.recurrent[layer] && qwen4_qsa_selects_at(end-1,blocks)) {
          selected.resize(size_t(live_)*qwen4_qsa_row(blocks));
          ZERO_CHECK(context_.copy(selected.data(),buffers_.at("cells")->mapped(),selected.size()*4));
          cells=selected;
        }
        ZERO_CHECK((*observer)(position,uint32_t(layer),live_,{counts,c_.experts},cells));
      }
      if (midpoint_ && layer) counts+=midpoint_*c_.experts;
    }
    uint64_t listed=c_.experts_used;
    uint32_t bound=single && w_.experts()?w_.experts()->list_bound():c_.experts;
    // Each batch of a cache is one layer, with its own arrays of counts.
    if (counts && w_.experts() && !layer_counts_.empty())
      counts=counts_.data<uint32_t>()+layer*prefill_count_words(c_,2*size_t(c_.experts));
    for (size_t i=0;i<times.dispatch_ms.size();++i) {
      const std::string& name=batch.name(i);
      uint64_t bytes=times.dispatch_weight_bytes[i];
      const size_t mark=std::min(name.find('.'),name.size());
      const std::string_view kernel=std::string_view(name).substr(0,mark),suffix=std::string_view(name).substr(mark);
      const bool joint=kernel=="moe_iq4xs_row" || kernel=="moe_iq4xs_joint" || kernel=="moe_iq4xs_joint_rows" ||
                       kernel=="moe_iq4xs_verify" || kernel=="moe_iq4xs_a16";
      const bool down=kernel=="moe_q4k_f16" || kernel=="moe_q4k_row";
      if (counts && w_.experts() && (joint || down)) {
        // A cache's lists are told apart by their labels.
        size_t which=0;
        while (which+1<std::size(expert_list_suffix) && suffix!=expert_list_suffix[which]) ++which;
        const uint32_t* list=counts+which*c_.experts;
        listed=uint64_t(c_.experts-std::count(list,list+c_.experts,0u));
        bound=which?w_.experts()->list_bound():c_.experts;
      } else if (counts && joint) {
        listed=uint64_t(c_.experts-std::count(counts,counts+c_.experts,0u));
        counts+=c_.experts;
      }
      if (joint || down) bytes=bytes*listed/bound;
      ZeCost& cost=(*profile)[name];
      cost.ms+=times.dispatch_ms[i];
      cost.weight_bytes+=bytes;
    }
  }
  return {};
}
}
