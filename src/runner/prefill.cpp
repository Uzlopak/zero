// Creation and execution of the batched prompt graph.
#include "runner/prefill.hpp"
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
    bool vision_server,Pair pair) {
  const uint32_t tile=(vision || pair.peer) && width>1?projection_width(width):width;
  ZERO_CHECK(check(config,layers,positions,tile,wider));
  auto p=std::unique_ptr<Qwen4ZePrefill>(new Qwen4ZePrefill(context,weights,config,width));
  p->taps_=taps;
  p->vision_=vision;
  if (pair.peer && (!nvfp4 || !wider || vision || taps || pair.split<8 || pair.split>=width || width-pair.split<8 ||
                    pair.peer==&weights || weights.experts() || pair.peer->experts()))
    return failure("invalid paired prompt graph");
  p->pair_=pair;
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
    for (const char* name:{"hc_down_q8","hc_up_mix_row","q8_xmx_row","dense_q5k_row","moe_router_decode","moe_router_block","f16_pack","moe_iq4xs_row","moe_q4k_row"}) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
      p->kernels_.emplace(name,std::move(kernel));
    }
  }
  if (config.hidden==2048 && config.value_heads==32) {
    ZERO_ASSIGN(rates,Qwen4ZeKernel::load(context,directory,"gdn_rates"));
    p->kernels_.emplace("gdn_rates",std::move(rates));
    if (width%32==0 && !pair.peer && !taps && !vision) {
      ZERO_ASSIGN(pack,Qwen4ZeKernel::load(context,directory,"hc_up_mix_pack16"));
      p->kernels_.emplace("hc_up_mix_pack16",std::move(pack));
    }
  }
  if (config.key_heads==16 && config.value_heads==32) {
    const auto name=gdn_dispatch(width).kernel;
    ZERO_ASSIGN(recurrence,Qwen4ZeKernel::load(context,directory,name));
    p->kernels_.emplace(name,std::move(recurrence));
  }
  for (const char* name:{"embed_q5k","hc_norm","hc_pack_f32","hc_down_q8_m32","hc_up_mix_batch","hc_up_mix_batch16","hc_combine","dense_q5k_f16_tiled",
       "q16_pack","q8_xmx_a16","conv","gdn","gdn_out_q16","attn_prep","attn_g8","attn_merge_q16_compact","moe_router_batch",
       "moe_top","moe_group","moe_tile_f16","moe_iq4xs_joint","moe_tile_a16","moe_iq4xs_a16","moe_q4k_f16",
       "f16_pack_tiled","moe_sum",p->ple_decoder_,"ple_bf16_batch","ple_bf16_wide","ple_gate","ple_conv_m","ple_accept",
       "qsa_keys","qsa_score","qsa_select","attn_qsa"}) {
    const std::string_view op=name;
    auto binary=qwen4_kv_kernel(op,nvfp4);
    if (vision && (op=="attn_prep" || op=="qsa_keys"))
      binary="vision_"+binary;
    if (vision && nvfp4 && (op=="attn_g8" || op=="attn_qsa"))
      binary="vision_"+std::string(op)+"_rows8_nvfp4";
    if (p->qsa_pair_ && op=="qsa_score") binary="qsa_score_nvfp4_pair";
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,binary.c_str()));
    p->kernels_.emplace(name,std::move(kernel));
  }
  if (width>=128 && !weights.experts() && config.experts_used==8) {
    ZERO_ASSIGN(fused,Qwen4ZeKernel::load(context,directory,"moe_hc_pack"));
    p->kernels_.emplace("moe_hc_pack",std::move(fused));
  }
  p->row_bytes_=size_t(config.ple.heads())*engram.row_bytes();
  if (weights.experts() && weights.captures_experts()) {
    ZERO_ASSIGN(log,Qwen4ZeKernel::load(context,directory,"route_log"));
    p->kernels_.emplace("route_log",std::move(log));
  }
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(p->ids_,width*4));
  ZERO_CHECK(host(p->step_,(width+(pair.peer?4:2))*16));
  ZERO_CHECK(host(p->rows_,width*p->row_bytes_));
  ZERO_ASSIGN(dense,ZeGate::create(context));
  p->dense_gate_.emplace(std::move(dense));
  ZERO_ASSIGN(sparse,ZeGate::create(context,false,qwen4_qsa_gate_slots));
  p->sparse_gate_.emplace(std::move(sparse));
  p->stride_=std::max(1u,positions/config.pool);

  // Allow a short tail to share the largest graph even in a tight context.
  p->capacity_=wider?wider->capacity():std::max(projection_width(width),std::min({positions/8*8,tile+64,widths.front()}));
  const size_t m=p->capacity_, hidden=config.hidden, wide=hidden*config.hc_count, d=config.head_dim;
  const size_t channels=size_t(2)*config.key_heads*config.state_size+config.inner, vh=config.value_heads;
  const bool stream=weights.experts()!=nullptr;
  // A queue per layer and width costs several GiB at four slots. Keep activity
  // capture on its original schedule since it supplies separate count buffers.
  // Dynamic visual widths borrow their lender's per-layer counts layout.
  const bool grouped=group_layers(weights.paged_state(),weights.captures_experts(),nvfp4,
                                  wider ? !wider->layer_counts_.empty() : vision_server);
  const bool together=single_batch(width,stream,grouped);
  const bool per_layer=stream || grouped;
  const size_t lists=config.experts*(stream?2u:1u);
  const std::pair<const char*,size_t> sizes[]{
      {"residual",m*wide},{"block",m*hidden},{"norms",m*config.hc_count},{"low",m*(config.hc_rank+16)},
      {"mixed",m*hidden},{"qkv",m*channels},{"z",m*config.inner},{"beta",m*vh},{"alpha",m*vh},{"conv",m*channels},
      {"delta",m*config.inner},{"qg",m*2*d*config.heads},{"k",m*d*config.kv_heads},
      {"v",m*d*config.kv_heads},{"q",m*d*config.heads},{"partials",std::min<size_t>(m,qwen4_attn_slice)*config.heads*qwen4_attn_segments*(d+2)},
      {"index_q",m*qwen4_qsa_heads*qwen4_qsa_width},{"index_k",m*qwen4_qsa_width},{"scores",m*p->stride_},
      {"cells",m*qwen4_qsa_row(config.indexer_top_k/config.pool)},
      {"logits",m*config.experts},{"routes",m*2*config.experts_used},
      {"gate_sum",m*16},{"counts",lists*(per_layer?layers:1)},{"order",lists*m},
      {"outputs",m*config.experts_used*hidden},{"s_gate",m*config.shared_width},{"s_up",m*config.shared_width},
      {"shared",m*hidden},{"embedding",m*hidden},{"key",m*wide},{"key_normed",m*wide},{"value",m*hidden},
      {"query",m*wide},{"ple_gated",m*wide},{"ple_normed",m*wide},
      // The first expert layer needs 16 dwords of INT16 values and one FP32 scale per 32
      // channels. Later layers reuse this space for FP16. Each list pads to a multiple of eight entries.
      {"x16",m*hidden/2},{"x16lo",m*hidden/2},{"starts",lists},
      {"x16_tiles",(m*config.experts_used+8*config.experts)*hidden/32*17},
      {"slot_tiles",(m*config.experts_used+8*config.experts)*config.expert_width/2},
      // INT16 tiles used by attention and the dense projections.
      {"wide16",m*wide/2}};
  // Kernels that address a buffer with 32-bit offsets (stateful addressing): the attention kernels, the batched
  // expert kernels (tiles and outputs), hyper-connection buffers, and f16_pack.
  for (const auto& [name,count]:sizes) {
    const std::string_view buffer=name;
    const bool stateful=buffer=="q" || buffer=="partials" || buffer=="cells"
        || buffer=="x16_tiles" || buffer=="slot_tiles" || buffer=="outputs"
        || buffer=="mixed" || buffer=="x16" || buffer=="x16lo" || buffer=="wide16"
        || buffer=="shared" || buffer=="gate_sum" || buffer=="routes"
        || buffer=="key_normed" || buffer=="residual" || buffer=="norms" || buffer=="block" || buffer=="low";
    if (stateful && count*4>UINT32_MAX)
      return failure("Qwen4: prefill buffer "+std::string(name)+" must stay under 4 GB for the stateful kernels");
  }
  // Activations are scratch within a chunk, and chunks run one at a time: all widths share them.
  if (wider) p->buffers_=wider->buffers_;
  else for (const auto& [name,count]:sizes) {
    ZERO_ASSIGN(buffer,weights.zeros(count*4));
    p->buffers_[name]=buffer;
  }

  ZERO_ASSIGN(table,weights.packed("token_embd.weight",GgufType::Q5_K,config.vocab,config.hidden));
  // Both lists bind this sequence's existing activations. Submit them
  // together unless the scheduler offers a bounded decode window.
  p->midpoint_=midpoint(width,layers,stream,grouped && nvfp4);
  p->batches_.reserve(together?(p->midpoint_?2:1):layers);
  for (uint32_t i=0;i<layers;++i) {
    if (per_layer) {
      const size_t bytes=lists*4;
      ZERO_ASSIGN(view,ZeBuffer::view(*p->buffers_.at("counts"),i*bytes,bytes));
      p->layer_counts_.push_back(std::move(view));
    }
    if (!together || !i || i==p->midpoint_) {
      const auto count=!together?1u:(p->midpoint_ && !i?p->midpoint_:layers-i);
      ZERO_ASSIGN(batch,ZeBatch::create(context,(40*width+64)*count,stream));
      p->batches_.push_back(std::move(batch));
    }
    if (!i)
      ZERO_CHECK(p->batches_.back().add("embedding",p->kernels_.at("embed_q5k").kernel,{config.hidden/128,width,1},
          {128,1,1},{p->ids_,ZeArg(*table).reads(table->size()/config.vocab*width),*p->buffers_.at("residual"),
           ZeArg::u32(config.hidden),ZeArg::u32(config.hc_count),ZeArg::u32(config.vocab)}));
    if (!i && vision)
      ZERO_CHECK(p->batches_.back().add("vision_embed",p->kernels_.at("vision_embed").kernel,{config.hidden/128,width,1},
          {128,1,1},{*p->buffers_.at("residual"),vision->embeddings,vision->positions,p->step_,
          ZeArg::u32(config.hidden),ZeArg::u32(config.hc_count)}));
    ZERO_CHECK(p->record_layer(p->batches_.back(),i,layers));
    if (!together || i+1==layers || i+1==p->midpoint_) ZERO_CHECK(p->batches_.back().prepare());
  }
  const float epsilon=config.epsilon, base=config.rope_base;
  for (uint32_t at=0;at<width+(pair.peer?4:2);++at) {
    const uint32_t tokens=at==0?width:at<=width?1:at==width+1?projection_width(width):
                          at==width+2?pair.split:width-pair.split;
    const uint32_t values[4]{0,tokens,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
    std::memcpy(p->step_.data<uint8_t>()+at*16,values,sizeof values);
  }
  return p;
}

