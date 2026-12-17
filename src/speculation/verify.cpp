// Creation and execution of the verify trunk and its commit.
#include "speculation/verify.hpp"
#include "layers/ple.hpp"
#include "layers/attn.hpp"
#include "cli/model_sampler.hpp"
#include "runner/sampling.hpp"
#include "runner/grammar.hpp"

#include <algorithm>
#include <cstdlib>
#include <bit>
#include <cstring>

namespace zero {
Result<std::unique_ptr<Qwen4ZeVerify>> Qwen4ZeVerify::create(ZeContext& context, const std::string& directory,
    Qwen4ZeWeights& weights, const Qwen4Config& config, const Qwen4Engram& engram, uint32_t positions, uint32_t width,
    bool nvfp4, const Qwen4ZeTaps* taps,std::span<const SegmentSpec> segments,Mode mode) {
  const bool prefix_only=mode==Mode::prefix;
  if (prefix_only && !segments.empty()) return failure("Qwen4: a prompt prefix requires one sequence");
  const bool full_prefix=prefix_only && (width==prefix_panel || width==prefix_width);
  if (width<2 || (width>max_width && !full_prefix)) return failure("Qwen4: unsupported verify width");
  auto v=std::unique_ptr<Qwen4ZeVerify>(new Qwen4ZeVerify(context,weights,config,width));
  if(!segments.empty() || prefix_only) {
    ZERO_ASSIGN(arena,ZeArena::create(context,prefix_only?size_t(8)<<20:size_t(64)<<20));
    v->private_arena_.emplace(std::move(arena));
    if(!segments.empty()) ZERO_CHECK(v->initialize_segments(segments));
  }
  v->taps_=taps;
  v->ple_decoder_=qwen4_ple_decoder(engram.type());
  if (full_prefix) {
    ZERO_ASSIGN(q8,Qwen4ZeKernel::load(context,directory,"dense_proj_q8_m16"));
    v->kernels_.emplace("dense_proj_q8_m16",std::move(q8));
  }
  const bool exact=prefix_only && taps;
  if (exact) {
    ZERO_ASSIGN(router,Qwen4ZeKernel::load(context,directory,"moe_router_decode"));
    v->kernels_.emplace("moe_router_decode",std::move(router));
  }
  const bool direct=exact && config.key_heads==16 && config.value_heads==32 && config.state_size==128;
  if (direct) {
    ZERO_ASSIGN(tiled,Qwen4ZeKernel::load(context,directory,"gdn_prefill"));
    v->kernels_.emplace("gdn_prefill",std::move(tiled));
  }
  if (v->exact_hc()) {
    for (const char* name:{"hc_down_q8_m32","hc_pack_f32"}) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
      v->kernels_.emplace(name,std::move(kernel));
    }
  }
  // Keep the expert pair on the same route layout and use the matching IQ4_XS group size in record_layer.
  constexpr std::string_view widened[]{"hc_down_q8_m","hc_up_q6k_m","dense_q5k_m","dense_proj_q8_m","dense_q6k_m",
                                       "moe_router_m"};
  for (const char* name:{"embed_q5k","hc_norm","hc_down_q8_m","hc_up_q6k_m","hc_mix","hc_combine","dense_q5k_m",
       "dense_proj_q8_m","dense_q6k_m","conv","gdn","gdn_out_sigmoid","conv_commit","gdn_accept","attn_prep","attn_g8",
       "attn_merge","ple_bf16_m","moe_router_m","moe_top","moe_iq4xs_m","moe_q4k_m","swiglu","moe_sum",v->ple_decoder_,
       "ple_gate","ple_conv_m","ple_accept","greedy","sample","qsa_keys","qsa_score","qsa_select","attn_qsa"}) {
    const std::string_view key(name);
    if (prefix_only && (key=="sample" || key=="greedy")) continue;
    if (direct && (key=="gdn" || key=="conv_commit" || key=="gdn_accept")) continue;
    const bool expert=key=="moe_iq4xs_m" || key=="moe_q4k_m";
    const bool fork=expert?v->wide_experts():width>4 && std::ranges::contains(widened,key);
    if (key=="hc_down_q8_m" && v->exact_hc()) continue;
    const bool native=(expert && v->exact_experts()) || (key=="hc_up_q6k_m" && v->exact_hc());
    const bool tiled=full_prefix && (key=="dense_q5k_m" || key=="ple_bf16_m");
    const auto suffix=native?std::to_string(width):tiled?"16":fork?"8":"";
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,
        (qwen4_kv_kernel(name,nvfp4)+suffix).c_str()));
    v->kernels_.emplace(name,std::move(kernel));
  }
  v->row_bytes_=size_t(config.ple.heads())*engram.row_bytes();
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(context,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(v->ids_,width*4));
  ZERO_CHECK(host(v->step_,(width+1)*16));
  ZERO_CHECK(host(v->commit_step_,16));
  ZERO_CHECK(host(v->rows_,width*v->row_bytes_));
  if (!prefix_only) {
    ZERO_CHECK(host(v->picks_,width*64));
    ZERO_CHECK(host(v->params_,width*16));
    ZERO_CHECK(host(v->sampled_,width*16));
    ZERO_ASSIGN(gate,ZeGate::create(context));
    v->sample_gate_.emplace(std::move(gate));
  }
  if (std::getenv("ZERO_ZE_ROUTES")) {  // a measurement: every layer's routes of the last run, read with route_log()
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
      {"key",m*wide},{"key_normed",m*wide},{"value",m*hidden},{"query",m*wide},{"ple_gated",m*wide},
      {"ple_normed",m*wide}};
  for (const auto& [name,count]:sizes) ZERO_CHECK(v->scratch(name,count));
  if (direct) {
    const size_t channels=(2*config.key_heads+config.value_heads)*config.state_size;
    ZERO_CHECK(v->scratch("qkv",m*channels));
    ZERO_CHECK(v->scratch("conv",m*channels));
    ZERO_CHECK(v->scratch("alpha",m*config.value_heads));
  }
  if (!prefix_only) {
    ZERO_CHECK(v->scratch("vocab_logits",m*config.vocab));
    ZERO_CHECK(v->scratch("vocab_partials",m*((config.vocab+1023)/1024*2)));
    ZERO_CHECK(v->scratch("sample_partials",m*((config.vocab+kSampleChunk-1)/kSampleChunk)*kSampleBins));
  }

  // A layer records at most 48 + 6 * width dispatches; embeddings, head and sampler together under 80.
  // The commit records two per delta-net layer and one more.
  ZERO_ASSIGN(trunk,ZeBatch::create(context,(50+6*width)*config.layers+80,weights.experts()!=nullptr));
  v->trunk_.emplace(std::move(trunk));
  ZERO_ASSIGN(commit,ZeBatch::create(context,(2*config.layers+8)*uint32_t(std::max<size_t>(1,segments.size()))));
  v->commit_.emplace(std::move(commit));
  ZERO_ASSIGN(table,weights.packed("token_embd.weight",GgufType::Q5_K,config.vocab,config.hidden));
  ZERO_CHECK(v->trunk_->add("embedding",v->kernels_.at("embed_q5k").kernel,{config.hidden/128,width,1},{128,1,1},
      {v->ids_,ZeArg(*table).reads(table->size()/config.vocab*width),*v->buffers_.at("residual"),ZeArg::u32(config.hidden),
       ZeArg::u32(config.hc_count),ZeArg::u32(config.vocab)}));
  for (uint32_t i=0;i<config.layers;++i) {
    // The GPU runs the layers before the engram while the host reads its rows.
    if (i==config.ple.layer) ZERO_CHECK(v->trunk_->hold());
    ZERO_CHECK(v->record_layer(*v->trunk_,i));
  }
  if (!prefix_only) ZERO_CHECK(v->record_head(*v->trunk_));
  for(uint32_t s=0;s<v->segments_.size();++s)ZERO_CHECK(v->record_segment_sample(s));
  ZERO_CHECK(v->trunk_->prepare());
  ZERO_CHECK(v->commit_->prepare());
  const float epsilon=config.epsilon, base=config.rope_base;
  for (uint32_t at=0;at<=width;++at) {
    const uint32_t values[4]{0,at==0?width:1,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
    std::memcpy(v->step_.data<uint8_t>()+at*16,values,sizeof values);
  }
  const uint32_t values[4]{0,1,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)};
  std::memcpy(v->commit_step_.mapped(),values,sizeof values);
  return v;
}

