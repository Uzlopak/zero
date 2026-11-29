#include "model_runner.hpp"
#include "model_gpu.hpp"
#include "model_moe.hpp"

#include <cmath>
#include <stdexcept>

namespace zero {
struct ModelRunner::Impl {
  using Bank = std::vector<const Buffer*>;

  VkDeviceContext context{false};
  ModelConfig config;
  ModelWeights weights;
  ModelMoeSpec moe_spec;
  std::vector<std::unique_ptr<ModelMoeWeights>> experts;
  std::vector<ModelState> states;
  std::vector<ModelMoeScratch> scratch;
  Buffer token;
  KernelBatch batch;
  ModelGpu gpu;
  const Buffer* logits = nullptr;
  uint32_t past = 0, max_positions;
  uint64_t routed = 0;

  Impl(const GgufFile&, uint32_t);
  const Buffer& record_block(uint32_t physical, uint32_t slot, const Buffer& input,
                             Bank& blocks, const Buffer* message);
  const Buffer& record_control(std::string_view prefix, const Buffer& input, const Buffer& message,
                               uint32_t branch);
  void record();
  std::span<const float> forward(uint32_t id, bool need_logits);
};

ModelRunner::Impl::Impl(const GgufFile& file, uint32_t positions)
    : config(file), weights(context,file),
      moe_spec{config.hidden,config.intermediate,config.experts,config.top,
               config.situ_beta,config.situ_linear_beta,config.route_scale},
      token(kernel_buffer(context,16)), batch(context,64 * config.state_slots() + 16),
      gpu(context,batch,config), max_positions(positions) {
  if (!positions || positions > config.context) throw std::invalid_argument("Invalid model context length");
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
  scratch.reserve(slots);
  for (uint32_t slot = 0; slot < slots; ++slot) {
    const auto physical = slot < config.blocks ? slot :
        config.loop_start + (slot - config.blocks) % (config.loop_end - config.loop_start);
    states.emplace_back(context,config,physical,positions);
    scratch.emplace_back(context,moe_spec);
  }
  record();
}

const Buffer& ModelRunner::Impl::record_control(std::string_view prefix, const Buffer& input,
                                                const Buffer& message, uint32_t branch) {
  constexpr std::array names{"q","k","v","ffn"};
  const auto base = std::string(prefix) + "loop_" + names[branch] + "_ctrl_";
  const auto h = config.hidden, r = config.rank;
  return gpu.control(input,message,branch,weights.matrix(base+"down.weight",2*h,r),
      weights.matrix(base+"gain.weight",r,h),weights.matrix(base+"forget.weight",r,h));
}

const Buffer& ModelRunner::Impl::record_block(uint32_t p, uint32_t slot, const Buffer& input,
                                              Bank& blocks, const Buffer* messages) {
  const auto h = config.hidden;
  const auto prefix = "blk." + std::to_string(p) + ".";
  auto matrix = [&](std::string_view name, uint32_t k, uint32_t n) {
    return weights.matrix(prefix + std::string(name) + ".weight",k,n);
  };
  const auto& a = config.attention[p];
  const auto d = a.dim, q = a.heads * d, kv = a.kv_heads * d;
  auto& state = states[slot];
  std::array<const Buffer*,3> normalized{&input,&input,&input};
  if (weights.has(prefix+"attn_res_query.weight")) {
    const auto& mixed = gpu.mix(blocks,input,matrix("attn_res_query",h,a.sliding ? 1 : 3));
    for (uint32_t j = 0; j < 3; ++j)
      normalized[j] = a.sliding ? &mixed : &gpu.select_row(mixed,h,j);
  }
  constexpr std::array norm_names{"attn_q_inp_norm","attn_k_inp_norm","attn_v_inp_norm"};
  for (uint32_t j = 0; j < 3; ++j) {
    if (a.sliding && !messages && j != 0) {
      normalized[j] = normalized[0];
      continue;
    }
    const auto* src = normalized[j];
    if (messages) src = &record_control(prefix,*src,*messages,j);
    auto w = matrix(a.sliding ? "attn_norm" : norm_names[j],h,1);
    normalized[j] = &gpu.norm(*src,1,h,&w);
  }

  const auto [q0,k0,v0] = gpu.qkv(normalized,weights.qkv(prefix,h,q,kv),q,kv);
  const auto& aq = *normalized[0];
  const auto& gate = gpu.dense("attention_gate",aq,matrix("attn_gate",h,q));
  const auto& sink = gpu.dense("attention_sink",aq,matrix("attn_sink_proj",h,a.heads));
  const auto& r = gpu.dense("attention_relative",aq,matrix("attn_rel",h,config.relative*a.heads));
  const Buffer* k_dynamic = nullptr;
  const Buffer* v_dynamic = nullptr;
  if (!a.sliding) {
    const auto n = config.taps * a.kv_heads;
    k_dynamic = &gpu.dense("key_dynamic_taps",*normalized[1],matrix("attn_k_conv_proj",h,n));
    v_dynamic = &gpu.dense("value_dynamic_taps",*normalized[2],matrix("attn_v_conv_proj",h,n));
  }
  const auto& k = gpu.convolve(*k0,*matrix("attn_k_conv",config.taps,kv).payload,state.convolution[0],
                               kv,k_dynamic ? a.kv_heads : 0,k_dynamic);
  const auto& v = gpu.convolve(*v0,*matrix("attn_v_conv",config.taps,kv).payload,state.convolution[1],
                               kv,v_dynamic ? a.kv_heads : 0,v_dynamic);
  const auto q_clip = matrix("attn_q_clip",d,a.heads);
  const auto r_clip = matrix("attn_rel_clip",config.relative,a.heads);
  const auto& qc = gpu.clip(*q0,a.heads,d,config.qk_clip,!a.sliding,&q_clip);
  const auto& kc = gpu.clip(k,a.kv_heads,d,config.qk_clip,false,nullptr);
  const auto& vn = gpu.norm(v,a.kv_heads,d,nullptr);
  const auto& rc = gpu.clip(r,a.heads,config.relative,config.rel_clip,!a.sliding,&r_clip);
  const auto bias = matrix("attn_rel_bias",config.relative,a.sliding ? config.window : config.extent);
  const auto& attn = gpu.attention(qc,kc,vn,rc,*bias.payload,sink,state,p);
  const auto& gated = gpu.elementwise(attn,gate,true);
  const auto& projected = gpu.dense("attention_project",gated,matrix("attn_output",q,h));
  const auto& attended = gpu.convolve(projected,*matrix("attn_post_conv",config.taps,h).payload,
                                      state.convolution[2],h);

  const bool starts_block = p % config.block_span == 0;
  if (starts_block) blocks.push_back(&input);
  const auto& residual = starts_block ? attended : gpu.elementwise(input,attended,false);
  const auto* ffn = &gpu.mix(blocks,residual,matrix("ffn_res_query",h,1));
  if (messages) ffn = &record_control(prefix,*ffn,*messages,3);
  const auto norm = matrix("ffn_norm",h,1);
  const auto& normalized_ffn = gpu.norm(*ffn,1,h,&norm);
  const auto& expert_out = gpu.allocate(h);
  experts[p]->record(batch,normalized_ffn,expert_out,scratch[slot]);
  const auto& filtered = gpu.convolve(expert_out,*matrix("ffn_post_conv",config.taps,h).payload,
                                      state.convolution[3],h);
  return gpu.elementwise(residual,filtered,false);
}

void ModelRunner::Impl::record() {
  const auto h = config.hidden;
  const auto emb = weights.matrix("token_embd.weight",h,uint32_t(weights.tensor("token_embd.weight").shape.at(1)));
  const auto emb_norm = weights.matrix("token_embd_norm.weight",h,1);
  if (emb.n < config.vocab) throw std::invalid_argument("Vocabulary exceeds embedding tensor");
  const auto* x = &gpu.norm(gpu.embed(token,emb),1,h,&emb_norm);

  Bank blocks;
  for (uint32_t p = 0; p < config.loop_start; ++p) x = &record_block(p,p,*x,blocks,nullptr);
  const auto* prelude = x;
  const auto prelude_blocks = blocks;
  for (uint32_t pass = 0; pass < config.passes; ++pass) {
    auto* previous_out = x;
    Bank previous_blocks;
    if (pass) {
      // The previous pass exposes its completed blocks after the first core block.
      previous_blocks.assign(blocks.begin()+prelude_blocks.size()+1,blocks.end());
      x = prelude;
      blocks = prelude_blocks;
    }
    for (uint32_t p = config.loop_start; p < config.loop_end; ++p) {
      const Buffer* messages = nullptr;
      if (pass) {
        const auto name = "blk."+std::to_string(p)+".loop_msg_query.weight";
        messages = &gpu.mix(previous_blocks,*previous_out,weights.matrix(name,h,4));
      }
      const auto slot = pass ? config.blocks+(pass-1)*(config.loop_end-config.loop_start)+p-config.loop_start : p;
      x = &record_block(p,slot,*x,blocks,messages);
    }
  }
  for (uint32_t p = config.loop_end; p < config.blocks; ++p) x = &record_block(p,p,*x,blocks,nullptr);

  const auto prefill_count = batch.measurements().size();
  const auto& mixed = gpu.mix(blocks,*x,weights.matrix("output_res_query.weight",h,1));
  const auto output_norm = weights.matrix("output_norm.weight",h,1);
  const auto& normalized = gpu.norm(mixed,1,h,&output_norm);
  const auto w = weights.matrix("output.weight",h,emb.n);
  logits = &gpu.softcap(gpu.dense("lm_head",normalized,w,1,true),w.n);
  batch.prepare(batch.measurements().size()-prefill_count,true);
}

std::span<const float> ModelRunner::Impl::forward(uint32_t id, bool need_logits) {
  if (id >= config.vocab) throw std::out_of_range("Token outside Inkling vocabulary");
  if (past >= max_positions) throw std::out_of_range("Inkling context is full");
  token.data<uint32_t>()[0] = id;
  for (auto& s : states) s.position.data<uint32_t>()[0] = past;
  gpu.set_position_scale(1.0f + config.log_alpha *
      std::log(std::max(1.0f,float(past+1)/float(config.log_floor))));
  if (need_logits) batch.run();
  else batch.run_prefix();

  for (auto& s : scratch) {
    const auto selected = s.routes();
    for (size_t i = 0; i < selected.size(); ++i) {
      if (selected[i].expert >= config.experts || !std::isfinite(selected[i].weight) ||
          std::any_of(selected.begin(),selected.begin()+i,[&](auto r) { return r.expert == selected[i].expert; }))
        throw std::runtime_error("GPU produced an invalid MoE route");
    }
    routed += selected.size();
  }
  ++past;
  return need_logits ? std::span<const float>(logits->data<float>(),config.vocab) : std::span<const float>{};
}

ModelRunner::ModelRunner(const GgufFile& file, uint32_t max_positions)
    : impl_(std::make_unique<Impl>(file,max_positions)) {}
ModelRunner::~ModelRunner() = default;
std::span<const float> ModelRunner::forward(uint32_t token, bool logits) {
  return impl_->forward(token,logits);
}
double ModelRunner::last_gpu_ms() const { return impl_->batch.timings().total_ms; }
uint32_t ModelRunner::state_slots() const { return impl_->config.state_slots(); }
uint32_t ModelRunner::position() const { return impl_->past; }
double ModelRunner::mean_active_experts() const {
  return position() ? double(impl_->routed)/(uint64_t(position())*state_slots()) : 0.0;
}
}
