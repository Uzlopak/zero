#include "model_gpu.hpp"
#include "startup_trace.hpp"
#include "specialization_ids.hpp"
#include "gpu_state_lifecycle.hpp"

#include <utility>

namespace zero {
namespace {
uint32_t groups(uint32_t n, uint32_t size) { return (n + size - 1) / size; }

Result<Buffer> state_buffer(VkDeviceContext& ctx, size_t count) {
  if (!count || count > SIZE_MAX/sizeof(float)) return failure("invalid model state allocation size");
  return Buffer::host_uncached(ctx,count * sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
}

auto attention_parameters(const ModelConfig& c, uint32_t physical, uint32_t positions,uint32_t capacity) {
  const bool sliding = c.attention[physical].sliding;
  const uint32_t window = sliding ? c.window : 0u;
  const uint32_t extent = sliding ? c.window : c.extent;
  return std::array{0u,capacity,window,c.relative,extent,groups(sliding ? std::min(positions, window) : capacity,
                                                               INKLING_GQA_CHUNK)};
}
}

Result<ModelState> ModelState::create(VkDeviceContext& ctx, const ModelConfig& c,
                                      uint32_t physical, uint32_t positions,uint32_t maximum_batch,bool defer_initialization) {
  StartupScope startup("Allocate KV and ShortConv state");
  if (physical >= c.attention.size() || !positions || c.taps < 2 || !c.hidden)
    return failure("invalid model state dimensions or physical layer");
  const auto& a = c.attention[physical];
  const uint64_t kv = uint64_t(a.kv_heads)*a.dim;
  if (!maximum_batch || maximum_batch>INKLING_MAX_PREFILL_BATCH) return failure("invalid model state batch capacity");
  const uint64_t frames = uint64_t(c.taps)-1+maximum_batch;
  const auto max_values = std::min<uint64_t>(SIZE_MAX/sizeof(float),
      ctx.properties().limits.maxStorageBufferRange/sizeof(float));
  ZERO_ASSIGN(layout,plan_kv_cache(c,physical,positions,maximum_batch,
      ctx.properties().limits.maxStorageBufferRange));
  if (kv > max_values/frames ||
      c.hidden > max_values/frames)
    return failure("model state exceeds buffer range");
  // The local owner releases every completed allocation if a later one fails.
  ModelState state;
  ZERO_ASSIGN(cache, KvCache::create(ctx,layout,true)); state.cache = std::move(cache);
  ZERO_ASSIGN(position, kernel_upload<uint32_t>(ctx,attention_parameters(c,physical,positions,layout.capacity)));
  state.position = std::move(position);
  ZERO_ASSIGN(key_ring, state_buffer(ctx,size_t(frames)*kv)); state.convolution[0] = std::move(key_ring);
  ZERO_ASSIGN(value_ring, state_buffer(ctx,state.convolution[0].size()/sizeof(float)));
  state.convolution[1] = std::move(value_ring);
  ZERO_ASSIGN(attention_ring, state_buffer(ctx,size_t(frames)*c.hidden));
  state.convolution[2] = std::move(attention_ring);
  ZERO_ASSIGN(moe_ring, state_buffer(ctx,state.convolution[2].size()/sizeof(float)));
  state.convolution[3] = std::move(moe_ring);
  if (!defer_initialization) {
    ZERO_ASSIGN(lifecycle,GpuStateLifecycle::create(ctx,state.clear_ranges()));
    ZERO_CHECK(lifecycle->clear());
  }
  return state;
}

std::array<GpuClearRange,6> ModelState::clear_ranges() const {
  const auto kv=cache.clear_ranges();
  return {{kv[0],kv[1],{&convolution[0],0,convolution[0].size()},
      {&convolution[1],0,convolution[1].size()},{&convolution[2],0,convolution[2].size()},
      {&convolution[3],0,convolution[3].size()}}};
}

ModelGpu::ModelGpu(VkDeviceContext& ctx, KernelBatch& batch, const ModelConfig& cfg,
                   const Buffer& step, uint32_t width, bool staged_projections, bool deferred_activations, bool int8_head_default)
    : ctx_(ctx), batch_(batch), c_(cfg), step_(step), m_(width),
      staged_projections_(staged_projections), deferred_activations_(deferred_activations), int8_head_default_(int8_head_default) {}

Result<ModelGpu> ModelGpu::create(VkDeviceContext& ctx, KernelBatch& batch, const ModelConfig& cfg,
                                  const Buffer& step, uint32_t width, bool staged_projections, bool deferred_activations, bool int8_head_default) {
  ModelGpu gpu(ctx,batch,cfg,step,width,staged_projections,deferred_activations,int8_head_default);
  ZERO_ASSIGN(norm, gpu.parameters(cfg.epsilon)); gpu.norm_parameters_ = norm;
  // Both depth kernels read the source RMS epsilon, and weighted depth reads
  // the model RMS epsilon from the second word.
  ZERO_ASSIGN(mix, kernel_upload<float>(ctx,std::array{1e-6f,cfg.epsilon}));
  gpu.mix_parameters_ = &gpu.storage_.emplace_back(std::move(mix));
  return gpu;
}

Result<Buffer*> ModelGpu::parameters(float epsilon, float threshold, float cap) {
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<float>(ctx_,std::array{epsilon,threshold,1.0f,cap}));
  storage_.push_back(std::move(uploaded_buffer_1));
  return &storage_.back();
}

Result<const Buffer*> ModelGpu::allocate(size_t values, bool host_initialized) {
  if (!values || values > SIZE_MAX/sizeof(float) ||
      values > ctx_.properties().limits.maxStorageBufferRange/sizeof(float))
    return failure("invalid model GPU allocation size");
  ZERO_ASSIGN(uploaded_buffer_2, deferred_activations_ && !host_initialized ?
      Buffer::deferred(ctx_,values*sizeof(float),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT) :
      kernel_buffer(ctx_,values * sizeof(float)));
  storage_.push_back(std::move(uploaded_buffer_2));
  if (!host_initialized) activations_.push_back(&storage_.back());
  return &storage_.back();
}

Status ModelGpu::materialize() {
  for (auto& buffer:storage_) ZERO_CHECK(buffer.materialize());
  return {};
}

std::vector<Buffer*> ModelGpu::transient(std::span<const Buffer* const> keep) const {
  std::vector<Buffer*> out;
  for (auto* buffer : activations_)
    if (std::ranges::find(keep, buffer) == keep.end()) out.push_back(buffer);
  return out;
}

bool ModelGpu::can_stage_q8(uint32_t k, uint32_t n) const {
  const auto& limits = ctx_.properties().limits;
  return (m_ == INKLING_SMALL_VERIFY_BATCH || m_ == INKLING_PREFILL_BATCH) &&
      groups(n, INKLING_Q8_STAGED_ROWS) <= limits.maxComputeWorkGroupCount[0] &&
      uint64_t(k) * INKLING_Q8_STAGED_ROWS * 17 / 16 <= limits.maxComputeSharedMemorySize;
}

Status ModelGpu::staged_q8(std::string name, const Buffer& x, ModelMatrix w, const Buffer& y,
                         uint32_t width, uint32_t weight_offset) {
  ZERO_CHECK(batch_.add(std::move(name), "lm_head_q8_staged", {m_,w.k,width,weight_offset + 1,INKLING_Q8_STAGED_OP},
             {groups(width, INKLING_Q8_STAGED_ROWS),1,1},
             {{0,x},{1,*w.payload},{2,*w.scales},{3,y,true},{10,step_}}));
  return {};
}

Result<const Buffer*> ModelGpu::dense(std::string name, const Buffer& x, ModelMatrix w, uint32_t m,
                              bool lm_head) {
  if (!m) m = m_;
  if (!w.payload || !w.scales || !w.k || !w.n || !m ||
      x.size()/sizeof(float) < uint64_t(m)*w.k)
    return failure("invalid dense projection buffers or dimensions");
  if (lm_head && w.type != GgufType::Q8_0) return failure("expected Q8_0 LM head");
  ZERO_ASSIGN(y_buffer, allocate(size_t(m) * w.n));
  const auto& y = *y_buffer;
  if ((lm_head || staged_projections_) && w.type == GgufType::Q8_0 && m == m_ && can_stage_q8(w.k, w.n)) {
    ZERO_CHECK(staged_q8(std::move(name), x, w, y, w.n));
    return &y;
  }
  const bool reuse = m_ > 1 && m == m_ && w.type == GgufType::Q8_0 && !lm_head;
  if (reuse && m_>=INKLING_EXPERT_PREFILL_BATCH && w.k%32==0 && !staged_projections_ &&
      ctx_.xmx_bfloat16_supported() && ctx_.xmx_anv_accumulator_layout()) {
    ZERO_CHECK(dense_xmx(std::move(name),x,w,y));
    return &y;
  }
  const auto* shader = lm_head ? "lm_head_q8" :
      reuse ? (m_ >= INKLING_EXPERT_PREFILL_BATCH ? "dense_prefill_simd" : "dense_prefill")
            : "dense_proj";
  const bool batched_head = lm_head && m > 1;
  const auto prefill_tile = m_ >= INKLING_EXPERT_PREFILL_BATCH ? 4u : INKLING_DENSE_PREFILL_TILE;
  const auto groups_y = batched_head ? groups(m,2) : reuse ? groups(m,prefill_tile) : m;
  ZERO_CHECK(batch_.add(std::move(name),shader,{m,w.k,w.n,1,lm_head ? (batched_head ? 3u : 0u) : uint32_t(w.type)},
             {groups(w.n,8),groups_y,1},
             {{0,x},{1,*w.payload},{2,*w.scales},{3,y,true},{10,step_}}));
  return &y;
}

Result<std::array<const Buffer*,3>> ModelGpu::qkv(std::array<const Buffer*, 3> x, ModelMatrix w,
                                           uint32_t q, uint32_t kv) {
  if (!q || !kv || w.type != GgufType::Q8_0 || !w.payload || !w.scales ||
      !w.k || !m_ || uint64_t(q)+2ull*kv != w.n)
    return failure("invalid QKV projection matrix or dimensions");
  for (const auto* input : x)
    if (!input || input->size()/sizeof(float) < uint64_t(m_)*w.k)
      return failure("invalid QKV projection input");
  ZERO_ASSIGN(yq, allocate(size_t(m_)*q));
  ZERO_ASSIGN(yk, allocate(size_t(m_)*kv));
  ZERO_ASSIGN(yv, allocate(size_t(m_)*kv));
  const std::array y{yq,yk,yv};
  // Scale words hold two blocks. Even offsets preserve the staged tile's
  // low/high scale ordering for all supported key widths.
  if (staged_projections_ && (q | kv) % 2 == 0 && can_stage_q8(w.k, std::max(q, kv))) {
    ZERO_CHECK(staged_q8("qkv", *x[0], w, *y[0], q));
    ZERO_CHECK(staged_q8("qkv", *x[1], w, *y[1], kv, q));
    ZERO_CHECK(staged_q8("qkv", *x[2], w, *y[2], kv, q + kv));
    return y;
  }
  const auto* shader = m_ > 1 ?
      (m_ >= INKLING_EXPERT_PREFILL_BATCH ? "dense_prefill_simd" : "dense_prefill")
      : "dense_proj";
  const auto prefill_tile = m_ >= INKLING_EXPERT_PREFILL_BATCH ? 4u : INKLING_DENSE_PREFILL_TILE;
  const auto groups_y = m_ > 1 ? groups(m_,prefill_tile) : 1u;
  ZERO_CHECK(batch_.add("qkv",shader,{m_,w.k,q,kv,INKLING_DENSE_Q8_QKV},{groups(q,8)+2*groups(kv,8),groups_y,1},
             {{0,*x[0]},{1,*w.payload},{2,*w.scales},{3,*y[0],true},
              {4,*x[1]},{5,*x[2]},{6,*y[1],true},{7,*y[2],true},{10,step_}}));
  return y;
}

Result<const Buffer*> ModelGpu::embed(const Buffer& step, const Buffer& greedy, ModelMatrix w) {
  if (!m_ || w.type!=GgufType::Q8_0 || !w.k || w.k%32 || w.k!=c_.hidden || !w.n ||
      !w.payload || !w.scales || !w.payload->handle() || !w.scales->handle() ||
      !step.handle() || !greedy.handle())
    return failure("invalid Q8_0 token embedding matrix or input buffers");
  const uint64_t values=uint64_t(w.k)*w.n, output_values=uint64_t(m_)*w.k;
  const uint64_t range=ctx_.properties().limits.maxStorageBufferRange;
  const uint64_t step_bytes=(4u+((uint64_t(m_)+3u)/4u)*4u)*sizeof(uint32_t);
  if (values>UINT32_MAX || output_values>UINT32_MAX || output_values>range/sizeof(float) ||
      w.payload->size()<values || w.scales->size()<((values/32u+1u)/2u)*sizeof(uint32_t) ||
      step.size()<step_bytes || greedy.size()<sizeof(uint32_t) || greedy.size()%sizeof(uint32_t) ||
      w.payload->size()>range || w.scales->size()>range || step.size()>range || greedy.size()>range)
    return failure("token embedding buffer bounds mismatch");
  ZERO_ASSIGN(y_buffer, allocate(size_t(output_values)));
  const auto& y = *y_buffer;
  // The SIMD8 raw mode shares the fused embedding's uniform device-side ID
  // guards, so replayed step/greedy edits are checked without host snapshots.
  ZERO_CHECK(batch_.add("embedding","embedding_norm",{m_,w.k,w.n,1,1},{m_,1,1},
             {{0,step},{1,*w.payload},{2,*w.scales},{3,y,true},{11,greedy}}));
  return &y;
}

Result<const Buffer*> ModelGpu::norm(const Buffer& x, uint32_t rows, uint32_t width, const ModelMatrix* w,
                             std::string name) {
  if (!m_ || !rows || !width || rows > UINT32_MAX/m_ ||
      x.size()/sizeof(float) < uint64_t(m_)*rows*width || (w && !w->payload))
    return failure("invalid RMS input, weight or dimensions");
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_) * rows * width));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add(std::move(name),"block_ops",{m_*rows,width,1,w ? 1u : 2u,0},{m_*rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,*norm_parameters_},{3,y,true}}));
  return &y;
}

