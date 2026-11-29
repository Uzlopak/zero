#include "model_gpu.hpp"
#include "specialization_ids.hpp"

#include <cstring>
#include <stdexcept>
#include <utility>

namespace zero {
namespace {
uint32_t groups(uint32_t n, uint32_t size) { return (n + size - 1) / size; }

Buffer zeroed(VkDeviceContext& ctx, size_t count) {
  auto b = kernel_buffer(ctx,count * sizeof(float));
  std::memset(b.mapped(),0,b.size());
  return b;
}

uint32_t kv_capacity(const ModelConfig& c, uint32_t physical, uint32_t positions) {
  // Keep the oldest key a rejected eight-row write could still need.
  return c.attention[physical].sliding
      ? uint32_t(std::min<uint64_t>(positions, uint64_t(c.window) + INKLING_EXPERT_PREFILL_BATCH - 1))
      : positions;
}

auto attention_parameters(const ModelConfig& c, uint32_t physical, uint32_t positions) {
  const bool sliding = c.attention[physical].sliding;
  const uint32_t capacity = kv_capacity(c, physical, positions);
  const uint32_t window = sliding ? c.window : 0u;
  const uint32_t extent = sliding ? c.window : c.extent;
  return std::array{0u,capacity,window,c.relative,extent,groups(sliding ? std::min(positions, window) : capacity,
                                                               INKLING_GQA_CHUNK)};
}
}

ModelState::ModelState(VkDeviceContext& ctx, const ModelConfig& c, uint32_t physical, uint32_t positions)
    : keys(zeroed(ctx,size_t(c.attention[physical].kv_heads) * c.attention[physical].dim *
                       kv_capacity(c, physical, positions))),
      values(zeroed(ctx,keys.size() / sizeof(float))),
      position(kernel_upload<uint32_t>(ctx,attention_parameters(c,physical,positions))),
      convolution{zeroed(ctx,size_t(c.taps - 1 + INKLING_EXPERT_PREFILL_BATCH) *
                             c.attention[physical].kv_heads * c.attention[physical].dim),
                  zeroed(ctx,convolution[0].size() / sizeof(float)),
                  zeroed(ctx,size_t(c.taps - 1 + INKLING_EXPERT_PREFILL_BATCH) * c.hidden),
                  zeroed(ctx,convolution[2].size() / sizeof(float))} {}

ModelGpu::ModelGpu(VkDeviceContext& ctx, KernelBatch& batch, const ModelConfig& cfg,
                   const Buffer& step, uint32_t width, bool staged_projections)
    : ctx_(ctx), batch_(batch), c_(cfg), step_(step), m_(width),
      staged_projections_(staged_projections),
      norm_parameters_(parameters(cfg.epsilon)),
      mix_parameters_(parameters(1e-6f)) {}

Buffer& ModelGpu::parameters(float epsilon, float threshold, float cap) {
  storage_.push_back(kernel_upload<float>(ctx_,std::array{epsilon,threshold,1.0f,cap}));
  return storage_.back();
}

const Buffer& ModelGpu::allocate(size_t values) {
  storage_.push_back(kernel_buffer(ctx_,values * sizeof(float)));
  return storage_.back();
}

bool ModelGpu::can_stage_q8(uint32_t k, uint32_t n) const {
  const auto& limits = ctx_.properties().limits;
  return (m_ == INKLING_SMALL_VERIFY_BATCH || m_ == INKLING_PREFILL_BATCH) &&
      groups(n, INKLING_Q8_STAGED_ROWS) <= limits.maxComputeWorkGroupCount[0] &&
      uint64_t(k) * INKLING_Q8_STAGED_ROWS * 17 / 16 <= limits.maxComputeSharedMemorySize;
}

void ModelGpu::staged_q8(std::string name, const Buffer& x, ModelMatrix w, const Buffer& y,
                         uint32_t width, uint32_t weight_offset) {
  batch_.add(std::move(name), "lm_head_q8_staged", {m_,w.k,width,weight_offset + 1,INKLING_Q8_STAGED_OP},
             {groups(width, INKLING_Q8_STAGED_ROWS),1,1},
             {{0,x},{1,*w.payload},{2,*w.scales},{3,y,true},{10,step_}});
}

const Buffer& ModelGpu::dense(std::string name, const Buffer& x, ModelMatrix w, uint32_t m,
                              bool lm_head) {
  if (!m) m = m_;
  if (lm_head && w.type != GgufType::Q8_0) throw std::invalid_argument("expected Q8_0 LM head");
  const auto& y = allocate(size_t(m) * w.n);
  if ((lm_head || staged_projections_) && w.type == GgufType::Q8_0 && m == m_ && can_stage_q8(w.k, w.n)) {
    staged_q8(std::move(name), x, w, y, w.n);
    return y;
  }
  const bool reuse = m_ > 1 && m == m_ && w.type == GgufType::Q8_0 && !lm_head;
  const auto* shader = lm_head ? "lm_head_q8" :
      reuse ? (m_ == INKLING_EXPERT_PREFILL_BATCH ? "dense_prefill_xmx" : "dense_prefill")
            : "dense_proj";
  const bool batched_head = lm_head && m > 1;
  const auto prefill_tile = m_ == INKLING_EXPERT_PREFILL_BATCH ? 4u : INKLING_DENSE_PREFILL_TILE;
  const auto groups_y = batched_head ? groups(m,2) : reuse ? groups(m,prefill_tile) : m;
  batch_.add(std::move(name),shader,{m,w.k,w.n,1,lm_head ? (batched_head ? 3u : 0u) : uint32_t(w.type)},
             {groups(w.n,8),groups_y,1},
             {{0,x},{1,*w.payload},{2,*w.scales},{3,y,true},{10,step_}});
  return y;
}

std::array<const Buffer*, 3> ModelGpu::qkv(std::array<const Buffer*, 3> x, ModelMatrix w,
                                           uint32_t q, uint32_t kv) {
  const std::array y{&allocate(size_t(m_) * q),&allocate(size_t(m_) * kv),&allocate(size_t(m_) * kv)};
  // Scale words hold two blocks. Even offsets preserve the staged tile's
  // low/high scale ordering for all supported key widths.
  if (staged_projections_ && (q | kv) % 2 == 0 && can_stage_q8(w.k, std::max(q, kv))) {
    staged_q8("qkv", *x[0], w, *y[0], q);
    staged_q8("qkv", *x[1], w, *y[1], kv, q);
    staged_q8("qkv", *x[2], w, *y[2], kv, q + kv);
    return y;
  }
  const auto* shader = m_ > 1 ?
      (m_ == INKLING_EXPERT_PREFILL_BATCH ? "dense_prefill_xmx" : "dense_prefill")
      : "dense_proj";
  const auto prefill_tile = m_ == INKLING_EXPERT_PREFILL_BATCH ? 4u : INKLING_DENSE_PREFILL_TILE;
  const auto groups_y = m_ > 1 ? groups(m_,prefill_tile) : 1u;
  batch_.add("qkv",shader,{m_,w.k,q,kv,INKLING_DENSE_Q8_QKV},{groups(q,8)+2*groups(kv,8),groups_y,1},
             {{0,*x[0]},{1,*w.payload},{2,*w.scales},{3,*y[0],true},
              {4,*x[1]},{5,*x[2]},{6,*y[1],true},{7,*y[2],true},{10,step_}});
  return y;
}

const Buffer& ModelGpu::embed(const Buffer& step, const Buffer& greedy, ModelMatrix w) {
  if (w.type != GgufType::Q8_0) throw std::invalid_argument("expected Q8_0 token embeddings");
  const auto& y = allocate(size_t(m_) * w.k);
  batch_.add("embedding","lm_head_q8",{m_,w.k,w.n,1,2},{groups(w.k,128),m_,1},
             {{0,step},{1,*w.payload},{2,*w.scales},{3,y,true},{11,greedy}});
  return y;
}

const Buffer& ModelGpu::norm(const Buffer& x, uint32_t rows, uint32_t width, const ModelMatrix* w,
                             std::string name) {
  const auto& y = allocate(size_t(m_) * rows * width);
  batch_.add(std::move(name),"block_ops",{m_*rows,width,1,w ? 1u : 2u,0},{m_*rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,norm_parameters_},{3,y,true}});
  return y;
}