Result<const ZeBuffer*> Qwen4ZeVerify::scratch(const std::string& name, size_t floats) {
  if(private_arena_) {
    ZERO_ASSIGN(buffer,private_arena_->take(floats*4));owned_.push_back(std::move(buffer));
    buffers_[name]=&owned_.back();return &owned_.back();
  }
  ZERO_ASSIGN(buffer,w_.zeros(floats*4));
  buffers_[name]=buffer;
  return buffer;
}

std::span<uint8_t> Qwen4ZeVerify::rows(uint32_t t) {
  if (t>=width) return {};
  return {rows_.data<uint8_t>()+t*row_bytes_,row_bytes_};
}

const void* Qwen4ZeVerify::residual(uint32_t t) const {
  if (t>=width) return nullptr;
  return static_cast<const char*>(buffers_.at("residual")->mapped())+size_t(t)*c_.hidden*c_.hc_count*4;
}

int32_t Qwen4ZeVerify::pick(uint32_t t) const {
  if (!sample_gate_ || !ran_ || t>=width) return -1;
  bool sample=sampling_;
  for(const auto& segment:segments_)if(t>=segment.first&&t<segment.first+segment.count)sample=segment.sampled;
  return sample?sampled_.data<int32_t>()[t*4]:picks_.data<int32_t>()[t*16];
}