Result<const Buffer*> ModelGpu::clip(const Buffer& x, uint32_t rows, uint32_t width, float threshold,
                             bool scale_position, const ModelMatrix* w) {
  if (!m_ || !rows || !width || rows > UINT32_MAX/m_ ||
      x.size()/sizeof(float) < uint64_t(m_)*rows*width || (w && !w->payload))
    return failure("invalid clip input, weight or dimensions");
  ZERO_ASSIGN(p_buffer, parameters(c_.epsilon,threshold));
  auto& p = *p_buffer;
  p.data<float>()[2] = scale_position ? 1.0f : 0.0f;
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_) * rows * width));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add("clip","block_ops",{m_*rows,width,rows,w ? 1u : 2u,9},{m_*rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,p},{3,y,true},{10,step_}}));
  return &y;
}

Result<const Buffer*> ModelGpu::op(std::string name, uint32_t mode, const Buffer& x, uint32_t width,
                           const Buffer* operand, uint32_t aux) {
  ZERO_ASSIGN(y_buffer, allocate(width));
  const auto& y = *y_buffer;
  ZERO_ASSIGN(p, parameters(c_.epsilon,0,c_.softcap));
  ZERO_CHECK(batch_.add(std::move(name),"block_ops",{1,width,aux,1,mode},{groups(width,128),1,1},
             {{0,x},{1,operand ? *operand : x},{2,*p},{3,y,true}}));
  return &y;
}