const Buffer& ModelGpu::clip(const Buffer& x, uint32_t rows, uint32_t width, float threshold,
                             bool scale_position, const ModelMatrix* w) {
  auto& p = parameters(c_.epsilon,threshold);
  p.data<float>()[2] = scale_position ? 1.0f : 0.0f;
  const auto& y = allocate(size_t(m_) * rows * width);
  batch_.add("clip","block_ops",{m_*rows,width,rows,w ? 1u : 2u,9},{m_*rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,p},{3,y,true},{10,step_}});
  return y;
}

const Buffer& ModelGpu::op(std::string name, uint32_t mode, const Buffer& x, uint32_t width,
                           const Buffer* operand, uint32_t aux) {
  const auto& y = allocate(width);
  batch_.add(std::move(name),"block_ops",{1,width,aux,1,mode},{groups(width,128),1,1},
             {{0,x},{1,operand ? *operand : x},{2,parameters(c_.epsilon,0,c_.softcap)},{3,y,true}});
  return y;
}

const Buffer& ModelGpu::elementwise(const Buffer& x, const Buffer& y, bool gate) {
  return op(gate ? "attention_output_gate" : "residual",gate ? 2u : 6u,x,
            uint32_t(x.size() / sizeof(float)),&y);
}

const Buffer& ModelGpu::softcap(const Buffer& x, uint32_t width, uint32_t rows) {
  return c_.softcap > 0 ? op("softcap",3,x,width * rows,nullptr) : x;
}