Status Qwen4ZeVerify::run(std::span<const uint32_t> tokens, uint32_t position, const std::function<Status()>& read_rows,
                          std::span<const SampleParams> draws, ZeProfile* profile, Qwen4ZeGrammar* grammar, Qwen4Penalties* penalties) {
  if (tokens.size()!=width) return failure("Qwen4: a verify run has a fixed width");
  if (!sample_gate_ && (!draws.empty() || grammar || penalties)) return failure("Qwen4: a prompt prefix cannot sample");
  if (!draws.empty() && draws.size()!=width) return failure("Qwen4: a verify run takes one draw per row");
  ran_=false;
  constrained_=grammar && grammar->enabled();
  auto& selection_batch=grammar_batches_[constrained_ && grammar->counted()];
  if (constrained_ && grammar_owner_ && grammar_owner_!=grammar) return failure("verifier grammar owner changed");
  if (constrained_ && !selection_batch) {
    ZERO_ASSIGN(batch,ZeBatch::create(context_,24));
    ZERO_CHECK(grammar->record(batch,{*buffers_.at("vocab_logits"),*buffers_.at("vocab_partials"),picks_,
        *buffers_.at("sample_partials"),params_,sampled_,ids_},width,*sample_gate_));
    ZERO_CHECK(batch.prepare()); selection_batch.emplace(std::move(batch)); grammar_owner_=grammar;
  }
  sampling_=!draws.empty();
  if (sampling_) {
    for (uint32_t t=0;t<width;++t) std::memcpy(params_.data<uint8_t>()+t*16,&draws[t],sizeof(SampleParams));
    // With penalties the sampler must wait for the adjusted row and its new maximum.
    if (penalties) ZERO_CHECK(sample_gate_->close());
    else ZERO_CHECK(sample_gate_->open());
  } else if (sample_gate_) {
    ZERO_CHECK(sample_gate_->close());
  }
  std::memcpy(ids_.mapped(),tokens.data(),width*4);
  uint32_t* step=step_.data<uint32_t>();
  for (uint32_t t=0;t<=width;++t) step[t*4]=position+(t?t-1:0);
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,position+width-1,c_.indexer_top_k/c_.pool));
  commit_step_.data<uint32_t>()[0]=position;
  // As decode: the GPU is released and waited for even when the read fails.
  ZERO_CHECK(trunk_->start(profile!=nullptr));
  const Status read=read_rows();
  ZERO_CHECK(trunk_->release());
  ZERO_CHECK(trunk_->finish());
  ZERO_CHECK(read);
  if (penalties) {
    const auto& logits=*buffers_.at("vocab_logits");
    ZERO_CHECK(penalties->prepare(penalty_batch_,logits,*buffers_.at("vocab_partials"),picks_,width));
    ZERO_CHECK(penalty_batch_->run(profile!=nullptr));
    ZERO_CHECK(collect_batch(*penalty_batch_,profile));
    if (sampling_ && constrained_) ZERO_CHECK(sample_gate_->open());
    if (sampling_ && !constrained_) {
      if (!penalty_sample_) {
        ZERO_ASSIGN(batch,ZeBatch::create(context_,16));
        ZERO_CHECK(qwen4_record_sample(batch,kernels_.at("sample").kernel,
            {logits,picks_,*buffers_.at("sample_partials"),params_,sampled_},c_.vocab,true,nullptr,nullptr,width));
        ZERO_CHECK(batch.prepare());
        penalty_sample_.emplace(std::move(batch));
      }
      ZERO_CHECK(penalty_sample_->run(profile!=nullptr));
      ZERO_CHECK(collect_batch(*penalty_sample_,profile));
    }
  }
  if (constrained_) ZERO_CHECK(selection_batch->run(profile!=nullptr));
  ran_=true;
  if (!profile) return {};
  ZERO_CHECK(collect_batch(*trunk_,profile));
  if (constrained_) {
    ZERO_ASSIGN(selection,selection_batch->timings());
    double selection_busy=0;
    for(size_t i=0;i<selection.dispatch_ms.size();++i) {
      (*profile)["verify constrained "+selection_batch->name(i)].ms+=selection.dispatch_ms[i];
      selection_busy+=selection.dispatch_ms[i];
    }
    (*profile)["verify constrained (between dispatches)"].ms+=selection.total_ms-selection_busy;
  }
  return {};
}

