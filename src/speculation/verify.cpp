// Creation and execution of the verify trunk and its commit.
#include "speculation/verify.hpp"
#include "speculation/gdn_pending.hpp"
#include "runner/prefill.hpp"
#include "layers/ple.hpp"
#include "layers/attn.hpp"
#include "runner/model_sampler.hpp"
#include "runner/sampling.hpp"
#include "runner/grammar.hpp"

#include <algorithm>
#include <cstdlib>
#include <bit>
#include <cstring>

namespace zero {
Result<std::unique_ptr<Qwen4ZeVerify>> Qwen4ZeVerify::create(ZeContext& context, const std::string& directory,
    Qwen4ZeWeights& weights, const Qwen4Config& config, const Qwen4Engram& engram, uint32_t positions, uint32_t width,
    bool nvfp4, const Qwen4ZeTaps* taps,std::span<const SegmentSpec> segments,Mode mode,Qwen4ZePrefill* packed,
    ZeArena* joint_scratch) {
  const bool prefix_only=mode==Mode::prefix;
  const bool visual=packed && packed->vision_;
  if (packed && (prefix_only || (!nvfp4 && !visual) || &packed->w_!=&weights || packed->width!=max_width ||
                 (visual && !segments.empty())))
    return failure("Qwen4: incompatible packed verification graph");
  if (prefix_only && !segments.empty()) return failure("Qwen4: a prompt prefix requires one sequence");
  if (joint_scratch && segments.empty()) return failure("Qwen4: joint scratch requires a segmented verifier");
  if (width<2 || width>max_width) return failure("Qwen4: unsupported verify width");
  auto v=std::unique_ptr<Qwen4ZeVerify>(new Qwen4ZeVerify(context,weights,config,width));
  if (joint_scratch) v->scratch_arena_=joint_scratch;
  else if(!segments.empty() || prefix_only || visual) {
    ZERO_ASSIGN(arena,ZeArena::create(context,(prefix_only || packed)?size_t(8)<<20:size_t(64)<<20));
    v->private_arena_.emplace(std::move(arena));
    v->scratch_arena_=&*v->private_arena_;
  }
  if(!segments.empty()) ZERO_CHECK(v->initialize_segments(directory,segments));
  v->taps_=taps;
  v->ple_decoder_=qwen4_ple_decoder(engram.type());
  const bool exact=prefix_only && taps;
  if (exact) {
    ZERO_ASSIGN(router,Qwen4ZeKernel::load(context,directory,"moe_router_decode"));
    v->kernels_.emplace("moe_router_decode",std::move(router));
  }
  const bool direct=exact && config.key_heads==16 && config.value_heads==32 && config.state_size==128;
  if (direct) {
    ZERO_ASSIGN(tiled,Qwen4ZeKernel::load(context,directory,"gdn_prefill"));
    v->kernels_.emplace("gdn_prefill",std::move(tiled));
  } else if (segments.empty()) {
    ZERO_ASSIGN(pending,weights.pending_gdn(directory,config));
    v->pending_=pending;
  }
  for (const char* name:{"embed_q5k","hc_norm","hc_down_verify","hc_up_q6k_m8","hc_mix","hc_combine","dense_q5k_gdn_verify",
       "dense_proj_q8_m8","shared_down_verify","dense_q6k_m8","conv","gdn_out_sigmoid","conv_commit","attn_prep","attn_g8",
       "attn_merge","dense_bf16_verify","moe_router_m8","moe_top","moe_iq4xs_m8","moe_q4k_m8","swiglu","moe_sum",
       "moe_combine_decode",v->ple_decoder_,"ple_gate","ple_conv_batch","ple_accept","head_choice","sample","qsa_keys","qsa_score","qsa_select","attn_qsa"}) {
    const std::string_view key(name);
    if (prefix_only && (key=="sample" || key=="head_choice")) continue;
    if (direct && key=="conv_commit") continue;
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,qwen4_kv_kernel(name,nvfp4).c_str()));
    v->kernels_.emplace(name,std::move(kernel));
  }
  v->row_bytes_=size_t(config.ple.heads())*engram.row_bytes();
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(v->ids_,width*4));
  ZERO_CHECK(host(v->step_,(width+2)*16));
  ZERO_CHECK(host(v->commit_step_,16));
  ZERO_CHECK(host(v->rows_,width*v->row_bytes_));
  if (!prefix_only) {
    ZERO_CHECK(host(v->picks_,width*64));
    ZERO_CHECK(host(v->params_,width*16));
    ZERO_CHECK(host(v->sampled_,width*16));
    ZERO_ASSIGN(gate,ZeGate::create(context,false,16*(Qwen4ZeGrammar::variants+1)));
    v->sample_gate_.emplace(std::move(gate));
  }
  const char* routes=std::getenv("ZERO_ZE_ROUTES");
  if (routes && std::string_view(routes)=="1") {  // a measurement: every layer's routes of the last run, read with route_log()
    ZERO_ASSIGN(log,Qwen4ZeKernel::load(context,directory,"route_log"));
    v->kernels_.emplace("route_log",std::move(log));
    v->route_log_.emplace();
    ZERO_CHECK(host(*v->route_log_,size_t(config.layers)*width*2*config.experts_used*4));
  }
  // The sampler records 16 gated passes over all rows. Sparse attention gates one layer at a time.
  ZERO_ASSIGN(dense,ZeGate::create(context));
  v->dense_gate_.emplace(std::move(dense));
  ZERO_ASSIGN(sparse,ZeGate::create(context,false,std::max(qwen4_qsa_gate_slots,16*width+64)));
  v->sparse_gate_.emplace(std::move(sparse));
  v->stride_=std::max(1u,positions/config.pool);

  const size_t m=width, hidden=config.hidden, wide=hidden*config.hc_count, d=config.head_dim;
  const size_t acts=m*config.experts_used*config.expert_width;
  const std::pair<const char*,size_t> sizes[]{
      {"residual",m*wide},{"block",m*hidden},{"normed",m*wide},{"low",m*(config.hc_rank+config.hc_count)},
      {"gate",m*wide},{"mixed",m*hidden},{"norms",m*config.hc_count},{"z",m*config.inner},{"beta",m*config.value_heads},
      {"delta",m*config.inner},{"gated",m*config.inner},{"qg",m*2*d*config.heads},{"k",m*d*config.kv_heads},
      {"v",m*d*config.kv_heads},{"q",m*d*config.heads},{"partials",m*config.heads*qwen4_attn_segments*(d+2)},
      {"index_q",m*qwen4_qsa_heads*qwen4_qsa_width},{"index_k",m*qwen4_qsa_width},{"scores",m*v->stride_},
      {"cells",m*qwen4_qsa_row(config.indexer_top_k/config.pool)},
      {"attended",m*d*config.heads},{"logits",m*config.experts},{"routes",m*2*config.experts_used},
      {"gate_sum",m*16},{"e_act",acts},{"outputs",m*config.experts_used*hidden},{"s_gate",m*config.shared_width},
      {"s_up",m*config.shared_width},{"s_act",m*config.shared_width},{"shared",m*hidden},{"embedding",m*hidden},
      {"key",m*wide},{"value",m*hidden},{"ple_gated",m*wide},
      {"ple_normed",m*wide}};
  for (const auto& [name,count]:sizes) {
    if (packed && packed->buffers_.contains(name)) v->buffers_[name]=packed->buffers_.at(name);
    else ZERO_CHECK(v->scratch(name,count));
  }
  if (!packed) {
    const size_t channels=(2*config.key_heads+config.value_heads)*config.state_size;
    if (direct) ZERO_CHECK(v->scratch("qkv",m*channels));
    ZERO_CHECK(v->scratch("conv",m*channels));
    ZERO_CHECK(v->scratch("alpha",m*config.value_heads));
  }
  if (!prefix_only) {
    ZERO_CHECK(v->scratch("vocab_logits",m*config.vocab));
    ZERO_CHECK(v->scratch("vocab_partials",m*((config.vocab+1023)/1024*2)));
    ZERO_CHECK(v->scratch("sample_partials",m*((config.vocab+kSampleChunk-1)/kSampleChunk)*kSampleBins));
  }

  // A layer records at most 48 + 6 * width dispatches; embeddings, head and sampler together under 80.
  // The commit records one per delta-net layer and one more.
  ZERO_ASSIGN(trunk,ZeBatch::create(context,(50+6*width)*config.layers+80,weights.experts()!=nullptr));
  v->trunk_.emplace(std::move(trunk));
  ZERO_ASSIGN(commit,ZeBatch::create(context,(config.layers+8)*uint32_t(std::max<size_t>(1,segments.size()))));
  v->commit_.emplace(std::move(commit));
  ZERO_ASSIGN(table,weights.packed("token_embd.weight",GgufType::Q5_K,config.vocab,config.hidden));
  ZERO_CHECK(v->trunk_->add("embedding",v->kernels_.at("embed_q5k").kernel,{config.hidden/32,width,1},{32,1,1},
      {v->ids_,ZeArg(*table).reads(table->size()/config.vocab*width),*v->buffers_.at("residual"),ZeArg::u32(config.hidden),
       ZeArg::u32(config.hc_count),ZeArg::u32(config.vocab)}));
  for (uint32_t i=0;i<config.layers;++i) {
    // The GPU runs the layers before the engram while the host reads its rows.
    if (i==config.ple.layer) ZERO_CHECK(v->trunk_->hold());
    if (packed) ZERO_CHECK(packed->record_layer(*v->trunk_,i,config.layers,v.get()));
    else ZERO_CHECK(v->record_layer(*v->trunk_,i));
  }
  if (!prefix_only) ZERO_CHECK(v->record_head(*v->trunk_));
  for(uint32_t s=0;s<v->segments_.size();++s)ZERO_CHECK(v->record_segment_sample(s));
  ZERO_CHECK(v->trunk_->prepare());
  ZERO_CHECK(v->commit_->prepare());
  const float epsilon=config.epsilon, base=config.rope_base;
  for (uint32_t at=0;at<=width+1;++at) {
    const uint32_t values[4]{0,at==0?width:at<=width?1:max_width,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
    std::memcpy(v->step_.data<uint8_t>()+at*16,values,sizeof values);
  }
  const uint32_t values[4]{0,1,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
  std::memcpy(v->commit_step_.mapped(),values,sizeof values);
  return v;
}
}