const Buffer& ModelGpu::select_row(const Buffer& x, uint32_t width, uint32_t row) {
  const auto stride = uint32_t(x.size() / (size_t(m_) * width * sizeof(float)));
  const auto& y = allocate(size_t(m_) * width);
  batch_.add("select_row","block_ops",{m_,width,row+1,stride,11},{groups(width,128),m_,1},
             {{0,x},{3,y,true}});
  return y;
}

const Buffer& ModelGpu::mix(std::span<const Buffer* const> earlier, const Buffer& current,
                            ModelMatrix queries) {
  const auto rows = uint32_t(earlier.size()) + 1;
  if (rows > 5) throw std::logic_error("Inkling depth bank exceeds five sources");
  std::array<const Buffer*, 5> x;
  x.fill(&current);
  std::ranges::copy(earlier,x.begin());
  const auto& normalized = allocate(size_t(m_) * rows * c_.hidden);
  batch_.add("depth_sources","block_ops",{rows,c_.hidden,1,1,8},{rows,m_,1},
             {{0,*x[0]},{1,*x[1]},{2,mix_parameters_},{3,normalized,true},{4,*x[2]},{5,*x[3]},{6,*x[4]}});
  const auto& scores = dense("depth_scores",normalized,queries,m_*rows);
  const auto& y = allocate(size_t(m_) * queries.n * c_.hidden);
  batch_.add("depth_mix","block_ops",{queries.n,c_.hidden,rows,1,4},{groups(c_.hidden,128),queries.n,m_},
             {{0,normalized},{1,scores},{3,y,true}});
  return y;
}
const Buffer& ModelGpu::last_row(const Buffer& x) {
  if (m_ == 1) return x;
  const auto& y = allocate(c_.hidden);
  batch_.add("last_prompt_row","block_ops",{m_,c_.hidden,1,1,10},{groups(c_.hidden,128),1,1},
             {{0,x},{3,y,true},{10,step_}});
  return y;
}

}
