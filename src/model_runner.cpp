#include "model_runner.hpp"
#include "startup_trace.hpp"
#include "vk_buffer_arena.hpp"
#include "loading_progress.hpp"
#include "dispatch_analytics.hpp"
#include "source_identity.hpp"
#include "model_gpu.hpp"
#include "gpu_state_lifecycle.hpp"
#include "model_moe.hpp"
#include "model_prefill.hpp"
#include "model_ring.hpp"
#include "gpu_submission_diagnostics.hpp"
#include "model_sampler.hpp"
#include "mtp_gpu.hpp"
#include "mtp_window.hpp"
#include "model_sampling.hpp"
#include "q2_head_proxy.hpp"
#include "specialization_ids.hpp"

#include <cstdlib>
#include <cmath>
#include <cstring>
#include <optional>
#include <random>
#include <chrono>

namespace zero {
namespace {
struct alignas(16) ModelStep {
  uint32_t past, count, greedy_row, reserved;
  std::array<uint32_t, INKLING_MAX_PREFILL_BATCH> ids;
  std::array<float, INKLING_MAX_PREFILL_BATCH> tau;
};
static_assert(offsetof(ModelStep,ids) == 16 && offsetof(ModelStep,tau) == INKLING_STEP_TAU_WORD*4);
static_assert(sizeof(ModelStep) == INKLING_STEP_WORDS*4);
}
struct ModelRunner::Impl {
  using Bank = std::vector<const Buffer*>;

  std::unique_ptr<VkDeviceContext> context_owner;
  VkDeviceContext& context;
  ModelConfig config;
  ModelWeights weights;
  ModelAttentionWeightCache projection_weights{context};
  ModelMoeSpec moe_spec;
  std::vector<std::unique_ptr<ModelMoeWeights>> experts;
  std::vector<ModelState> states, draft_states;
  std::unique_ptr<GpuStateLifecycle> lifecycle;
  struct Graph {
    BufferArena arena;
    uint32_t width;
    uint32_t passes, top;
    bool draft, all_logits;
    std::vector<ModelState>& states;
    std::vector<ModelMoeScratch> scratch;
    KernelBatch batch;
    std::optional<ModelGpu> gpu;
    const Buffer* logits = nullptr;
    const Buffer* captured_input = nullptr;
    const Buffer* captured_head_input = nullptr;
    bool captured_head_ready=false;
    uint32_t logical_moe=0,captured_slot=0,captured_physical=0,captured_context=0,captured_token=0;
    std::optional<GpuSampler> sampler;
    // A sampled batch draws every row into `sampled`.
    std::vector<GpuSampler> row_samplers;
    Buffer sampled;
    Graph(VkDeviceContext& ctx,KernelBatch value,const ModelConfig& config,ModelMoeSpec moe,uint32_t batch_width,
          std::vector<ModelState>& graph_states,bool is_draft,bool row_logits)
        : arena(ctx),width(batch_width),passes(is_draft?1:config.passes),top(moe.top),draft(is_draft),
          all_logits(row_logits),states(graph_states),batch(std::move(value)) {}
    static Result<std::unique_ptr<Graph>> create(VkDeviceContext& ctx,const ModelConfig& config,
        ModelMoeSpec moe,const Buffer& step,uint32_t width,std::vector<ModelState>& states,
        bool draft=false,bool all_logits=false,bool packed_prefill=false,bool mtp_heads=false,
        std::span<const std::unique_ptr<ModelMoeWeights>> projections={}) {
      StartupScope startup("Allocate graph M="+std::to_string(width));
      if (states.size() > (UINT32_MAX-16u)/64u) return failure("model graph capacity exceeds the Vulkan range");
      ZERO_ASSIGN(batch,KernelBatch::create(ctx,64u*uint32_t(states.size())+16u));
      auto graph=std::make_unique<Graph>(ctx,std::move(batch),config,moe,width,states,draft,all_logits);
      BufferArena::Scope arena_scope(graph->arena);
      // Place the graph before creating objects that borrow its batch address.
      ZERO_ASSIGN(gpu,ModelGpu::create(ctx,graph->batch,config,step,width,all_logits,true,mtp_heads));
      graph->gpu.emplace(std::move(gpu));
      graph->scratch.reserve(states.size());
      const ModelMoeScratch* q8_workspace=nullptr;
      for (size_t i=0;i<states.size();++i) {
        const uint32_t core=config.loop_end-config.loop_start;
        if (i>=config.blocks && !core) return failure("repeated MoE slot has no core layers");
        const size_t physical=i<config.blocks ? i : config.loop_start+(i-config.blocks)%core;
        if (!projections.empty() && (physical>=projections.size() || !projections[physical]))
          return failure("missing verifier expert projection");
        // M4 trials did not improve complete MTP. M8 has enough shared expert
        // rows to amortize the gathered projections; retain M4's vector control.
        const bool q8_window=!draft && all_logits && width==INKLING_PREFILL_BATCH &&
            !projections.empty() && projections[physical]->q8();
        // Packed and FP32 projection intermediates have no cross-layer state.
        // One workspace per graph owns them; shared buffer hazards order each
        // producer after prior readers, including the routing-order reduction.
        const auto* share = q8_window ? q8_workspace :
            (width==1 || width>=INKLING_EXPERT_PREFILL_BATCH || packed_prefill) && !graph->scratch.empty()
            ? &graph->scratch.front() : nullptr;
        const auto packing=q8_window && moe.top==8 ? ModelMoeScratch::InputPacking::tokens : ModelMoeScratch::InputPacking::automatic;
        ZERO_ASSIGN(scratch,ModelMoeScratch::create(ctx,moe,width,share,packed_prefill || q8_window,packing));
        graph->scratch.push_back(std::move(scratch));
        if (q8_window && !q8_workspace) q8_workspace=&graph->scratch.back();
      }
      return graph;
    }
  };
  Buffer step, route_error, target_ids, draft_ids, sample_buffer;
  std::optional<ModelSampling> sampling;
  bool full_distribution=false;  // recorded without the nucleus search
  std::mt19937_64 sample_rng;
  const MtpModel* speculator = nullptr;  // borrowed during initialization only
  uint32_t mtp_drafts = 0;
  MtpWindow mtp_window;
  bool mtp_capture_ready=false;
  uint32_t mtp_capture_past=0;
  std::array<uint32_t,INKLING_PREFILL_BATCH> mtp_capture_tokens{};
  std::unique_ptr<MtpDrafter> drafter;
  // Positions whose features the latest target submission gave the drafter.
  uint32_t context_start = 0, context_rows = 0;
  std::unique_ptr<Graph> decode, prompt, prompt_tail, small_verifier, adaptive_verifier, draft_decode, draft_prompt;
  const Graph* submitted = nullptr;
  size_t greedy_count = 0;
  uint32_t greedy_vocab;
  uint32_t target_greedy_row = 0, draft_greedy_row = 0;
  std::function<Status()> submit_callback;
  bool expert_prefill = false;
  uint32_t prefill_width=INKLING_DEFAULT_PREFILL_BATCH;
  bool profile_enabled = false;
  ModelProfile profile_data;
  uint32_t past = 0, max_positions;
  std::vector<uint32_t> target_history, draft_history;
  uint32_t draft_past = 0, draft_rewind_floor = 0, logit_stride = 0;
  std::optional<uint32_t> target_rewind_floor;
  std::optional<Error> execution_error;
  std::optional<uint32_t> capture_moe_layer;
  bool capture_head=false;
  uint64_t routed = 0;

