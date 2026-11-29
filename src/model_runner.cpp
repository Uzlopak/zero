#include "model_runner.hpp"
#include "model_gpu.hpp"
#include "model_moe.hpp"
#include "specialization_ids.hpp"

#include <cmath>
#include <optional>
#include <stdexcept>

namespace zero {
namespace {
struct alignas(16) ModelStep {
  uint32_t past, count, greedy_row, reserved;
  std::array<uint32_t, INKLING_EXPERT_PREFILL_BATCH> ids;
  std::array<float, INKLING_EXPERT_PREFILL_BATCH> tau;
};
static_assert(offsetof(ModelStep,ids) == 16 && offsetof(ModelStep,tau) == 272);
static_assert(sizeof(ModelStep) == 16 + 2 * INKLING_EXPERT_PREFILL_BATCH * sizeof(uint32_t));
}
struct ModelRunner::Impl {
  using Bank = std::vector<const Buffer*>;

  VkDeviceContext context{false};
  ModelConfig config;
  ModelWeights weights;
  ModelMoeSpec moe_spec;
  std::vector<std::unique_ptr<ModelMoeWeights>> experts;
  std::vector<ModelState> states, draft_states;
  struct Graph {
    uint32_t width;
    uint32_t passes, top;
    bool draft, all_logits;
    std::vector<ModelState>& states;
    std::vector<ModelMoeScratch> scratch;
    KernelBatch batch;
    ModelGpu gpu;
    const Buffer* logits = nullptr;
    Graph(VkDeviceContext& ctx, const ModelConfig& config, ModelMoeSpec moe,
          const Buffer& step, uint32_t batch_width, std::vector<ModelState>& graph_states,
          bool is_draft = false, bool row_logits = false)
        : width(batch_width), passes(is_draft ? 1 : config.passes),
          top(moe.top), draft(is_draft),
          all_logits(row_logits), states(graph_states), batch(ctx,64 * states.size() + 16),
          gpu(ctx,batch,config,step,width,row_logits) {
      scratch.reserve(states.size());
      for (size_t i = 0; i < states.size(); ++i) scratch.emplace_back(ctx,moe,width);
    }
  };
  Buffer step, route_error, target_ids, draft_ids;
  std::unique_ptr<Graph> decode, prompt, small_verifier, draft_decode, draft_prompt;
  const Graph* submitted = nullptr;
  size_t greedy_count = 0;
  uint32_t greedy_vocab;
  uint32_t target_greedy_row = 0, draft_greedy_row = 0;
  std::function<void()> submit_callback;
  bool expert_prefill = false;
  bool profile_enabled = false;
  ModelProfile profile_data;
  uint32_t past = 0, max_positions;
  uint32_t draft_past = 0, draft_rewind_floor = 0, logit_stride = 0;
  std::optional<uint32_t> target_rewind_floor;
  uint64_t routed = 0;

