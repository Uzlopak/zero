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
  if (!width || width%8 || width>widths.front() || (wider && wider->capacity()<width))
    return failure("Qwen4: unsupported chunk width");
  if (!layers || layers>config.layers || !positions) return failure("Qwen4: a prompt graph needs layers and positions");
  // The batched kernels' fixed shapes: one Q6_K block of low rank, four streams, moe_group's one work-group of
  // experts and sixteen choices, and the tiles of the matrix products.
  const uint64_t channels=(2ull*config.key_heads+config.value_heads)*config.state_size;
  if (config.hc_rank!=256 || config.hc_count!=4 || config.hidden%256 || config.experts>1024 || config.experts_used>16 ||
      config.expert_width%128 || channels%128 || config.inner%128)
    return failure("Qwen4: unsupported batched layer shape");
  // The lent buffers hold one score per block, so the lender must have sized them for as many positions.
  if (wider && (&wider->c_!=&config || wider->stride_!=std::max(1u,positions/config.pool)))
    return failure("Qwen4: chunk widths of one model share their buffers");
  return {};
}

Result<std::unique_ptr<Qwen4ZePrefill>> Qwen4ZePrefill::create(ZeContext& context, const std::string& directory,
    Qwen4ZeWeights& weights, const Qwen4Config& config, uint32_t layers, const Qwen4Engram& engram, uint32_t positions,
    uint32_t width, const Qwen4ZePrefill* wider, bool nvfp4, const Qwen4ZeTaps* taps, bool qsa_pair, bool precise_prefill) {
  ZERO_CHECK(check(config,layers,positions,width,wider));
  auto p=std::unique_ptr<Qwen4ZePrefill>(new Qwen4ZePrefill(context,weights,config,width));
  if (wider && wider->precise_prefill_!=precise_prefill)
    return failure("Qwen4: shared prefill graphs need the same activation precision");
  p->precise_prefill_=precise_prefill;
  p->taps_=taps;
  p->ple_decoder_=qwen4_ple_decoder(engram.type());
  p->qsa_pair_=qsa_pair && nvfp4 && width>=128;
  if (config.hidden==2048 && config.value_heads==32) {
    ZERO_ASSIGN(rates,Qwen4ZeKernel::load(context,directory,"gdn_rates"));
    p->kernels_.emplace("gdn_rates",std::move(rates));
  }
  for (const char* name:{"embed_q5k","hc_norm","hc_norm_f16_tile32","dense_q8_f16_tile32","hc_up_mix_batch","hc_up_mix_batch16","hc_combine","hc_combine_norm_tile32","dense_q5k_f16_tiled",
       precise_prefill?"q16_pack":"q8_pack",precise_prefill?"q8_xmx_a16":"q8_xmx","conv","gdn",
       precise_prefill?"gdn_out_q16":"gdn_out_sigmoid","attn_prep","attn_g8",
       precise_prefill?"attn_merge_q16_compact":"attn_merge_live","moe_router_batch",
       "moe_top","moe_group","moe_tile_f16","moe_iq4xs_joint","moe_q4k_f16","f16_pack_tiled","moe_sum",p->ple_decoder_,"ple_bf16_batch","ple_bf16_wide","ple_gate","ple_conv_m","ple_accept",
       "qsa_keys","qsa_score","qsa_select","attn_qsa"}) {
    const auto binary=p->qsa_pair_ && std::string_view(name)=="qsa_score" ? "qsa_score_nvfp4_pair"
        : qwen4_kv_kernel(name,nvfp4);
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,binary.c_str()));
    p->kernels_.emplace(name,std::move(kernel));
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
  ZERO_CHECK(host(p->step_,(width+2)*16));
  ZERO_CHECK(host(p->rows_,width*p->row_bytes_));
  ZERO_ASSIGN(dense,ZeGate::create(context));
  p->dense_gate_.emplace(std::move(dense));
  ZERO_ASSIGN(sparse,ZeGate::create(context,false,qwen4_qsa_gate_slots));
  p->sparse_gate_.emplace(std::move(sparse));
  p->stride_=std::max(1u,positions/config.pool);

  // Allow a short tail to share the largest graph even in a tight context.
  p->capacity_=wider?wider->capacity():std::max(width,std::min({positions/8*8,width+64,widths.front()}));
  const size_t m=p->capacity_, hidden=config.hidden, wide=hidden*config.hc_count, d=config.head_dim;
  const size_t channels=size_t(2)*config.key_heads*config.state_size+config.inner, vh=config.value_heads;
  const auto packed=[&](size_t rows, size_t k) { return rows*(k/32+k/4); };
  const size_t lists=config.experts*(weights.experts()?2u:1u);
  const std::pair<const char*,size_t> sizes[]{
      {"residual",m*wide},{"block",m*hidden},{"norms",m*config.hc_count},{"low",m*(config.hc_rank+16)},
      {"mixed",m*hidden},{"qkv",m*channels},{"z",m*config.inner},{"beta",m*vh},{"alpha",m*vh},{"conv",m*channels},
      {"delta",m*config.inner},{"gated",m*config.inner},{"qg",m*2*d*config.heads},{"k",m*d*config.kv_heads},
      {"v",m*d*config.kv_heads},{"q",m*d*config.heads},{"partials",std::min<size_t>(m,qwen4_attn_slice)*config.heads*qwen4_attn_segments*(d+2)},
      {"index_q",m*qwen4_qsa_heads*qwen4_qsa_width},{"index_k",m*qwen4_qsa_width},{"scores",m*p->stride_},
      {"cells",m*qwen4_qsa_row(config.indexer_top_k/config.pool)},
      {"attended",m*d*config.heads},{"logits",m*config.experts},{"routes",m*2*config.experts_used},
      {"gate_sum",m*16},{"counts",lists*(weights.experts()?layers:1)},{"order",lists*m},
      {"outputs",m*config.experts_used*hidden},{"s_gate",m*config.shared_width},{"s_up",m*config.shared_width},
      {"shared",m*hidden},{"embedding",m*hidden},{"key",m*wide},{"key_normed",m*wide},{"value",m*hidden},
      {"query",m*wide},{"ple_gated",m*wide},{"ple_normed",m*wide},
      // int8 activations: of the layer input (shared by its projections), and of one other matrix input.
      {"x8",packed(m,hidden)},{"wide8",packed(m,std::max<size_t>(config.inner,d*config.heads))},
      // FP16 activations: of the layer input with their rounding errors; and per expert list (moe_tile_f16),
      // each list rounded up to tiles of 8 entries, of the layer input and of every routed slot.
      {"x16",m*hidden/2},{"x16lo",m*hidden/2},{"starts",lists},
      {"x16_tiles",(m*config.experts_used+8*config.experts)*hidden/2},
      {"slot_tiles",(m*config.experts_used+8*config.experts)*config.expert_width/2},
      // FP16 value and rounding error of the normed residual streams, for hc_down.
      {"wide16",m*wide/2},{"wide16lo",m*wide/2}};
  // The HC down projection finishes before the batched Q8_0 projections.
  // Its high plane can hold 32 signed words and one FP32 scale per 32 channels.
  const size_t widest=std::max<size_t>({hidden,config.inner,d*config.heads,config.shared_width});
  if (precise_prefill && (d!=256 || config.state_size!=128 || config.inner%256 || config.shared_width%256 ||
                          widest/32*17>wide/2))
    return failure("Qwen4: unsupported precise prefill width",ErrorCode::unsupported);
  // Kernels that address a buffer with 32-bit offsets (stateful addressing): the attention kernels, the batched
  // expert kernels (tiles and outputs), dense_q8_f16_tile32 on the hyper-connection down projection, and f16_pack.
  for (const auto& [name,count]:sizes) {
    const std::string_view buffer=name;
    const bool stateful=buffer=="q" || buffer=="partials" || buffer=="cells"
        || buffer=="x16_tiles" || buffer=="slot_tiles" || buffer=="outputs"
        || buffer=="mixed" || buffer=="x16" || buffer=="x16lo";
    if (count*4>UINT32_MAX && (stateful || buffer=="wide16" || buffer=="wide16lo" || buffer=="low"))
      return failure("Qwen4: prefill buffer "+std::string(name)+" must stay under 4 GB for the stateful kernels");
  }
  // Activations are scratch within a chunk, and chunks run one at a time: all widths share them.
  if (wider) p->buffers_=wider->buffers_;
  else for (const auto& [name,count]:sizes) {
    // The fused kernels write packed tiles in wide16, bypassing both FP32 intermediates.
    const std::string_view key=name;
    if (precise_prefill && (key=="x8" || key=="wide8" || key=="attended" || key=="gated")) continue;
    ZERO_ASSIGN(buffer,weights.zeros(count*4));
    p->buffers_[name]=buffer;
  }

  ZERO_ASSIGN(table,weights.packed("token_embd.weight",GgufType::Q5_K,config.vocab,config.hidden));
  const bool stream=weights.experts()!=nullptr;
  p->batches_.reserve(stream?1:layers);
  for (uint32_t i=0;i<layers;++i) {
    if (stream) {
      const size_t bytes=lists*4;
      ZERO_ASSIGN(view,ZeBuffer::view(*p->buffers_.at("counts"),i*bytes,bytes));
      p->layer_counts_.push_back(std::move(view));
    }
    if (!stream || !i) {
      ZERO_ASSIGN(batch,ZeBatch::create(context,(40*width+64)*(stream?layers:1),stream));
      p->batches_.push_back(std::move(batch));
    }
    if (!i)
      ZERO_CHECK(p->batches_.back().add("embedding",p->kernels_.at("embed_q5k").kernel,{config.hidden/128,width,1},
          {128,1,1},{p->ids_,ZeArg(*table).reads(table->size()/config.vocab*width),*p->buffers_.at("residual"),
           ZeArg::u32(config.hidden),ZeArg::u32(config.hc_count),ZeArg::u32(config.vocab)}));
    ZERO_CHECK(p->record_layer(p->batches_.back(),i,layers));
    if (!stream || i+1==layers) ZERO_CHECK(p->batches_.back().prepare());
  }
  const float epsilon=config.epsilon, base=config.rope_base;
  for (uint32_t at=0;at<width+2;++at) {
    const uint32_t tokens=at==0?width:at<=width?1:width*config.experts_used;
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
                           ZeProfile* profile) {
  if (tokens.size()!=width) return failure("Qwen4: a prompt chunk has a fixed width");
  std::memcpy(ids_.mapped(),tokens.data(),width*4);
  uint32_t* step=step_.data<uint32_t>();
  step[0]=position;
  for (uint32_t t=0;t<width;++t) step[(t+1)*4]=position+t;
  if (precise_prefill_) {
    // All dense gate slots dispatch attn_g8. On each replay set Z before
    // opening the gate, including when a short prompt follows a long one.
    const uint32_t runs=dense_segments(position,width);
    auto* grids=dense_gate_->grids.data<uint32_t>();
    for (uint32_t slot=0;slot<dense_gate_->used;++slot)
      grids[slot*(ZeGate::kStrideBytes/sizeof(uint32_t))+2]=runs;
  }
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,position+width-1,c_.indexer_top_k/c_.pool));
  // A streaming graph shares a single request loop across layers, including
  // on all-hit runs where only completion wakes the host.
  if (!profile) return w_.experts()?batches_.front().run():ZeBatch::run_all(batches_);
  if (!counts_.size()) {
    ZERO_ASSIGN(counts,ZeBuffer::create(context_,buffers_.at("counts")->size()));
    counts_=std::move(counts);
  }
  for (size_t layer=0;layer<batches_.size();++layer) {
    auto& batch=batches_[layer];
    ZERO_CHECK(batch.run(true));
    ZERO_ASSIGN(times,batch.timings());
    // Streaming profiles need both remapped lists for every layer in this
    // submission. The activity buffer only holds the original logical counts.
    const auto& scratch=*buffers_.at("counts");
    const auto& source=w_.experts()?scratch:w_.expert_buffer(layer,scratch);
    ZERO_CHECK(context_.copy(counts_.mapped(),source.mapped(),counts_.size()));
    const uint32_t* counts=counts_.data<uint32_t>();
    uint64_t listed=0;
    uint32_t bound=c_.experts;
    bool cached=false;
    for (size_t i=0;i<times.dispatch_ms.size();++i) {
      const std::string& name=batch.name(i);
      uint64_t bytes=times.dispatch_weight_bytes[i];
      if (name=="moe_iq4xs_joint") {
        bound=cached?w_.experts()->capacity():c_.experts;
        if (w_.experts()) cached=!cached;
        listed=uint64_t(c_.experts-std::count(counts,counts+c_.experts,0u));
        counts+=c_.experts;
      }
      if (name=="moe_iq4xs_joint" || name=="moe_q4k_f16") bytes=bytes*listed/bound;
      ZeCost& cost=(*profile)[name];
      cost.ms+=times.dispatch_ms[i];
      cost.weight_bytes+=bytes;
    }
  }
  return {};
}
}