Result<const Buffer*> ModelGpu::elementwise(const Buffer& x, const Buffer& y, bool gate) {
  return op(gate ? "attention_output_gate" : "residual",gate ? 2u : 6u,x,
            uint32_t(x.size() / sizeof(float)),&y);
}

Result<const Buffer*> ModelGpu::softcap(const Buffer& x, uint32_t width, uint32_t rows) {
  if (c_.softcap > 0) return op("softcap",3,x,width * rows,nullptr);
  return &x;
}

Result<const Buffer*> ModelGpu::select_row(const Buffer& x, uint32_t width, uint32_t row) {
  if (!m_ || !width || x.size()%(uint64_t(m_)*width*sizeof(float)))
    return failure("invalid row selection shape");
  const auto stride = uint32_t(x.size() / (size_t(m_) * width * sizeof(float)));
  if (row >= stride) return failure("selected row is outside input");
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_) * width));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add("select_row","block_ops",{m_,width,row+1,stride,11},{groups(width,128),m_,1},
             {{0,x},{3,y,true}}));
  return &y;
}

Result<const Buffer*> ModelGpu::last_row(const Buffer& x) {
  if (!m_ || !c_.hidden || uint64_t(m_)*c_.hidden > x.size()/sizeof(float) ||
      (m_ > 1 && step_.size() < 4*sizeof(uint32_t)))
    return failure("invalid last-row input or step buffer");
  if (m_ == 1) return &x;
  ZERO_ASSIGN(y_buffer, allocate(c_.hidden));
  const auto& y = *y_buffer;
  ZERO_CHECK(batch_.add("last_prompt_row","block_ops",{m_,c_.hidden,1,1,10},{groups(c_.hidden,128),1,1},
             {{0,x},{3,y,true},{10,step_}}));
  return &y;
}

}