  Impl(const GgufFile&, uint32_t, Speculation, uint32_t verification_width, DraftRouting,
       uint32_t greedy_vocab, bool expert_prefill);
  const Buffer& record_block(Graph&, uint32_t physical, uint32_t slot, const Buffer& input,
                             Bank& blocks, const Buffer* message);
  const Buffer& record_control(ModelGpu&, std::string_view prefix, const Buffer& input,
                               const Buffer& message, uint32_t branch, ModelMatrix norm,
                               const Buffer* supplied_rank = nullptr);
  void record(Graph&);
  std::span<const float> advance(Graph&, std::span<const uint32_t>, bool need_logits);
  std::span<const float> prefill(std::span<const uint32_t>, bool need_logits);
  void validate(std::span<const uint32_t>, uint32_t position) const;
  void rewind_target(uint32_t);
  Graph* verifier() const;
  void append_profile(const Graph&);
};

ModelRunner::Impl::Impl(const GgufFile& file, uint32_t positions, Speculation speculation,
                       uint32_t verification_width, DraftRouting draft_routing, uint32_t visible_vocab,
                       bool expert_prefill_)
    : config(file), weights(context,file),
      moe_spec{config.hidden,config.intermediate,config.experts,config.top,
               config.situ_beta,config.situ_linear_beta,config.route_scale},
      step(kernel_buffer(context,sizeof(ModelStep))),
      route_error(kernel_buffer(context,sizeof(uint32_t))),
      target_ids(kernel_buffer(context, INKLING_EXPERT_PREFILL_BATCH * sizeof(int32_t))),
      draft_ids(kernel_buffer(context,sizeof(int32_t))),
      greedy_vocab(visible_vocab), expert_prefill(expert_prefill_), max_positions(positions) {
  if (!positions || positions > config.context) throw std::invalid_argument("Invalid model context length");
  if (verification_width != INKLING_SMALL_VERIFY_BATCH && verification_width != INKLING_PREFILL_BATCH)
    throw std::invalid_argument("Inkling verification width must be four or eight");
  if (greedy_vocab > config.vocab) throw std::invalid_argument("Greedy vocabulary exceeds model vocabulary");
  const auto [h,i,e] = std::array{config.hidden,config.intermediate,config.experts};
  const std::vector<float> unit_scale(e,1.0f);
  experts.reserve(config.blocks);
  for (uint32_t p = 0; p < config.blocks; ++p) {
    const auto prefix = "blk." + std::to_string(p) + ".";
    const auto gate = prefix + "ffn_gate_up_exps";
    const auto down = prefix + "ffn_down_exps";
    const auto type = weights.tensor(gate+".weight").type;
    if (type != GgufType::NVFP4 && type != GgufType::Q8_0)
      throw std::invalid_argument("Unsupported Inkling MoE format for " + gate);
    const auto scale = [&](const std::string& name) -> std::span<const float> {
      if (type == GgufType::Q8_0 && !weights.has(name+".scale")) return unit_scale;
      return weights.f32(name+".scale",{e});
    };
    experts.push_back(std::make_unique<ModelMoeWeights>(context,moe_spec,ModelMoeInputs{
        weights.raw(gate+".weight",type,{h,2*i,e}),weights.raw(down+".weight",type,{i,h,e}),
        weights.f32(prefix+"ffn_gate_inp.weight",{h,e}),weights.f32(prefix+"exp_probs_b.bias",{e}),
        scale(gate),scale(down),type == GgufType::Q8_0}));
  }
  const auto slots = config.state_slots();
  states.reserve(slots);
  for (uint32_t slot = 0; slot < slots; ++slot) {
    const auto physical = slot < config.blocks ? slot :
        config.loop_start + (slot - config.blocks) % (config.loop_end - config.loop_start);
    states.emplace_back(context,config,physical,positions);
  }
  decode = std::make_unique<Graph>(context,config,moe_spec,step,1,states);
  record(*decode);
  const bool batched = speculation == Speculation::batched || speculation == Speculation::ngram;
  const bool small_batch = batched && verification_width == INKLING_SMALL_VERIFY_BATCH;
  if (max_positions > 1 || batched) {
      prompt = std::make_unique<Graph>(context,config,moe_spec,step,
          expert_prefill ? INKLING_EXPERT_PREFILL_BATCH : INKLING_PREFILL_BATCH,states,
                                    false,batched && !small_batch);
    record(*prompt);
  }
  if (small_batch) {
    small_verifier = std::make_unique<Graph>(context,config,moe_spec,step,verification_width,states,false,true);
    record(*small_verifier);
  }
  if (speculation == Speculation::batched || speculation == Speculation::scalar) {
    draft_states.reserve(config.blocks);
    for (uint32_t p = 0; p < config.blocks; ++p)
      draft_states.emplace_back(context,config,p,positions);
    auto draft_spec = moe_spec;
    if (draft_routing == DraftRouting::top_two) draft_spec.top = std::min(config.experts, 2u);
    draft_decode = std::make_unique<Graph>(context,config,draft_spec,step,1,draft_states,true);
    record(*draft_decode);
    draft_prompt = std::make_unique<Graph>(context,config,draft_spec,step,INKLING_PREFILL_BATCH,
                                          draft_states,true);
    record(*draft_prompt);
  }
}

ModelRunner::Impl::Graph* ModelRunner::Impl::verifier() const {
  if (small_verifier) return small_verifier.get();
  return prompt && prompt->all_logits ? prompt.get() : nullptr;
}

void ModelRunner::Impl::append_profile(const Graph& graph) {
  const auto measured = graph.batch.profile();
  profile_data.total_ms += measured.total_ms;
  for (const auto& entry : measured.entries)
    profile_data.entries.push_back({entry.name, entry.gpu_ms, entry.modeled_bytes});
}

const Buffer& ModelRunner::Impl::record_control(ModelGpu& gpu, std::string_view prefix, const Buffer& input,
                                                const Buffer& message, uint32_t branch, ModelMatrix norm,
                                                const Buffer* supplied_rank) {
  constexpr std::array names{"q","k","v","ffn"};
  const auto base = std::string(prefix) + "loop_" + names[branch] + "_ctrl_";
  const auto h = config.hidden, r = config.rank;
  return gpu.control_norm(input,message,branch,weights.matrix(base+"down.weight",2*h,r),
      weights.matrix(base+"gain.weight",r,h),weights.matrix(base+"forget.weight",r,h),norm,supplied_rank);
}

const Buffer& ModelRunner::Impl::record_block(Graph& graph, uint32_t p, uint32_t slot,
                                              const Buffer& input, Bank& blocks,
                                              const Buffer* messages) {
  auto& gpu = graph.gpu;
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
  const bool fused_depth = messages && graph.width==1 && has_mix &&
      weights.tensor(prefix+"attn_res_query.weight").type==GgufType::F32;
  const Buffer* shared_mix = nullptr;
  if (has_mix && messages && a.sliding && !fused_depth)
    shared_mix = &gpu.mix(blocks,input,matrix("attn_res_query",h,1));
  constexpr std::array norm_names{"attn_q_inp_norm","attn_k_inp_norm","attn_v_inp_norm"};
  if (messages) {
    std::array<ModelMatrix,3> down, gain, forget, norms;
    constexpr std::array branch_names{"q","k","v"};
    for (uint32_t j = 0; j < 3; ++j) {
      if (has_mix && !fused_depth) normalized[j] = a.sliding ? shared_mix :
          &gpu.mix(blocks,input,matrix("attn_res_query",h,3),nullptr,j);
      const auto base = "loop_" + std::string(branch_names[j]) + "_ctrl_";
      down[j] = matrix(base+"down",2*h,config.rank);
      gain[j] = matrix(base+"gain",config.rank,h);
      forget[j] = matrix(base+"forget",config.rank,h);
      norms[j] = matrix(a.sliding ? "attn_norm" : norm_names[j],h,1);
    }
    normalized = fused_depth ? gpu.control_qkv_mix_norm(blocks,input,
        matrix("attn_res_query",h,a.sliding?1u:3u),*messages,down,gain,forget,norms) :
        gpu.control_qkv_norm(normalized,*messages,down,gain,forget,norms);
  } else {
    for (uint32_t j = 0; j < 3; ++j) {
      if (a.sliding && j != 0) { normalized[j] = normalized[0]; continue; }
      auto w = matrix(a.sliding ? "attn_norm" : norm_names[j],h,1);
      normalized[j] = has_mix ?
          &gpu.mix(blocks,input,matrix("attn_res_query",h,a.sliding ? 1 : 3),&w,a.sliding ? UINT32_MAX : j) :
          &gpu.norm(input,1,h,&w);
    }
  }

  const auto [q0,k0,v0,gate,sink,r] = gpu.attention_projections(normalized,
      weights.qkv(prefix,h,q,kv),matrix("attn_gate",h,q),matrix("attn_sink_proj",h,a.heads),
      matrix("attn_rel",h,config.relative*a.heads),q,kv);
  const Buffer* k_dynamic = nullptr;
  const Buffer* v_dynamic = nullptr;
  if (!a.sliding) {
    const auto n = config.taps * a.kv_heads;
    k_dynamic = &gpu.dense("key_dynamic_taps",*normalized[1],matrix("attn_k_conv_proj",h,n));
    v_dynamic = &gpu.dense("value_dynamic_taps",*normalized[2],matrix("attn_v_conv_proj",h,n));
  }
  const auto q_clip = matrix("attn_q_clip",d,a.heads);
  const auto r_clip = matrix("attn_rel_clip",config.relative,a.heads);
  const auto post = gpu.qkv_post(*q0,*k0,*v0,*r,matrix("attn_k_conv",config.taps,kv),
      matrix("attn_v_conv",config.taps,kv),q_clip,r_clip,state,p,k_dynamic,v_dynamic);
  const auto bias = matrix("attn_rel_bias",config.relative,a.sliding ? config.window : config.extent);
  const auto& gated = gpu.attention(*post[0],*post[1],*post[2],*post[3],*bias.payload,*sink,state,p,gate);
  const auto& projected = gpu.dense("attention_project",gated,matrix("attn_output",q,h));
  const bool starts_block = p % config.block_span == 0;
  if (starts_block) blocks.push_back(&input);
  const auto norm = matrix("ffn_norm",h,1);
  const bool routed = graph.width==1 && !messages;
  const auto routing = routed ? std::optional(experts[p]->routing(graph.scratch[slot],&route_error))
                              : std::nullopt;
  const Buffer* rank = graph.width==1 && messages ? &gpu.allocate(config.rank) : nullptr;
  const ModelLoopProjection loop{messages,
      rank ? matrix("loop_ffn_ctrl_down",2*h,config.rank) : ModelMatrix{},rank};
  const auto boundary = gpu.attention_boundary(blocks,input,projected,
      matrix("attn_post_conv",config.taps,h),state.convolution[2],matrix("ffn_res_query",h,1),
      messages ? nullptr : &norm,!starts_block,routing ? &*routing : nullptr,rank ? &loop : nullptr);
  const auto& residual = *boundary[0];
  const auto* normalized_ffn = messages ? &record_control(gpu,prefix,*boundary[1],*messages,3,norm,rank) : boundary[1];
  const auto& expert_out = gpu.allocate(size_t(graph.width) * h);
  const auto post_weights = matrix("ffn_post_conv",config.taps,h);
  const uint32_t ring = config.taps-1 + (graph.width == INKLING_EXPERT_PREFILL_BATCH ?
      INKLING_EXPERT_PREFILL_BATCH : INKLING_PREFILL_BATCH);
  const ModelMoeEpilogue epilogue{post_weights.payload,&state.convolution[3],&residual,config.taps,ring};
  experts[p]->record(graph.batch,*normalized_ffn,expert_out,graph.scratch[slot],&step,&route_error,&epilogue,routed);
  return expert_out;
}

void ModelRunner::Impl::record(Graph& graph) {
  auto& gpu = graph.gpu;
  auto& batch = graph.batch;
  const auto h = config.hidden;
  const auto emb = weights.matrix("token_embd.weight",h,uint32_t(weights.tensor("token_embd.weight").shape.at(1)));
  const auto emb_norm = weights.matrix("token_embd_norm.weight",h,1);
  if (emb.n < config.vocab) throw std::invalid_argument("Vocabulary exceeds embedding tensor");
  batch.set_scope({"Q8_0 Embedding + RMSNorm"});
  const auto* x = &gpu.embed_norm(step,graph.draft ? draft_ids : target_ids,emb,emb_norm);

  uint32_t logical = 0;
  const auto begin_block = [&](uint32_t physical, int32_t pass) {
    const auto label = "Block " + std::to_string(physical) + " / logical " + std::to_string(logical) +
        (pass >= 0 ? " / core pass " + std::to_string(pass+1) + "/" + std::to_string(graph.passes) : "") +
        (pass > 0 ? " / rank-" + std::to_string(config.rank) + " gates" : "");
    batch.set_scope({label,int32_t(physical),pass,int32_t(logical++)});
  };

  Bank blocks;
  for (uint32_t p = 0; p < config.loop_start; ++p) {
    begin_block(p,-1);
    x = &record_block(graph,p,p,*x,blocks,nullptr);
  }
  const auto* prelude = x;
  const auto prelude_blocks = blocks;
  for (uint32_t pass = 0; pass < graph.passes; ++pass) {
    auto* previous_out = x;
    Bank previous_blocks;
    if (pass) {
      // The previous pass exposes its completed blocks after the first core block.
      previous_blocks.assign(blocks.begin()+prelude_blocks.size()+1,blocks.end());
      x = prelude;
      blocks = prelude_blocks;
    }
    for (uint32_t p = config.loop_start; p < config.loop_end; ++p) {
      begin_block(p,int32_t(pass));
      const Buffer* messages = nullptr;
      if (pass) {
        const auto name = "blk."+std::to_string(p)+".loop_msg_query.weight";
        messages = &gpu.mix(previous_blocks,*previous_out,weights.matrix(name,h,4));
      }
      const auto slot = pass ? config.blocks+(pass-1)*(config.loop_end-config.loop_start)+p-config.loop_start : p;
      x = &record_block(graph,p,slot,*x,blocks,messages);
    }
  }
  for (uint32_t p = config.loop_end; p < config.blocks; ++p) {
    begin_block(p,-1);
    x = &record_block(graph,p,p,*x,blocks,nullptr);
  }

  const auto prefill_count = batch.measurements().size();
  batch.set_scope({"OutputNorm + depth mix"});
  const auto output_norm = weights.matrix("output_norm.weight",h,1);
  const auto& normalized = gpu.mix(blocks,*x,weights.matrix("output_res_query.weight",h,1),&output_norm);
  const auto w = weights.matrix("output.weight",h,emb.n);
  logit_stride = w.n;
  batch.set_scope({"Q8_0 LM Head + softcap / greedy"});
  const auto& head_input = graph.all_logits ? normalized : gpu.last_row(normalized);
  const auto head_rows = graph.all_logits ? graph.width : 1;
  const auto head = gpu.lm_head(head_input,w,head_rows,greedy_vocab);
  graph.logits = head.logits;
  if (greedy_vocab)
    batch.add("greedy merge", "inkling_greedy",
              {head_rows,logit_stride,greedy_vocab,head.partial_count,INKLING_GREEDY_HEAD_MERGE},
              {1,head_rows,1},{{1,*head.partials},{2,graph.draft ? draft_ids : target_ids,true},{10,step}});
  batch.prepare(batch.measurements().size()-prefill_count,true);
}

void ModelRunner::Impl::validate(std::span<const uint32_t> tokens, uint32_t position) const {
  if (tokens.empty()) throw std::invalid_argument("Empty Inkling input");
  if (tokens.size() > max_positions - position) throw std::out_of_range("Inkling context is full");
  if (std::ranges::any_of(tokens,[&](uint32_t id) { return id >= config.vocab; }))
    throw std::out_of_range("Token outside Inkling vocabulary");
}

std::span<const float> ModelRunner::Impl::advance(Graph& graph, std::span<const uint32_t> tokens,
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

  if (need_logits) {
    graph.batch.run(profile_enabled, submit_callback);
    if (profile_enabled) append_profile(graph);
  } else {
    graph.batch.run_prefix(submit_callback);
  }
  submitted = &graph;
  greedy_count = need_logits && greedy_vocab ? (graph.all_logits ? tokens.size() : 1) : 0;
  next_row = uint32_t(greedy_count);
  if (*route_error.data<uint32_t>()) throw std::runtime_error("GPU produced an invalid MoE route");
  if (!graph.draft) routed += uint64_t(s.count) * graph.top * graph.states.size();
  position += s.count;
  if (graph.draft && position > INKLING_PREFILL_BATCH)
    draft_rewind_floor = std::max(draft_rewind_floor, position - INKLING_PREFILL_BATCH);
  if (!need_logits) return {};
  const size_t count = graph.all_logits ? size_t(s.count) * logit_stride : config.vocab;
  return {graph.logits->data<float>(), count};
}

std::span<const float> ModelRunner::Impl::prefill(std::span<const uint32_t> tokens, bool need_logits) {
  validate(tokens, past);
  target_rewind_floor.reset();
  std::span<const float> logits;
  const size_t chunk = expert_prefill ? INKLING_EXPERT_PREFILL_BATCH : INKLING_PREFILL_BATCH;
  while (!tokens.empty()) {
    const auto n = std::min<size_t>(tokens.size(),chunk);
    auto& graph = n == 1 ? *decode : *prompt;
    logits = advance(graph,tokens.first(n),need_logits && n == tokens.size());
    if (graph.all_logits && !logits.empty())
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
  target_rewind_floor.reset();
}

ModelRunner::ModelRunner(const GgufFile& file, uint32_t max_positions, Speculation speculation,
                         uint32_t verification_width, DraftRouting draft_routing, uint32_t greedy_vocab,
                         bool expert_prefill)
    : impl_(std::make_unique<Impl>(file,max_positions,speculation,verification_width,draft_routing,
                                   greedy_vocab,expert_prefill)) {}
ModelRunner::~ModelRunner() = default;
const DispatchGraph& ModelRunner::recorded_graph() const {
  return impl_->decode->batch.recorded_graph();
}

std::string ModelRunner::mermaid() const {
  const auto& graph = recorded_graph();
  std::vector<uint32_t> details;
  for (uint32_t i = 0; i < graph.scopes.size(); ++i)
    if (graph.scopes[i].block == 0 ||
        (graph.scopes[i].block == int32_t(impl_->config.loop_start) && graph.scopes[i].pass == 1))
      details.push_back(i);
  auto result = graph.mermaid(details);
  result.insert(result.find('\n')+1, "  %% M=1 decode; context_limit=" + std::to_string(impl_->max_positions) +
      "; state_slots=" + std::to_string(impl_->states.size()) + "; export submits no GPU work.\n");
  return result;
}
std::span<const float> ModelRunner::forward(uint32_t token, bool logits) {
  const std::span<const uint32_t> ids(&token,1);
  impl_->validate(ids, impl_->past);
  impl_->target_rewind_floor.reset();
  return impl_->advance(*impl_->decode,ids,logits);
}
std::span<const float> ModelRunner::prefill(std::span<const uint32_t> tokens, bool logits) {
  return impl_->prefill(tokens,logits);
}

void ModelRunner::warmup(uint32_t token) {
  if (impl_->past || impl_->draft_past) throw std::logic_error("Warmup requires an empty sequence");
  const std::span<const uint32_t> ids(&token,1);
  impl_->validate(ids, 0);
  impl_->advance(impl_->prompt ? *impl_->prompt : *impl_->decode, ids, true);
  // At position zero, attention and ShortConv ignore the tentative cache row.
  impl_->rewind_target(0);
}

void ModelRunner::draft_prefill(std::span<const uint32_t> tokens) {
  if (!impl_->draft_prompt) throw std::logic_error("Draft graph was not requested");
  impl_->validate(tokens, impl_->draft_past);
  while (!tokens.empty()) {
    const auto n = std::min<size_t>(tokens.size(), INKLING_PREFILL_BATCH);
    impl_->advance(n == 1 ? *impl_->draft_decode : *impl_->draft_prompt, tokens.first(n), false);
    tokens = tokens.subspan(n);
  }
}

std::span<const float> ModelRunner::draft_forward(uint32_t token, bool logits) {
  if (!impl_->draft_decode) throw std::logic_error("Draft graph was not requested");
  const std::span<const uint32_t> ids(&token,1);
  impl_->validate(ids, impl_->draft_past);
  return impl_->advance(*impl_->draft_decode, ids, logits);
}

std::span<const float> ModelRunner::verify(std::span<const uint32_t> tokens) {
  auto* graph = impl_->verifier();
  if (!graph) throw std::logic_error("Verification graph was not requested");
  if (tokens.size() > graph->width) throw std::invalid_argument("Verification batch exceeds the recorded width");
  impl_->validate(tokens, impl_->past);
  const auto position = impl_->past;
  auto logits = impl_->advance(*graph, tokens, true);
  impl_->target_rewind_floor = position;
  return logits;
}

void ModelRunner::rewind(uint32_t position) {
  if (!impl_->target_rewind_floor || position < *impl_->target_rewind_floor || position > impl_->past)
    throw std::out_of_range("Target rewind is outside the tentative batch");
  impl_->rewind_target(position);
}

void ModelRunner::rewind_draft(uint32_t position) {
  if (!impl_->draft_decode || position < impl_->draft_rewind_floor || position > impl_->draft_past)
    throw std::out_of_range("Draft rewind exceeds retained history");
  impl_->draft_past = position;
  impl_->draft_greedy_row = 0;
}

size_t ModelRunner::logits_stride() const { return impl_->logit_stride; }
uint32_t ModelRunner::verification_width() const {
  const auto* graph = impl_->verifier();
  return graph ? graph->width : 1;
}
uint32_t ModelRunner::draft_top_k() const {
  return impl_->draft_decode ? impl_->draft_decode->top : 0;
}
std::span<const int32_t> ModelRunner::greedy_tokens(size_t vocab) const {
  if (!impl_->greedy_count || vocab != impl_->greedy_vocab) return {};
  const auto& token_bank = impl_->submitted->draft ? impl_->draft_ids : impl_->target_ids;
  return {token_bank.data<int32_t>(), impl_->greedy_count};
}
void ModelRunner::on_submit(std::function<void()> callback) {
  impl_->submit_callback = std::move(callback);
}
double ModelRunner::last_gpu_ms() const {
  if (!impl_->submitted) throw std::logic_error("No Inkling graph has been submitted");
  return impl_->submitted->batch.timings().total_ms;
}
void ModelRunner::enable_profile(bool enabled) { impl_->profile_enabled = enabled; }
ModelProfile ModelRunner::profile() const { return impl_->profile_data; }
void ModelRunner::clear_profile() { impl_->profile_data = {}; }
bool profile_timestamps_sane(const ModelProfile& profile) {
  if (!(profile.total_ms >= 0.0)) return false;
  double sum = 0.0;
  for (const auto& entry : profile.entries) {
    if (!(entry.gpu_ms >= 0.0) || !std::isfinite(entry.gpu_ms)) return false;
    sum += entry.gpu_ms;
  }
  return sum <= profile.total_ms + 1e-3 && std::isfinite(sum);
}
uint32_t ModelRunner::state_slots() const { return impl_->config.state_slots(); }
uint32_t ModelRunner::position() const { return impl_->past; }
double ModelRunner::mean_active_experts() const {
  return position() ? double(impl_->routed)/(uint64_t(position())*state_slots()) : 0.0;
}
}