Status Qwen4ZeVerify::commit(uint32_t accepted, ZeProfile* profile) {
  if (!ran_ || !accepted || accepted>width || (!sample_gate_ && accepted!=width))
    return failure("Qwen4: invalid verify commit");
  commit_step_.data<uint32_t>()[1]=accepted;
  ZERO_CHECK(commit_->run(profile!=nullptr));
  ran_=false;
  if (!profile) return {};
  ZERO_ASSIGN(times,commit_->timings());
  for (size_t i=0;i<times.dispatch_ms.size();++i) (*profile)["verify "+commit_->name(i)].ms+=times.dispatch_ms[i];
  return {};
}

Result<uint32_t> Qwen4ZeVerify::constrained_acceptance(uint32_t segment) const {
  if(!segments_.empty()) {
    if(!ran_||segment>=segments_.size()||!segments_[segment].constrained)return failure("no constrained segment");
    const auto& s=segments_[segment];const auto accepted=picks_.data<uint32_t>()[s.first*16+9];
    if(accepted>=s.count)return failure("invalid constrained segment acceptance");
    return accepted;
  }
  if (!ran_ || !constrained_) return failure("no constrained verification has completed");
  const uint32_t accepted=picks_.data<uint32_t>()[9];
  if (accepted>=width) return failure("invalid GPU grammar acceptance count",ErrorCode::validation);
  return accepted;
}
}