  Impl(std::unique_ptr<VkDeviceContext> owner,ModelConfig c,ModelWeights w,uint32_t positions,
       uint32_t vocab,bool expert)
      :context_owner(std::move(owner)),context(*context_owner),config(std::move(c)),weights(std::move(w)),
       moe_spec{config.hidden,config.intermediate,config.experts,config.top,
                config.situ_beta,config.situ_linear_beta,config.route_scale},
       greedy_vocab(vocab),expert_prefill(expert),max_positions(positions) {}
  Status initialize(Speculation,uint32_t,DraftRouting);
  // paired_mix holds this block's first attention mix when the message mix launch made it.
  Result<const Buffer*> record_block(Graph&, uint32_t physical, uint32_t slot, const Buffer& input,
                             Bank& blocks, const Buffer* message, const Buffer* paired_mix = nullptr);
  Result<const Buffer*> record_control(ModelGpu&, std::string_view prefix, const Buffer& input,
                               const Buffer& message, uint32_t branch, ModelMatrix norm);
  Status record(Graph&);
  Result<std::span<const float>> advance(Graph&, std::span<const uint32_t>, bool need_logits);
  Result<std::span<const float>> prefill(std::span<const uint32_t>, bool need_logits);
  Status validate(std::span<const uint32_t>, uint32_t position) const;
  Status healthy() const;
  Status check_execution(Status);
  void rewind_target(uint32_t);
  Graph* verifier() const;
  Status append_profile(const Graph&, uint32_t count, uint32_t context_begin, bool need_logits);
};

Status ModelRunner::Impl::initialize(Speculation speculation,uint32_t verification_width,DraftRouting draft_routing) {
  StartupScope startup("Initialize model weights, state and graphs");
  ZERO_ASSIGN(s,kernel_buffer(context,sizeof(ModelStep))); step=std::move(s);
  ZERO_ASSIGN(error,kernel_buffer(context,sizeof(uint32_t))); route_error=std::move(error);
  ZERO_ASSIGN(ids,kernel_buffer(context,INKLING_MAX_PREFILL_BATCH*sizeof(int32_t))); target_ids=std::move(ids);
  ZERO_ASSIGN(dids,kernel_buffer(context,sizeof(int32_t))); draft_ids=std::move(dids);
  if (sampling) {
    ZERO_ASSIGN(params,kernel_buffer(context,INKLING_PREFILL_BATCH*sizeof(SampleParams)));
    sample_buffer=std::move(params);
    sample_rng.seed(sampling->seed);
  }
  const auto [h,i,e] = std::array{config.hidden,config.intermediate,config.experts};
  const std::vector<float> unit_scale(e,1.0f);
  experts.reserve(config.blocks);
  for (uint32_t p = 0; p < config.blocks; ++p) {
    const auto prefix = "blk." + std::to_string(p) + ".";
    const auto gate = prefix + "ffn_gate_up_exps";
    const auto down = prefix + "ffn_down_exps";
    ZERO_ASSIGN(tensor,weights.tensor(gate+".weight"));
    const auto type=tensor->type;
    if (type != GgufType::NVFP4 && type != GgufType::Q8_0)
      return failure("Unsupported Inkling MoE format for "+gate);
    const auto scale = [&](const std::string& name) -> Result<std::span<const float>> {
      if (type == GgufType::Q8_0 && !weights.has(name+".scale")) return unit_scale;
      return weights.f32(name+".scale",{e});
    };
    ZERO_ASSIGN(gu,weights.raw(gate+".weight",type,{h,2*i,e}));
    ZERO_ASSIGN(dw,weights.raw(down+".weight",type,{i,h,e}));
    ZERO_ASSIGN(router,weights.f32(prefix+"ffn_gate_inp.weight",{h,e}));
    ZERO_ASSIGN(bias,weights.f32(prefix+"exp_probs_b.bias",{e}));
    ZERO_ASSIGN(gs,scale(gate)); ZERO_ASSIGN(ds,scale(down));
    ZERO_ASSIGN(expert,ModelMoeWeights::create(context,moe_spec,
        ModelMoeInputs{gu,dw,router,bias,gs,ds,type==GgufType::Q8_0,weights.repacker()}));
    experts.push_back(std::make_unique<ModelMoeWeights>(std::move(expert)));
  }
  LoadingProgress::stage("Preparing model");
  const bool batched = speculation == Speculation::batched || speculation == Speculation::ngram ||
                       speculation == Speculation::mtp;
  const bool needs_prompt=max_positions>1 || batched;
  // KV and ShortConv rings serve every graph in a bank. The M8 margin also
  // retains the oldest history that an eight-token verifier or draft can rewind to.
  const uint32_t target_batch=needs_prompt && expert_prefill ? prefill_width : INKLING_PREFILL_BATCH;
  const auto slots = config.state_slots();
  states.reserve(slots);
  for (uint32_t slot = 0; slot < slots; ++slot) {
    const auto physical = slot < config.blocks ? slot :
        config.loop_start + (slot - config.blocks) % (config.loop_end - config.loop_start);
    ZERO_ASSIGN(state,ModelState::create(context,config,physical,max_positions,target_batch,true));
    states.push_back(std::move(state));
  }
  if (speculation == Speculation::mtp) {
    const auto& draft = speculator->config();
    const auto& taps = draft.target_layers;
    if (draft.hidden != config.hidden || taps.back() != slots ||
        std::ranges::any_of(taps, [&](uint32_t id) { return id > slots; }))
      return failure("DSpark target layers do not match this model", ErrorCode::unsupported);
    ZERO_ASSIGN(embedding,weights.matrix("token_embd.weight",config.hidden,draft.vocab));
    ZERO_ASSIGN(embedding_norm,weights.matrix("token_embd_norm.weight",config.hidden,1));
    ZERO_ASSIGN(head,weights.matrix("output.weight",config.hidden,draft.vocab));
    uint32_t adaptive=1,short_drafts=2;
    if (const char* setting=std::getenv("ZERO_MTP_ADAPTIVE")) {
      ZERO_ASSIGN(parsed,parse_number<uint32_t>(setting,"ZERO_MTP_ADAPTIVE"));adaptive=parsed;
    }
    // Disabling adaptive drafting also disables implicit screening. An explicit
    // request still validates its prerequisites instead of silently changing mode.
    const bool screen_explicit=std::getenv("ZERO_MTP_HEAD_PROXY")!=nullptr;
    uint32_t screen=adaptive && head.type==GgufType::Q8_0 && head.k<=4096 &&
        require_kernel_subgroup(context.subgroup_support(),16,true).has_value();
    if (const char* setting=std::getenv("ZERO_MTP_HEAD_PROXY")) {
      ZERO_ASSIGN(parsed,parse_number<uint32_t>(setting,"ZERO_MTP_HEAD_PROXY"));screen=parsed;
    }
    if (const char* setting=std::getenv("ZERO_MTP_SHORT_DRAFTS")) {
      ZERO_ASSIGN(parsed,parse_number<uint32_t>(setting,"ZERO_MTP_SHORT_DRAFTS"));short_drafts=parsed;
    }
    if (short_drafts!=2 && short_drafts!=3) return failure("ZERO_MTP_SHORT_DRAFTS must be 2 or 3");
    if (adaptive>1 || screen>1 || (screen && !adaptive))
      return failure("ZERO_MTP_ADAPTIVE and ZERO_MTP_HEAD_PROXY must be 0/1; proxy needs adaptive");
    std::optional<Q2HeadProxy> proxy;
    if (screen) {
      ZERO_ASSIGN(raw,weights.raw("output.weight",GgufType::Q8_0,{config.hidden,draft.vocab}));
      auto value=make_q2_head_proxy(raw,config.hidden,draft.vocab);
      if (value) proxy=std::move(*value);
      else if (screen_explicit || value.error().code!=ErrorCode::unsupported)
        return std::unexpected(value.error());
    }
    ZERO_ASSIGN(value,MtpDrafter::create(context,*speculator,config,embedding,embedding_norm,head,
        max_positions,greedy_vocab,mtp_drafts,adaptive==1,proxy?&*proxy:nullptr,short_drafts));
    drafter=std::move(value);
    speculator=nullptr;
  }
  LoadingProgress::stage("Finishing setup");
  ZERO_ASSIGN(d,Graph::create(context,config,moe_spec,step,1,states,false,false,false,bool(drafter))); decode=std::move(d);
  ZERO_CHECK(record(*decode));
  const bool small_batch = batched && verification_width == INKLING_SMALL_VERIFY_BATCH;
  if (needs_prompt) {
    ZERO_ASSIGN(p,Graph::create(context,config,moe_spec,step,
          expert_prefill ? prefill_width : INKLING_PREFILL_BATCH,states,
                                    false,batched && !small_batch && !expert_prefill,false,bool(drafter),experts)); prompt=std::move(p);
    ZERO_CHECK(record(*prompt));
    if (expert_prefill) {
      ZERO_ASSIGN(tail,Graph::create(context,config,moe_spec,step,INKLING_PREFILL_BATCH,states,false,false,true,bool(drafter)));
      prompt_tail=std::move(tail);
      ZERO_CHECK(record(*prompt_tail));
    }
  }
  if (small_batch || (batched && expert_prefill)) {
    ZERO_ASSIGN(v,Graph::create(context,config,moe_spec,step,verification_width,states,false,true,false,bool(drafter),experts)); small_verifier=std::move(v);
    ZERO_CHECK(record(*small_verifier));
  }
  if (drafter && drafter->staged() && verification_width==INKLING_PREFILL_BATCH) {
    ZERO_ASSIGN(v,Graph::create(context,config,moe_spec,step,INKLING_SMALL_VERIFY_BATCH,states,false,true,false,true,experts));
    adaptive_verifier=std::move(v);
    ZERO_CHECK(record(*adaptive_verifier));
  }
  if (speculation == Speculation::batched || speculation == Speculation::scalar) {
    draft_states.reserve(config.blocks);
    for (uint32_t p=0;p<config.blocks;++p) {
      ZERO_ASSIGN(state,ModelState::create(context,config,p,max_positions,INKLING_PREFILL_BATCH,true));
      draft_states.push_back(std::move(state));
    }
    auto draft_spec = moe_spec;
    if (draft_routing == DraftRouting::top_two) draft_spec.top = std::min(config.experts, 2u);
    ZERO_ASSIGN(dd,Graph::create(context,config,draft_spec,step,1,draft_states,true)); draft_decode=std::move(dd);
    ZERO_CHECK(record(*draft_decode));
    ZERO_ASSIGN(dp,Graph::create(context,config,draft_spec,step,INKLING_PREFILL_BATCH,draft_states,true)); draft_prompt=std::move(dp);
    ZERO_CHECK(record(*draft_prompt));
  }
  StartupScope initialize_state("GPU initialize KV and ShortConv state");
  std::vector<GpuClearRange> ranges;
  for (const auto* bank:{&states,&draft_states}) for (const auto& state:*bank) {
    const auto clear=state.clear_ranges();
    ranges.insert(ranges.end(),clear.begin(),clear.end());
  }
  ZERO_ASSIGN(initialized,GpuStateLifecycle::create(context,ranges));lifecycle=std::move(initialized);
  ZERO_CHECK(lifecycle->clear());
  return {};
}

ModelRunner::Impl::Graph* ModelRunner::Impl::verifier() const {
  if (small_verifier) return small_verifier.get();
  return prompt && prompt->all_logits ? prompt.get() : nullptr;
}

Status ModelRunner::Impl::append_profile(const Graph& graph, uint32_t count, uint32_t context_begin, bool need_logits) {
  ZERO_ASSIGN(measured,graph.batch.profile());
  profile_data.submissions.push_back({measured.graph,profile_data.entries.size(),measured.entries.size(),
      measured.total_ms,measured.timestamp_resolution_us,count,context_begin,need_logits,graph.draft});
  profile_data.total_ms += measured.total_ms;
  for (const auto& entry : measured.entries)
    profile_data.entries.push_back({entry.name, entry.gpu_ms, entry.modeled_bytes,
                                  entry.start_ms, entry.dispatch, entry.runtime_grid,entry.cache_counters});
  return {};
}

Result<const Buffer*> ModelRunner::Impl::record_control(ModelGpu& gpu, std::string_view prefix, const Buffer& input,
                                                const Buffer& message, uint32_t branch, ModelMatrix norm) {
  constexpr std::array names{"q","k","v","ffn"};
  if (branch>=names.size()) return failure("Invalid loop control branch");
  const auto base = std::string(prefix) + "loop_" + names[branch] + "_ctrl_";
  const auto h = config.hidden, r = config.rank;
  ZERO_ASSIGN(down,weights.loop_down(base+"down.weight",2*h,r));
  ZERO_ASSIGN(gain,weights.matrix(base+"gain.weight",r,h));
  ZERO_ASSIGN(forget,weights.matrix(base+"forget.weight",r,h));
  return gpu.control_norm(input,message,branch,down,gain,forget,norm);
}

Result<const Buffer*> ModelRunner::Impl::record_block(Graph& graph, uint32_t p, uint32_t slot,
                                              const Buffer& input, Bank& blocks,
                                              const Buffer* messages, const Buffer* paired_mix) {
  StartupScope startup("Construct transformer graph block");
  StartupScope normalization("Build attention normalization and loop controls");
  auto& gpu=*graph.gpu;
  if (p>=config.attention.size() || p>=experts.size() || slot>=graph.states.size() || slot>=graph.scratch.size())
    return failure("Model block or logical state outside configured bounds",ErrorCode::internal);
  const auto h = config.hidden;
  const auto prefix = "blk." + std::to_string(p) + ".";
  auto matrix = [&](std::string_view name, uint32_t k, uint32_t n) {
    return weights.matrix(prefix + std::string(name) + ".weight",k,n);
  };
  const auto& a = config.attention[p];
  const auto d = a.dim, q = a.heads * d, kv = a.kv_heads * d;
  auto& state = graph.states[slot];
  std::array<const Buffer*,3> normalized{&input,&input,&input};
  const bool has_mix = weights.has(prefix+"attn_res_query.weight");
  if (paired_mix && (!messages || !has_mix))
    return failure("unexpected paired depth mix",ErrorCode::internal);
  // Sliding blocks share one mix across Q/K/V; the others pair only the Q mix.
  const Buffer* shared_mix = a.sliding ? paired_mix : nullptr;
  if (has_mix && messages && a.sliding && !shared_mix) {
    ZERO_ASSIGN(query,matrix("attn_res_query",h,1));
    ZERO_ASSIGN(mixed,gpu.mix(blocks,input,query)); shared_mix=mixed;
  }
  constexpr std::array norm_names{"attn_q_inp_norm","attn_k_inp_norm","attn_v_inp_norm"};
  if (messages) {
    std::array<ModelMatrix,3> down, gain, forget, norms;
    constexpr std::array branch_names{"q","k","v"};
    for (uint32_t j = 0; j < 3; ++j) {
      if (has_mix) {
        if (a.sliding) normalized[j]=shared_mix;
        else if (j == 0 && paired_mix) normalized[j]=paired_mix;
        else {
          ZERO_ASSIGN(query,matrix("attn_res_query",h,3));
          ZERO_ASSIGN(mixed,gpu.mix(blocks,input,query,nullptr,j)); normalized[j]=mixed;
        }
      }
      const auto base = "loop_" + std::string(branch_names[j]) + "_ctrl_";
      ZERO_ASSIGN(down_value,weights.loop_down(prefix+base+"down.weight",2*h,config.rank)); down[j]=down_value;
      ZERO_ASSIGN(gain_value,matrix(base+"gain",config.rank,h)); gain[j]=gain_value;
      ZERO_ASSIGN(forget_value,matrix(base+"forget",config.rank,h)); forget[j]=forget_value;
      ZERO_ASSIGN(norm_value,matrix(a.sliding?"attn_norm":norm_names[j],h,1)); norms[j]=norm_value;
    }
    ZERO_ASSIGN(result,gpu.control_qkv_norm(normalized,*messages,down,gain,forget,norms)); normalized=result;
  } else {
    for (uint32_t j = 0; j < 3; ++j) {
      if (a.sliding && j != 0) { normalized[j] = normalized[0]; continue; }
      ZERO_ASSIGN(w,matrix(a.sliding?"attn_norm":norm_names[j],h,1));
      if (has_mix) {
        ZERO_ASSIGN(query,matrix("attn_res_query",h,a.sliding?1:3));
        ZERO_ASSIGN(mixed,gpu.mix(blocks,input,query,&w,a.sliding?UINT32_MAX:j)); normalized[j]=mixed;
      } else {
        ZERO_ASSIGN(value,gpu.norm(input,1,h,&w)); normalized[j]=value;
      }
    }
  }

  normalization.finish();
  StartupScope projections_phase("Build attention projection weights and dispatches");
  ZERO_ASSIGN(qkv,weights.qkv(prefix,h,q,kv));
  ZERO_ASSIGN(gate_weights,matrix("attn_gate",h,q));
  ZERO_ASSIGN(sink_weights,matrix("attn_sink_proj",h,a.heads));
  ZERO_ASSIGN(relative_weights,matrix("attn_rel",h,config.relative*a.heads));
  std::array<const Buffer*,6> projections;
  const Buffer *k_dynamic=nullptr, *v_dynamic=nullptr;
  if (a.sliding) {
    // Direct SIMD8 bindings save static weight-pack space on memory-constrained runs.
    const char* setting=std::getenv("ZERO_COMPACT_SLIDING_DECODE");
    const bool compact=graph.width==1 && setting && std::string_view(setting)=="1";
    ZERO_ASSIGN(values,gpu.attention_projections(normalized,qkv,gate_weights,sink_weights,relative_weights,q,kv,
        compact?DecodeProjectionWeights::compact:DecodeProjectionWeights::reuse_immutable,&projection_weights));
    projections=values;
  } else {
    const auto n = config.taps * a.kv_heads;
    ZERO_ASSIGN(k_weights,matrix("attn_k_conv_proj",h,n));
    ZERO_ASSIGN(v_weights,matrix("attn_v_conv_proj",h,n));
    ZERO_ASSIGN(values,gpu.full_attention_projections(normalized,qkv,gate_weights,sink_weights,relative_weights,
        q,kv,k_weights,v_weights,&projection_weights));
    std::copy_n(values.begin(),projections.size(),projections.begin());
    k_dynamic=values[6]; v_dynamic=values[7];
  }
  const auto [q0,k0,v0,gate,sink,r]=projections;
  projections_phase.finish();
  StartupScope attention_phase("Build attention convolution and GQA dispatches");
  ZERO_ASSIGN(q_clip,matrix("attn_q_clip",d,a.heads));
  ZERO_ASSIGN(r_clip,matrix("attn_rel_clip",config.relative,a.heads));
  ZERO_ASSIGN(k_taps,matrix("attn_k_conv",config.taps,kv));
  ZERO_ASSIGN(v_taps,matrix("attn_v_conv",config.taps,kv));
  // The graph has no later raw-projection consumers. QKV post owns these
  // buffers and can reuse each one once its convolution or clip has read it.
  ZERO_ASSIGN(post,gpu.qkv_post(*q0,*k0,*v0,*r,k_taps,v_taps,q_clip,r_clip,state,p,k_dynamic,v_dynamic,true));
  ZERO_ASSIGN(bias,matrix("attn_rel_bias",config.relative,a.sliding?config.window:config.extent));
  ZERO_ASSIGN(gated,gpu.attention(*post[0],*post[1],*post[2],*post[3],*bias.payload,*sink,state,p,gate));
  attention_phase.finish();
  StartupScope boundary_phase("Build attention output and FFN boundary");
  ZERO_ASSIGN(out_weights,matrix("attn_output",q,h));
  ZERO_ASSIGN(projected,gpu.dense("attention_project",*gated,out_weights));
  const bool starts_block = p % config.block_span == 0;
  if (starts_block) blocks.push_back(&input);
  ZERO_ASSIGN(norm,matrix("ffn_norm",h,1));
  ZERO_ASSIGN(post_conv,matrix("attn_post_conv",config.taps,h));
  ZERO_ASSIGN(res_query,matrix("ffn_res_query",h,1));
  ZERO_ASSIGN(boundary,gpu.attention_boundary(blocks,input,*projected,post_conv,state.convolution[2],res_query,
      messages?nullptr:&norm,!starts_block));
  const auto& residual = *boundary[0];
  const Buffer* normalized_ffn=boundary[1];
  if (messages) {
    ZERO_ASSIGN(value,record_control(gpu,prefix,*boundary[1],*messages,3,norm)); normalized_ffn=value;
  }
  const uint32_t logical=graph.logical_moe++;
  if (graph.width==1 && !graph.draft && capture_moe_layer && logical==*capture_moe_layer) {
    graph.captured_input=normalized_ffn;
    graph.captured_slot=slot;
    graph.captured_physical=p;
  }
  ZERO_ASSIGN(expert_out,gpu.allocate(size_t(graph.width)*h));
  boundary_phase.finish();
  StartupScope moe_phase("Build MoE expert dispatches");
  ZERO_ASSIGN(post_weights,matrix("ffn_post_conv",config.taps,h));
  ZERO_ASSIGN(ring,model_ring_frames(state.convolution[3],h,config.taps,graph.width));
  const ModelMoeEpilogue epilogue{post_weights.payload,&state.convolution[3],&residual,config.taps,ring};
  ZERO_CHECK(experts[p]->record(graph.batch,*normalized_ffn,*expert_out,graph.scratch[slot],&step,&route_error,&epilogue));
  return expert_out;
}

Status ModelRunner::Impl::record(Graph& graph) {
  StartupScope startup("Record graph M="+std::to_string(graph.width));
  BufferArena::Scope arena_scope(graph.arena);
  auto& gpu=*graph.gpu;
  auto& batch = graph.batch;
  const auto h = config.hidden;
  ZERO_ASSIGN(embedding,weights.tensor("token_embd.weight"));
  if (embedding->shape.size()!=2 || embedding->shape[1]>UINT32_MAX)
    return failure("Invalid embedding tensor shape");
  ZERO_ASSIGN(emb,weights.matrix("token_embd.weight",h,uint32_t(embedding->shape[1])));
  ZERO_ASSIGN(emb_norm,weights.matrix("token_embd_norm.weight",h,1));
  if (emb.n<config.vocab) return failure("Vocabulary exceeds embedding tensor");
  ZERO_CHECK(batch.set_scope({std::string(gguf_type_name(emb.type))+" Embedding + RMSNorm"}));
  ZERO_ASSIGN(x,gpu.embed_norm(step,graph.draft?draft_ids:target_ids,emb,emb_norm));

  uint32_t logical = 0;
  // The speculator reads the AttnRes partial block that enters fixed layer
  // visits, and the final-norm output.
  std::array<const Buffer*,kMtpTaps> taps{};
  const bool feeds_drafter = drafter && !graph.draft;
  const auto begin_block = [&](uint32_t physical, int32_t pass) {
    if (feeds_drafter)
      for (uint32_t t = 0; t < kMtpTaps; ++t)
        if (drafter->config().target_layers[t] == logical) taps[t] = x;
    const auto label = "Block " + std::to_string(physical) + " / logical " + std::to_string(logical) +
        (pass >= 0 ? " / core pass " + std::to_string(pass+1) + "/" + std::to_string(graph.passes) : "") +
        (pass > 0 ? " / rank-" + std::to_string(config.rank) + " gates" : "");
    return batch.set_scope({label,int32_t(physical),pass,int32_t(logical++)});
  };

  Bank blocks;
  for (uint32_t p = 0; p < config.loop_start; ++p) {
    ZERO_CHECK(begin_block(p,-1));
    ZERO_ASSIGN(result,record_block(graph,p,p,*x,blocks,nullptr)); x=result;
  }
  const auto* prelude = x;
  const auto prelude_blocks = blocks;
  for (uint32_t pass = 0; pass < graph.passes; ++pass) {
    auto* previous_out = x;
    Bank previous_blocks;
    if (pass) {
      // The previous pass exposes its completed blocks after the first core block.
      if (blocks.size()<prelude_blocks.size()+1) return failure("Missing loop depth source",ErrorCode::internal);
      const auto previous = std::span(blocks).subspan(prelude_blocks.size()+1);
      previous_blocks.assign(previous.begin(),previous.end());
      x = prelude;
      blocks = prelude_blocks;
    }
    for (uint32_t p = config.loop_start; p < config.loop_end; ++p) {
      ZERO_CHECK(begin_block(p,int32_t(pass)));
      const Buffer* messages = nullptr;
      const Buffer* paired_mix = nullptr;
      if (pass) {
        const auto prefix = "blk."+std::to_string(p)+".";
        ZERO_ASSIGN(query,weights.matrix(prefix+"loop_msg_query.weight",h,4));
        // This block's message mix and first attention mix read disjoint banks.
        const auto attention_name = prefix+"attn_res_query.weight";
        if (weights.has(attention_name) && query.type==GgufType::F32) {
          const bool sliding = config.attention[p].sliding;
          ZERO_ASSIGN(attention,weights.matrix(attention_name,h,sliding?1u:3u));
          if (attention.type==GgufType::F32) {
            ZERO_ASSIGN(pair,gpu.mix_pair(blocks,*x,attention,previous_blocks,*previous_out,query,
                                          sliding?UINT32_MAX:0u));
            messages=pair.messages; paired_mix=pair.attention;
          }
        }
        if (!messages) { ZERO_ASSIGN(value,gpu.mix(previous_blocks,*previous_out,query)); messages=value; }
      }
      const auto slot = pass ? config.blocks+(pass-1)*(config.loop_end-config.loop_start)+p-config.loop_start : p;
      ZERO_ASSIGN(result,record_block(graph,p,slot,*x,blocks,messages,paired_mix)); x=result;
    }
  }
  for (uint32_t p = config.loop_end; p < config.blocks; ++p) {
    ZERO_CHECK(begin_block(p,-1));
    ZERO_ASSIGN(result,record_block(graph,p,p,*x,blocks,nullptr)); x=result;
  }

  auto head_start = batch.measurements().size();
  ZERO_CHECK(batch.set_scope({"OutputNorm + depth mix"}));
  ZERO_ASSIGN(output_norm,weights.matrix("output_norm.weight",h,1));
  ZERO_ASSIGN(query,weights.matrix("output_res_query.weight",h,1));
  ZERO_ASSIGN(normalized,gpu.mix(blocks,*x,query,&output_norm));
  if (feeds_drafter) {
    taps.back() = normalized;
    if (std::ranges::any_of(taps,[](const Buffer* tap) { return !tap; }))
      return failure("missing DSpark target features",ErrorCode::internal);
    ZERO_CHECK(batch.set_scope({"MTP context"}));
    ZERO_CHECK(drafter->record_context(batch,taps,step,graph.width));
    // A prefill without logits still has to feed the drafter.
    head_start = batch.measurements().size();
  }
  ZERO_ASSIGN(w,weights.matrix("output.weight",h,emb.n));
  logit_stride = w.n;
  ZERO_CHECK(batch.set_scope({std::string(gguf_type_name(w.type))+" LM Head + softcap / greedy"}));
  const Buffer* head_input=normalized;
  if (!graph.all_logits) { ZERO_ASSIGN(last,gpu.last_row(*normalized)); head_input=last; }
  if (capture_head && graph.width==1 && !graph.draft) graph.captured_head_input=head_input;
  const auto head_rows = graph.all_logits ? graph.width : 1;
  ZERO_ASSIGN(head,gpu.lm_head(*head_input,w,head_rows,greedy_vocab));
  graph.logits = head.logits;
  const auto& token_bank = graph.draft ? draft_ids : target_ids;
  const bool sample_rows = sampling && graph.all_logits;
  if (sampling && !sample_rows) {
    ZERO_ASSIGN(sampler,GpuSampler::create(context,greedy_vocab));
    graph.sampler.emplace(std::move(sampler));
  }
  if (sample_rows) {
    ZERO_ASSIGN(sampled,kernel_buffer(context,size_t(head_rows)*sizeof(int32_t)));
    graph.sampled=std::move(sampled);
    for (uint32_t row = 0; row < head_rows; ++row) {
      ZERO_ASSIGN(sampler,GpuSampler::create(context,greedy_vocab));
      graph.row_samplers.push_back(std::move(sampler));
    }
  }
  if (greedy_vocab)
    ZERO_CHECK(batch.add("greedy merge", "inkling_greedy",
              {head_rows,logit_stride,greedy_vocab,head.partial_count,INKLING_GREEDY_HEAD_MERGE},
              {1,head_rows,1},{{1,*head.partials},
               {2,graph.sampler ? graph.sampler->argmax() : token_bank,true},{10,step}}));
  // The draw overwrites the token bank, which the next embedding may reuse.
  if (graph.sampler)
    ZERO_CHECK(graph.sampler->record(batch,*graph.logits,sample_buffer,token_bank,
        {0,0,nullptr,full_distribution}));
  for (uint32_t row = 0; row < graph.row_samplers.size(); ++row)
    ZERO_CHECK(graph.row_samplers[row].record(batch,*graph.logits,sample_buffer,graph.sampled,
                                              {row,logit_stride,&token_bank,full_distribution}));
  // Activations die with the submission; only the logits are read by the host.
  // Diagnostic captures preserve one normalized FFN row through arena aliasing;
  // this adds no dispatch, and its readback stays outside performance acceptance.
  std::vector<const Buffer*> host_read{graph.logits};
  if (graph.captured_input) host_read.push_back(graph.captured_input);
  if (graph.captured_head_input) host_read.push_back(graph.captured_head_input);
  ZERO_CHECK(batch.alias_transient(gpu.transient(host_read),graph.width==1));
  ZERO_CHECK(gpu.materialize());
  return batch.prepare(batch.measurements().size()-head_start,true);
}

Status ModelRunner::Impl::validate(std::span<const uint32_t> tokens, uint32_t position) const {
  ZERO_CHECK(healthy());
  if (tokens.empty()) return failure("Empty Inkling input");
  if (position>max_positions || tokens.size()>max_positions-position) return failure("Inkling context is full");
  if (std::ranges::any_of(tokens,[&](uint32_t id) { return id >= config.vocab; }))
    return failure("Token outside Inkling vocabulary");
  return {};
}

Status ModelRunner::Impl::healthy() const {
  if (execution_error) return std::unexpected(*execution_error);
  return {};
}

Status ModelRunner::Impl::check_execution(Status status) {
  if (status) return {};
  // Failed submissions/readback may already have overwritten rolling history.
  // Old logical cursors cannot restore it; this runner must be recreated.
  execution_error=std::move(status.error());
  target_rewind_floor.reset();
  target_greedy_row=draft_greedy_row=0;
  greedy_count=0;
  submitted=nullptr;
  return std::unexpected(*execution_error);
}

Result<std::span<const float>> ModelRunner::Impl::advance(Graph& graph, std::span<const uint32_t> tokens,
                                                bool need_logits) {
  auto& position = graph.draft ? draft_past : past;
  auto& next_row = graph.draft ? draft_greedy_row : target_greedy_row;
  const auto& token_bank = graph.draft ? draft_ids : target_ids;
  ModelStep s{};
  s.past = position;
  s.count = uint32_t(tokens.size());
  // A 1-based row selects the retained GPU result for the pending token.
  // External inputs and speculative proposals still come from this step.
  if (next_row && uint32_t(token_bank.data<int32_t>()[next_row - 1]) == tokens.front())
    s.greedy_row = next_row;
  if (tokens.size() > 1 || !s.greedy_row) s.ids.fill(tokens.back());
  const size_t first = s.greedy_row ? 1 : 0;
  std::ranges::copy(tokens.subspan(first),s.ids.begin() + first);
  for (uint32_t t = 0; t < graph.width; ++t)
    s.tau[t] = 1.0f + config.log_alpha *
        std::log(std::max(1.0f,float(position+t+1)/float(config.log_floor)));
  *step.data<ModelStep>() = s;
  *route_error.data<uint32_t>() = 0u;
  if (sampling && need_logits) {
    // One draw per selected row, from the same stream a CPU sampler uses.
    const uint32_t draws = graph.row_samplers.empty() ? 1 : s.count;
    for (uint32_t row = 0; row < draws; ++row) {
      const double uniform = double(sample_rng() >> 11) * 0x1.0p-53;
      ZERO_ASSIGN(params,sample_params(sampling->temperature,sampling->top_p,uniform));
      sample_buffer.data<SampleParams>()[row] = params;
    }
  }

  auto executed=need_logits ? graph.batch.run(profile_enabled,submit_callback)
                           : graph.batch.run_prefix(submit_callback,profile_enabled);
  ZERO_CHECK(check_execution(submission_context(std::move(executed),graph.width,s.count,position)));
  if (profile_enabled) ZERO_CHECK(check_execution(append_profile(graph,s.count,position,need_logits)));
  submitted = &graph;
  greedy_count = need_logits && greedy_vocab ? (graph.all_logits ? tokens.size() : 1) : 0;
  next_row = uint32_t(greedy_count);
  if (*route_error.data<uint32_t>())
    ZERO_CHECK(check_execution(Status(failure("GPU produced an invalid MoE route",ErrorCode::validation))));
  if (graph.captured_input || graph.captured_head_input) {
    graph.captured_context=position;
    graph.captured_token=tokens.front();
    graph.captured_head_ready=need_logits;
  }
  if (!graph.draft) routed += uint64_t(s.count) * graph.top * graph.states.size();
  if (drafter && !graph.draft) {
    context_start = position;
    context_rows = s.count;
  }
  position += s.count;
  auto& history=graph.draft?draft_history:target_history;
  history.insert(history.end(),tokens.begin(),tokens.end());
  if (graph.draft && position > INKLING_PREFILL_BATCH)
    draft_rewind_floor = std::max(draft_rewind_floor, position - INKLING_PREFILL_BATCH);
  if (!need_logits) return {};
  const size_t count = graph.all_logits ? size_t(s.count) * logit_stride : config.vocab;
  return std::span<const float>{graph.logits->data<float>(),count};
}

Result<std::span<const float>> ModelRunner::Impl::prefill(std::span<const uint32_t> tokens, bool need_logits) {
  ZERO_CHECK(validate(tokens,past));
  target_rewind_floor.reset();
  std::span<const float> logits;
  while (!tokens.empty()) {
    ZERO_ASSIGN(chunk,next_prefill_chunk(tokens.size(),expert_prefill,prefill_width));
    const auto n=chunk.count;
    auto* graph=chunk.width==1 ? decode.get()
        : expert_prefill && chunk.width==INKLING_PREFILL_BATCH ? prompt_tail.get()
        : prompt.get();
    if (!graph) return failure("prefill graph is missing",ErrorCode::internal);
    ZERO_ASSIGN(result,advance(*graph,tokens.first(n),need_logits && n==tokens.size())); logits=result;
    if (graph->all_logits && !logits.empty())
      logits = logits.subspan((n - 1) * logit_stride, config.vocab);
    tokens = tokens.subspan(n);
  }
  return logits;
}

void ModelRunner::Impl::rewind_target(uint32_t position) {
  // Ring capacity keeps the live KV and ShortConv history across a verifier
  // batch. Moving the cursor excludes rejected rows and leaves them for overwrite.
  routed -= uint64_t(past - position) * config.top * states.size();
  target_greedy_row = target_greedy_row && target_rewind_floor ? position - *target_rewind_floor : 0u;
  past = position;
  target_history.resize(position);
  target_rewind_floor.reset();
}

Result<ModelRunner> ModelRunner::create(const GgufFile& file,uint32_t max_positions,Speculation speculation,
                         uint32_t verification_width, DraftRouting draft_routing, uint32_t greedy_vocab,
                         bool expert_prefill, std::optional<ModelSampling> sampling,
                         const MtpModel* speculator, uint32_t mtp_drafts,uint32_t prefill_width,bool cache_counters,
                         std::optional<uint32_t> capture_moe_layer,bool capture_head)
{
  StartupScope startup("Create model runner");
  ZERO_ASSIGN(config,ModelConfig::create(file));
  if (capture_moe_layer && *capture_moe_layer>=config.state_slots())
    return failure("captured MoE layer exceeds the logical model depth");
  if (!max_positions || max_positions>config.context) return failure("Invalid model context length");
  if (!packed_prefill_width(prefill_width)) return failure("prefill width must be a multiple of 64 from 64 through 1024");
  if (verification_width!=INKLING_SMALL_VERIFY_BATCH && verification_width!=INKLING_PREFILL_BATCH)
    return failure("Inkling verification width must be four or eight");
  if (greedy_vocab>config.vocab) return failure("Greedy vocabulary exceeds model vocabulary");
  const bool mtp = speculation==Speculation::mtp;
  if (mtp != (speculator!=nullptr) ||
      (mtp && (!greedy_vocab || expert_prefill ||
               !mtp_drafts || mtp_drafts>=verification_width)))
    return failure("DSpark speculation needs its weights, a visible vocabulary, ordinary prefill "
                   "and one to seven drafts fitting the verifier width minus one");
  if (sampling) {
    if (!greedy_vocab || (speculation!=Speculation::disabled && speculation!=Speculation::ngram && !mtp))
      return failure("GPU sampling needs a visible vocabulary and a GPU verifier or no speculation");
    // Reject bad settings before loading any weights.
    const auto checked=sample_params(sampling->temperature,sampling->top_p,0.0);
    if (!checked) return std::unexpected(checked.error());
  }
  ZERO_ASSIGN(device,VkDeviceContext::create(false,cache_counters));
  uint64_t preparation_bytes=0;
  for (const auto& tensor:file.tensors())
    if (tensor.type==GgufType::NVFP4 || tensor.type==GgufType::Q8_0)
      preparation_bytes+=std::min(tensor.byte_size,UINT64_MAX-preparation_bytes);
  LoadingProgress::begin(preparation_bytes);
  auto context=std::make_unique<VkDeviceContext>(std::move(device));
  const auto slab=std::min<uint64_t>(256ull<<20,std::max<uint64_t>(1ull<<20,preparation_bytes));
  ZERO_ASSIGN(weight_sizes,model_weight_buffer_sizes(*context,file,config));
  ZERO_ASSIGN(weight_arena,BufferArena::device_local(*context,slab,weight_sizes));
  std::unique_ptr<Impl> impl;
  Status initialized;
  {
    BufferArena::Scope weight_scope(*weight_arena);
    ZERO_ASSIGN(weights,ModelWeights::create(*context,file));
    impl=std::make_unique<Impl>(std::move(context),std::move(config),std::move(weights),
                               max_positions,greedy_vocab,expert_prefill);
    impl->sampling=sampling;
    impl->full_distribution=sampling && sampling->top_p==1;
    impl->speculator=speculator;
    impl->mtp_drafts=mtp_drafts;
    impl->prefill_width=prefill_width;
    impl->capture_moe_layer=capture_moe_layer;
    impl->capture_head=capture_head;
    initialized=impl->initialize(speculation,verification_width,draft_routing);
    // Recorded inference owns its final weights; preparation slots and command
    // resources can retire once initialization has completed successfully.
    if (initialized) initialized=impl->weights.finish_preparation();
  }
  // The arena and its allocation worker must retire while impl still owns the
  // Vulkan device, including a failed initialization after context ownership moved.
  weight_arena.reset();
  ZERO_CHECK(initialized);
  LoadingProgress::ready();
  ModelRunner runner(std::move(impl));
  if (expert_prefill && speculation!=Speculation::mtp) {
    runner.recreate_=[&file,max_positions,speculation,verification_width,draft_routing,greedy_vocab,
        expert_prefill,sampling,mtp_drafts,cache_counters,capture_moe_layer,capture_head](uint32_t width)->Result<std::unique_ptr<Impl>> {
      ZERO_ASSIGN(rebuilt,ModelRunner::create(file,max_positions,speculation,verification_width,
          draft_routing,greedy_vocab,expert_prefill,sampling,nullptr,mtp_drafts,width,cache_counters,capture_moe_layer,capture_head));
      return std::move(rebuilt.impl_);
    };
  }
  return runner;
}
ModelRunner::ModelRunner(std::unique_ptr<Impl> impl):impl_(std::move(impl)) {}
Result<ModelHeadCapture> ModelRunner::captured_head() const {
  ZERO_CHECK(ready());ZERO_CHECK(impl_->healthy());
  const auto& graph=*impl_->decode;
  if (!impl_->capture_head || impl_->submitted!=&graph || !graph.captured_head_ready ||
      !graph.captured_head_input || !graph.captured_head_input->mapped() || !graph.logits || !graph.logits->mapped())
    return failure("head capture needs an explicitly retained, completed M1 head submission");
  const auto input=std::span(graph.captured_head_input->data<float>(),impl_->config.hidden);
  const auto logits=std::span(graph.logits->data<float>(),impl_->logit_stride);
  return ModelHeadCapture{graph.captured_context,graph.captured_token,0,
      {input.begin(),input.end()},{logits.begin(),logits.end()}};
}
ModelRunner::~ModelRunner() = default;
Result<ModelHeadCapture> ModelRunner::captured_mtp_head(uint32_t step) const {
  ZERO_CHECK(ready());ZERO_CHECK(impl_->healthy());
  if (!impl_->drafter || !impl_->mtp_capture_ready || !step || step>impl_->mtp_drafts ||
      step>=impl_->mtp_capture_tokens.size())
    return failure("MTP head capture needs a completed draft and a valid one-based step");
  ZERO_ASSIGN(input,impl_->drafter->step_head_input(step));
  ZERO_ASSIGN(logits,impl_->drafter->step_logits(step));
  const auto k=impl_->config.hidden,n=impl_->drafter->config().vocab;
  if (!input->mapped() || !logits->mapped() || input->size()/4<k || logits->size()/4<n)
    return failure("MTP head capture buffers are unavailable",ErrorCode::internal);
  // MtpDrafter's synchronous batch publishes its mapped outputs before return.
  // Copying preserves this snapshot across subsequent drafts and resets.
  const std::span a(input->data<float>(),k),b(logits->data<float>(),n);
  return ModelHeadCapture{impl_->mtp_capture_past,impl_->mtp_capture_tokens[step-1],0,
      {a.begin(),a.end()},{b.begin(),b.end()}};
}
Result<ModelMoeCapture> ModelRunner::captured_moe() const {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  const auto& graph=*impl_->decode;
  if (!impl_->capture_moe_layer || impl_->submitted!=&graph || !graph.captured_input ||
      !graph.captured_input->mapped() || graph.captured_slot>=graph.scratch.size())
    return failure("MoE capture needs an explicitly retained, completed M1 submission");
  const auto routes=graph.scratch[graph.captured_slot].routes();
  const auto input=std::span(graph.captured_input->data<float>(),impl_->config.hidden);
  for (const auto& route:routes)
    if (route.expert>=impl_->config.experts || !std::isfinite(route.weight))
      return failure("captured MoE route is invalid",ErrorCode::validation);
  return ModelMoeCapture{impl_->config.experts,graph.captured_context,*impl_->capture_moe_layer,
      graph.captured_physical,graph.captured_token,{input.begin(),input.end()},{routes.begin(),routes.end()}};
}
ModelRunner::ModelRunner(ModelRunner&&) noexcept=default;
ModelRunner& ModelRunner::operator=(ModelRunner&&) noexcept=default;
Status ModelRunner::ready() const {
  if (recovery_error_) return std::unexpected(*recovery_error_);
  if (!impl_) return failure("model runner has no Vulkan context",ErrorCode::internal);
  return {};
}
Result<const DispatchGraph*> ModelRunner::recorded_graph() const {
  ZERO_CHECK(ready());
  return impl_->decode->batch.recorded_graph();
}

Result<const DispatchGraph*> ModelRunner::prefill_graph() const {
  ZERO_CHECK(ready());
  if (!impl_->prompt) return failure("Prefill graph was not requested");
  return impl_->prompt->batch.recorded_graph();
}

Result<const DispatchGraph*> ModelRunner::verification_graph() const {
  ZERO_CHECK(ready());
  const auto* graph = impl_->verifier();
  if (!graph) return failure("Verification graph was not requested");
  return graph->batch.recorded_graph();
}
ModelExpertUse ModelRunner::last_expert_use() const {
  ModelExpertUse use;
  if (!impl_) return use;
  if (!impl_->submitted) return use;
  std::vector<uint32_t> selected;
  for (const auto& scratch : impl_->submitted->scratch) {
    selected.clear();
    // Inactive rows carry the UINT32_MAX sentinel.
    for (const auto& route : scratch.routes())
      if (route.expert < impl_->config.experts) selected.push_back(route.expert);
    std::ranges::sort(selected);
    for (size_t first = 0; first < selected.size();) {
      size_t next = first + 1;
      while (next < selected.size() && selected[next] == selected[first]) ++next;
      ++use.unique;
      use.shared += next - first > 1;
      first = next;
    }
    use.gate_direct += scratch.gate_direct_slots().size();
  }
  return use;
}

Result<std::string> ModelRunner::mermaid(const AnalyticsOptions* options) const {
  ZERO_CHECK(ready());
  ZERO_ASSIGN(view,recorded_graph());
  const auto& graph=*view;
  std::vector<uint32_t> details;
  for (uint32_t i = 0; i < graph.scopes.size(); ++i)
    if (graph.scopes[i].block == 0 ||
        (graph.scopes[i].block == int32_t(impl_->config.loop_start) && graph.scopes[i].pass == 1))
      details.push_back(i);
  CaptureMetadata metadata;
  metadata.revision = ZERO_SOURCE_REVISION; metadata.working_tree = ZERO_SOURCE_TREE;
  metadata.device = device_description(); metadata.mode = "decode (static)"; metadata.active_batches = {1};
  metadata.timing_scope = "recorded decode graph; no measurements";
  ZERO_ASSIGN(analytics,analyze_dispatches(graph,metadata,{},options ? *options : AnalyticsOptions{}));
  ZERO_ASSIGN(result,graph.mermaid(details,&analytics));
  result.insert(result.find('\n')+1, "  %% M=1 decode; context_limit=" + std::to_string(impl_->max_positions) +
      "; state_slots=" + std::to_string(impl_->states.size()) + "; export submits no GPU work.\n");
  return result;
}
std::string ModelRunner::device_description() const {
  if (!impl_) return {};
  const auto p = impl_->context.properties();
  return std::string(p.deviceName)+" vendorID="+std::to_string(p.vendorID)+" deviceID="+std::to_string(p.deviceID)+
      " driverVersion="+std::to_string(p.driverVersion)+" apiVersion="+std::to_string(p.apiVersion)+
      " queueFamily="+std::to_string(impl_->context.queue_family());
}
Result<std::span<const float>> ModelRunner::forward(uint32_t token, bool logits) {
  ZERO_CHECK(ready());
  const std::span<const uint32_t> ids(&token,1);
  ZERO_CHECK(impl_->validate(ids,impl_->past));
  impl_->target_rewind_floor.reset();
  return impl_->advance(*impl_->decode,ids,logits);
}
Status ModelRunner::set_sampling(const ModelSampling& settings) {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  if (!impl_->sampling) return failure("the runner was created without sampling");
  const auto checked=sample_params(settings.temperature,settings.top_p,0.0);
  if (!checked) return std::unexpected(checked.error());
  if (impl_->full_distribution && settings.top_p!=1) return failure("the runner was recorded for top-p 1");
  impl_->sampling=settings;
  impl_->sample_rng.seed(settings.seed);
  return {};
}
Result<std::span<const float>> ModelRunner::prefill(std::span<const uint32_t> tokens, bool logits) {
  ZERO_CHECK(ready());
  if (!fallback_enabled_ || !recreate_) return impl_->prefill(tokens,logits);
  // Snapshot before the first chunk: successful chunks preceding a loss must
  // also be replayed, since rolling rings cannot be restored by a cursor alone.
  ZERO_CHECK(impl_->validate(tokens,impl_->past));
  const std::vector<uint32_t> requested(tokens.begin(),tokens.end());
  const auto target=impl_->target_history,draft=impl_->draft_history;
  const auto rng=impl_->sample_rng;
  const auto settings=impl_->sampling;
  const auto callback=impl_->submit_callback;
  const bool profiling=impl_->profile_enabled;
  auto result=impl_->prefill(requested,logits);
  while (!result) {
    const uint32_t previous=impl_->prefill_width;
    const auto next=prefill_retry_batch(result.error(),previous);
    if (!next) return result;
    if (fallback_notice_) {
      auto notice=fallback_notice_(previous,*next);
      if (!notice) {
        if (notice.error().code==ErrorCode::invalid_argument) notice.error().code=ErrorCode::internal;
        return std::unexpected(std::move(notice.error()));
      }
    }
    const auto original=result.error();
    // Drop every failed device resource before allocating replacement weights.
    impl_.reset();
    auto rebuilt=recreate_(*next);
    if (!rebuilt) {
      recovery_error_=rebuilt.error();
      if (recovery_error_->code==ErrorCode::invalid_argument) recovery_error_->code=ErrorCode::internal;
      recovery_error_->message=original.message+"; recreating with prefill batch "+
          std::to_string(*next)+" failed: "+recovery_error_->message;
      return std::unexpected(*recovery_error_);
    }
    impl_=*std::move(rebuilt);
    impl_->submit_callback=callback;
    Status replay{};
    if (!draft.empty()) replay=draft_prefill(draft);
    if (replay && !target.empty()) {
      auto prefix=impl_->prefill(target,false);
      if (!prefix) replay=std::unexpected(prefix.error());
    }
    impl_->sampling=settings;
    impl_->sample_rng=rng;
    impl_->profile_enabled=profiling;
    if (!replay) result=std::unexpected(replay.error());
    else result=impl_->prefill(requested,logits);
  }
  return result;
}
void ModelRunner::allow_prefill_fallback(bool enabled,PrefillFallbackNotice notice) {
  fallback_enabled_=enabled; fallback_notice_=std::move(notice);
}
uint32_t ModelRunner::prefill_batch() const { return impl_?impl_->prefill_width:0; }

Status ModelRunner::warmup(uint32_t token) {
  ZERO_CHECK(ready());
  if (impl_->past || impl_->draft_past) return failure("Warmup requires an empty sequence");
  const std::span<const uint32_t> ids(&token,1);
  ZERO_CHECK(impl_->validate(ids,0));
  const bool profiling = std::exchange(impl_->profile_enabled,false);
  const auto sampling_state=impl_->sample_rng;
  auto warmed = impl_->advance(impl_->prompt?*impl_->prompt:*impl_->decode,ids,true);
  impl_->profile_enabled = profiling;
  impl_->sample_rng=sampling_state;
  ZERO_CHECK(warmed);
  // At position zero, attention and ShortConv ignore the tentative cache row.
  impl_->rewind_target(0);
  return {};
}

Status ModelRunner::draft_prefill(std::span<const uint32_t> tokens) {
  ZERO_CHECK(ready());
  if (!impl_->draft_prompt) return failure("Draft graph was not requested");
  ZERO_CHECK(impl_->validate(tokens,impl_->draft_past));
  while (!tokens.empty()) {
    const auto n = std::min<size_t>(tokens.size(), INKLING_PREFILL_BATCH);
    ZERO_CHECK(impl_->advance(n==1?*impl_->draft_decode:*impl_->draft_prompt,tokens.first(n),false));
    tokens = tokens.subspan(n);
  }
  return {};
}

Result<std::span<const float>> ModelRunner::draft_forward(uint32_t token, bool logits) {
  ZERO_CHECK(ready());
  if (!impl_->draft_decode) return failure("Draft graph was not requested");
  const std::span<const uint32_t> ids(&token,1);
  ZERO_CHECK(impl_->validate(ids,impl_->draft_past));
  return impl_->advance(*impl_->draft_decode, ids, logits);
}

Result<std::span<const float>> ModelRunner::verify(std::span<const uint32_t> tokens) {
  ZERO_CHECK(ready());
  auto* graph = impl_->verifier();
  if (impl_->adaptive_verifier && tokens.size()<=INKLING_SMALL_VERIFY_BATCH)
    graph=impl_->adaptive_verifier.get();
  if (!graph) return failure("Verification graph was not requested");
  if (tokens.size()>graph->width) return failure("Verification batch exceeds the recorded width");
  ZERO_CHECK(impl_->validate(tokens,impl_->past));
  const auto position = impl_->past;
  ZERO_ASSIGN(logits,impl_->advance(*graph,tokens,true));
  impl_->target_rewind_floor = position;
  return logits;
}

Status ModelRunner::rewind(uint32_t position) {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  if (!impl_->target_rewind_floor || position < *impl_->target_rewind_floor || position > impl_->past)
    return failure("Target rewind is outside the tentative batch");
  impl_->rewind_target(position);
  return {};
}

Result<std::span<const int32_t>> ModelRunner::mtp_draft(uint32_t pending) {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  impl_->mtp_capture_ready=false;
  if (!impl_->drafter) return failure("DSpark speculation was not requested");
  const auto past = impl_->past, start = impl_->context_start;
  if (pending >= impl_->config.vocab || !past || past <= start || past - start > impl_->context_rows)
    return failure("a draft follows the context of the latest target submission");
  auto drafted = impl_->drafter->draft(pending, past, past - 1 - start, impl_->profile_enabled);
  if (!drafted) {
    ZERO_CHECK(impl_->check_execution(Status(std::unexpected(drafted.error()))));
  }
  if (impl_->profile_enabled) {
    ZERO_ASSIGN(measured,impl_->drafter->batch().profile());
    auto& profile = impl_->profile_data;
    profile.submissions.push_back({measured.graph,profile.entries.size(),measured.entries.size(),
        measured.total_ms,measured.timestamp_resolution_us,uint32_t(drafted->size()),past,true,true});
    profile.total_ms += measured.total_ms;
    for (const auto& entry : measured.entries)
      profile.entries.push_back({entry.name, entry.gpu_ms, entry.modeled_bytes, entry.start_ms,
                                 entry.dispatch, entry.runtime_grid});
  }
  if (drafted->empty() || drafted->size()!=impl_->mtp_drafts ||
      drafted->size()>=impl_->mtp_capture_tokens.size())
    return failure("draft token count exceeds capture metadata",ErrorCode::internal);
  impl_->mtp_capture_past=past;
  impl_->mtp_capture_tokens[0]=pending;
  for (size_t i=0;i<drafted->size();++i) impl_->mtp_capture_tokens[i+1]=uint32_t((*drafted)[i]);
  impl_->mtp_capture_ready=true;
  return drafted;
}

bool ModelRunner::mtp_adaptive() const {
  return impl_ && impl_->drafter && impl_->drafter->staged();
}
bool ModelRunner::mtp_head_proxy() const {
  return impl_ && impl_->drafter && impl_->drafter->head_proxy();
}
uint32_t ModelRunner::mtp_short_drafts() const {
  return impl_ && impl_->drafter ? impl_->drafter->short_drafts() : 0;
}

uint32_t ModelRunner::last_batch_width() const {
  return impl_ && impl_->submitted ? impl_->submitted->width : 0;
}

Result<SpeculativeRound> ModelRunner::mtp_round(uint32_t pending,uint32_t maximum,size_t vocab) {
  using namespace model_cli_detail;
  using Clock=std::chrono::steady_clock;
  const auto elapsed=[](auto start) { return std::chrono::duration<double,std::milli>(Clock::now()-start).count(); };
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  if (!mtp_adaptive() || maximum>impl_->mtp_drafts || !vocab || vocab!=impl_->greedy_vocab ||
      pending>=impl_->config.vocab || !impl_->past || impl_->past<=impl_->context_start ||
      impl_->past-impl_->context_start>impl_->context_rows)
    return failure("invalid adaptive MTP round");
  if (impl_->profile_enabled)
    return failure("adaptive MTP dispatch profiling is not supported",ErrorCode::unsupported);
  impl_->mtp_capture_ready=false;
  const auto started=Clock::now();
  const auto distribution=[&](std::span<const float> logits)->Result<SamplingDistribution> {
    std::vector<float> scaled(logits.begin(),logits.end());
    const double temperature=impl_->sampling ? impl_->sampling->temperature : 1;
    for (auto& x:scaled) x=float(double(x)/temperature);
    return nucleus(scaled,impl_->sampling ? impl_->sampling->top_p : 1);
  };
  std::vector<SamplingDistribution> q;
  std::vector<double> chances;
  std::vector<uint32_t> proposals;
  const auto pick=[&](uint32_t step,std::span<const float> logits)->Result<int32_t> {
    ZERO_ASSIGN(confidence,impl_->drafter->step_confidence(step));
    chances.push_back(confidence);
    if (!impl_->sampling) return impl_->drafter->step_token(step);
    ZERO_ASSIGN(probabilities,distribution(logits));
    ZERO_ASSIGN(token,probabilities.draw(impl_->sample_rng));
    q.push_back(std::move(probabilities)); return token;
  };
  if (maximum) {
    auto drafted=impl_->drafter->staged_draft(pending,impl_->past,
        impl_->past-1-impl_->context_start,maximum,pick,
        [&] { return impl_->mtp_window.extend(chances,maximum,elapsed(started),
            impl_->drafter->head_ms()/double(chances.size())*double(maximum-chances.size())); });
    if (!drafted) {
      ZERO_CHECK(impl_->check_execution(Status(std::unexpected(drafted.error()))));
      return std::unexpected(drafted.error());
    }
    proposals.assign(drafted->begin(),drafted->end());
  }
  SpeculativeRound result;
  result.draft_ms=elapsed(started);
  const auto computed=uint32_t(proposals.size());
  result.computed_drafts=computed;
  // Sampled proposals must not be censored after seeing their draws: that
  // would change q. Every computed prefix is verified; tail eligibility is
  // decided before drawing its next row. Greedy prefixes may be shortened freely.
  const auto selected=impl_->sampling ? computed : impl_->mtp_window.choose(chances,result.draft_ms);
  proposals.resize(std::min<size_t>(selected,proposals.size()));
  result.proposed=proposals.size();
  const auto verify_start=Clock::now();
  std::vector<uint32_t> input{pending};
  input.insert(input.end(),proposals.begin(),proposals.end());
  ZERO_ASSIGN(logits,input.size()==1 ? forward(pending) : verify(input));
  result.target_width=last_batch_width();
  if (logits.size()<(input.size()-1)*logits_stride()+vocab)
    return failure("adaptive verifier did not publish every logit row",ErrorCode::internal);
  for (size_t row=0;row<input.size();++row) {
    const auto scores=logits.subspan(row*logits_stride(),vocab);
    if (impl_->sampling) {
      ZERO_ASSIGN(p,distribution(scores));
      if (row<proposals.size()) {
        ZERO_ASSIGN(replacement,reject_draft(int32_t(proposals[row]),p,q[row],impl_->sample_rng));
        if (replacement) { result.tokens.push_back(*replacement); break; }
        result.tokens.push_back(int32_t(proposals[row]));
      } else {
        ZERO_ASSIGN(token,p.draw(impl_->sample_rng)); result.tokens.push_back(token);
      }
    } else {
      ZERO_ASSIGN(token,greedy_token(scores,*this,row)); result.tokens.push_back(token);
      if (row<proposals.size() && uint32_t(token)!=proposals[row]) break;
    }
  }
  result.accepted=result.tokens.size()-1;
  result.verify_ms=elapsed(verify_start);
  impl_->mtp_window.observe(uint32_t(result.proposed),uint32_t(result.accepted),result.verify_ms,
      std::span(chances).first(result.proposed));
  return result;
}

std::span<const float> ModelRunner::mtp_hidden() const {
  if (!impl_) return {};
  if (!impl_->drafter) return {};
  const auto& hidden = impl_->drafter->hidden();
  return {hidden.data<float>(), size_t(impl_->drafter->config().block) * impl_->config.hidden};
}

Status ModelRunner::reset() {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  // Synchronous submissions finish prior readers; carry-state compute barriers
  // order the clear and publish it to the next inference submission.
  ZERO_CHECK(impl_->check_execution(impl_->lifecycle->clear()));
  if (impl_->drafter) impl_->drafter->reset();
  impl_->mtp_window.reset();
  impl_->mtp_capture_ready=false;
  impl_->context_start = impl_->context_rows = 0;
  impl_->past = impl_->draft_past = impl_->draft_rewind_floor = 0;
  impl_->target_history.clear(); impl_->draft_history.clear();
  impl_->target_greedy_row = impl_->draft_greedy_row = 0;
  impl_->target_rewind_floor.reset();
  impl_->greedy_count = 0;
  impl_->submitted = nullptr;
  impl_->routed = 0;
  if (impl_->sampling) impl_->sample_rng.seed(impl_->sampling->seed);
  return {};
}

Status ModelRunner::synchronize() {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  const auto result=vkQueueWaitIdle(impl_->context.queue());
  if (result!=VK_SUCCESS)
    return impl_->check_execution(Status(failure("vkQueueWaitIdle returned "+std::to_string(result),ErrorCode::vulkan)));
  return {};
}

Result<bool> ModelRunner::state_clear() const {
  ZERO_CHECK(ready());ZERO_CHECK(impl_->healthy());
  auto cleared=impl_->lifecycle->zero();
  if (!cleared) ZERO_CHECK(impl_->check_execution(Status(std::unexpected(cleared.error()))));
  return *cleared && (!impl_->drafter || impl_->drafter->state_clear());
}

Status ModelRunner::rewind_draft(uint32_t position) {
  ZERO_CHECK(ready());
  ZERO_CHECK(impl_->healthy());
  if (!impl_->draft_decode || position < impl_->draft_rewind_floor || position > impl_->draft_past)
    return failure("Draft rewind exceeds retained history");
  impl_->draft_past = position;
  impl_->draft_history.resize(position);
  impl_->draft_greedy_row = 0;
  return {};
}

size_t ModelRunner::logits_stride() const { return impl_?impl_->logit_stride:0; }
size_t ModelRunner::vocabulary_size() const { return impl_?impl_->config.vocab:0; }
uint32_t ModelRunner::verification_width() const {
  if (!impl_) return 0;
  const auto* graph = impl_->verifier();
  return graph ? graph->width : 1;
}
uint32_t ModelRunner::draft_top_k() const {
  if (!impl_) return 0;
  return impl_->draft_decode ? impl_->draft_decode->top : 0;
}
std::span<const int32_t> ModelRunner::greedy_tokens(size_t vocab) const {
  if (!impl_) return {};
  if (!impl_->greedy_count || vocab != impl_->greedy_vocab) return {};
  if (!impl_->submitted->row_samplers.empty())
    return {impl_->submitted->sampled.data<int32_t>(), impl_->greedy_count};
  const auto& token_bank = impl_->submitted->draft ? impl_->draft_ids : impl_->target_ids;
  return {token_bank.data<int32_t>(), impl_->greedy_count};
}
void ModelRunner::on_submit(std::function<Status()> callback) {
  if (!impl_) return;
  impl_->submit_callback = std::move(callback);
}
Result<double> ModelRunner::last_gpu_ms() const {
  ZERO_CHECK(ready());
  if (!impl_->submitted) return failure("No Inkling graph has been submitted");
  ZERO_ASSIGN(timing,impl_->submitted->batch.timings());
  return timing.total_ms;
}
void ModelRunner::enable_profile(bool enabled) { if (impl_) impl_->profile_enabled = enabled; }
uint32_t ModelRunner::cache_counter_groups() const { return impl_ ? uint32_t(impl_->context.cache_counter_catalog().groups.size()) : 0; }
Status ModelRunner::set_cache_counter_group(std::optional<uint32_t> group) {
  ZERO_CHECK(ready());return impl_->context.set_cache_counter_group(group);
}
ModelProfile ModelRunner::profile() const { return impl_?impl_->profile_data:ModelProfile{}; }
void ModelRunner::clear_profile() { if (impl_) impl_->profile_data = {}; }
bool profile_timestamps_sane(const ModelProfile& profile) {
  if (!(profile.total_ms >= 0.0) || !std::isfinite(profile.total_ms)) return false;
  for (const auto& entry : profile.entries) {
    if (!(entry.gpu_ms >= 0.0) || !std::isfinite(entry.gpu_ms) ||
        !(entry.start_ms >= 0.0) || !std::isfinite(entry.start_ms) ||
        entry.start_ms+entry.gpu_ms > profile.total_ms+1e-3) return false;
  }
  size_t covered = 0; double elapsed = 0;
  for (const auto& s : profile.submissions) {
    if (s.first_entry != covered || covered > profile.entries.size() || s.entry_count > profile.entries.size()-covered ||
        !std::isfinite(s.gpu_ms) || s.gpu_ms < 0) return false;
    for (const auto& e : std::span(profile.entries).subspan(covered,s.entry_count))
      if (e.start_ms+e.gpu_ms > s.gpu_ms+1e-3) return false;
    covered += s.entry_count; elapsed += s.gpu_ms;
  }
  if (!profile.submissions.empty() && (covered != profile.entries.size() || !std::isfinite(elapsed) ||
                                      std::abs(elapsed-profile.total_ms) > 1e-3)) return false;
  // Independent intervals may overlap; their sum need not fit the pass.
  return true;
}
uint32_t ModelRunner::state_slots() const { return impl_?impl_->config.state_slots():0; }
uint32_t ModelRunner::position() const { return impl_?impl_->past:0; }
double ModelRunner::mean_active_experts() const {
  return position() ? double(impl_->routed)/(uint64_t(position())*state_slots()) : 0.0;
}
}