std::span<uint8_t> Qwen4ZePrefill::rows(uint32_t t) {
  if (t>=width) return {};
  return {rows_.data<uint8_t>()+t*row_bytes_,row_bytes_};
}

const void* Qwen4ZePrefill::residual(uint32_t t) const {
  const auto it=buffers_.find("residual");
  if (it==buffers_.end() || t>=width) return nullptr;
  return static_cast<const char*>(it->second->mapped())+size_t(t)*c_.hidden*c_.hc_count*4;
}

Status Qwen4ZePrefill::run(std::span<const uint32_t> tokens, uint32_t position,
                           ZeProfile* profile,const std::function<void()>& yield,
                           std::span<const uint32_t> peer,uint32_t peer_position,const Observer* observer) {
  if (tokens.size()!=(pair_.peer?pair_.split:width) || peer.size()!=width-tokens.size())
    return failure("Qwen4: a prompt chunk has a fixed width");
  std::memcpy(ids_.mapped(),tokens.data(),tokens.size_bytes());
  uint32_t* step=step_.data<uint32_t>();
  step[0]=position;
  for (uint32_t t=0;t<tokens.size();++t) step[(t+1)*4]=position+t;
  uint32_t end=position+uint32_t(tokens.size());
  if (pair_.peer) {
    std::memcpy(ids_.data<uint32_t>()+pair_.split,peer.data(),peer.size_bytes());
    step[(width+2)*4]=position; step[(width+3)*4]=peer_position;
    for (uint32_t t=0;t<peer.size();++t) step[(pair_.split+t+1)*4]=peer_position+t;
    end=std::max(end,peer_position+uint32_t(peer.size()));
  }
  // All dense gate slots dispatch attn_g8. On each replay set Z before
  // opening the gate, including when a short prompt follows a long one.
  const uint32_t runs=dense_segments(0,end);
  auto* grids=dense_gate_->grids.data<uint32_t>();
  for (uint32_t slot=0;slot<dense_gate_->used;++slot)
    grids[slot*(ZeGate::kStrideBytes/sizeof(uint32_t))+2]=runs;
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,end-1,c_.indexer_top_k/c_.pool));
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
      ZERO_CHECK(context_.copy(counts_.mapped(),source.mapped(),counts_.size()));
      counts=counts_.data<uint32_t>();
      if (observer) {
        // The next layer reuses both scratch buffers. Copy only live sparse rows before it runs.
        const auto blocks=c_.indexer_top_k/c_.pool;
        std::span<const uint32_t> cells;
        if (!c_.recurrent[layer] && qwen4_qsa_selects_at(end-1,blocks)) {
          selected.resize(size_t(width)*qwen4_qsa_row(blocks));
          ZERO_CHECK(context_.copy(selected.data(),buffers_.at("cells")->mapped(),selected.size()*4));
          cells=selected;
        }
        ZERO_CHECK((*observer)(position,uint32_t(layer),width,{counts,c_.experts},cells));
      }
      if (midpoint_ && layer) counts+=midpoint_*c_.experts;
    }
    uint64_t listed=c_.experts_used;
    uint32_t bound=single && w_.experts()?w_.experts()->capacity():c_.experts;
    bool cached=false;
    for (size_t i=0;i<times.dispatch_ms.size();++i) {
      const std::string& name=batch.name(i);
      uint64_t bytes=times.dispatch_weight_bytes[i];
      const bool joint=name=="moe_iq4xs_row" || name=="moe_iq4xs_joint" ||
                       name=="moe_iq4xs_verify" || name=="moe_iq4xs_a16";
      if (joint && counts) {
        bound=cached?w_.experts()->capacity():c_.experts;
        if (w_.experts()) cached=!cached;
        listed=uint64_t(c_.experts-std::count(counts,counts+c_.experts,0u));
        counts+=c_.experts;
      }
      if (joint || name=="moe_q4k_f16" || name=="moe_q4k_row") bytes=bytes*listed/bound;
      ZeCost& cost=(*profile)[name];
      cost.ms+=times.dispatch_ms[i];
      cost.weight_bytes+=bytes;
    }
  }
  return {};
}
}
