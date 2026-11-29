#include "model_gpu.hpp"
#include "specialization_ids.hpp"

#include <cstring>
#include <stdexcept>

namespace zero {
namespace {
uint32_t groups(uint32_t n, uint32_t size) { return (n + size - 1) / size; }

Buffer zeroed(VkDeviceContext& ctx, size_t count) {
  auto b = kernel_buffer(ctx,count * sizeof(float));
  std::memset(b.mapped(),0,b.size());
  return b;
}

auto attention_parameters(const ModelConfig& c, uint32_t physical, uint32_t positions) {
  const bool sliding = c.attention[physical].sliding;
  const uint32_t capacity = sliding ? std::min(positions,c.window) : positions;
  const uint32_t window = sliding ? c.window : 0u;
  const uint32_t extent = sliding ? c.window : c.extent;
  return std::array{0u,capacity,window,c.relative,extent,groups(capacity,INKLING_GQA_CHUNK)};
}
}

ModelState::ModelState(VkDeviceContext& ctx, const ModelConfig& c, uint32_t physical, uint32_t positions)
    : keys(zeroed(ctx,size_t(c.attention[physical].kv_heads) * c.attention[physical].dim *
                       (c.attention[physical].sliding ? std::min(positions,c.window) : positions))),
      values(zeroed(ctx,keys.size() / sizeof(float))),
      position(kernel_upload<uint32_t>(ctx,attention_parameters(c,physical,positions))),
      convolution{zeroed(ctx,size_t(c.taps - 1) * c.attention[physical].kv_heads * c.attention[physical].dim),
                  zeroed(ctx,convolution[0].size() / sizeof(float)),
                  zeroed(ctx,size_t(c.taps - 1) * c.hidden),
                  zeroed(ctx,convolution[2].size() / sizeof(float))} {}

ModelGpu::ModelGpu(VkDeviceContext& ctx, KernelBatch& batch, const ModelConfig& cfg)
    : ctx_(ctx), batch_(batch), c_(cfg), norm_parameters_(parameters(cfg.epsilon)),
      mix_parameters_(parameters(1e-6f)) {}

Buffer& ModelGpu::parameters(float epsilon, float threshold, float cap) {
  storage_.push_back(kernel_upload<float>(ctx_,std::array{epsilon,threshold,1.0f,cap}));
  return storage_.back();
}

const Buffer& ModelGpu::allocate(size_t values) {
  storage_.push_back(kernel_buffer(ctx_,values * sizeof(float)));
  return storage_.back();
}

const Buffer& ModelGpu::dense(std::string name, const Buffer& x, ModelMatrix w, uint32_t m,
                              bool lm_head) {
  if (lm_head && w.type != GgufType::Q8_0) throw std::invalid_argument("expected Q8_0 LM head");
  const auto& y = allocate(size_t(m) * w.n);
  batch_.add(std::move(name),lm_head ? "lm_head_q8" : "dense_proj",
             {m,w.k,w.n,1,lm_head ? 0u : uint32_t(w.type)},{groups(w.n,8),m,1},
             {{0,x},{1,*w.payload},{2,*w.scales},{3,y,true}});
  return y;
}

std::array<const Buffer*, 3> ModelGpu::qkv(std::array<const Buffer*, 3> x, ModelMatrix w,
                                           uint32_t q, uint32_t kv) {
  const std::array y{&allocate(q),&allocate(kv),&allocate(kv)};
  batch_.add("qkv","dense_proj",{1,w.k,q,kv,INKLING_DENSE_Q8_QKV},{groups(q,8)+2*groups(kv,8),1,1},
             {{0,*x[0]},{1,*w.payload},{2,*w.scales},{3,*y[0],true},
              {4,*x[1]},{5,*x[2]},{6,*y[1],true},{7,*y[2],true}});
  return y;
}

const Buffer& ModelGpu::embed(const Buffer& token, ModelMatrix w) {
  if (w.type != GgufType::Q8_0) throw std::invalid_argument("expected Q8_0 token embeddings");
  const auto& y = allocate(w.k);
  batch_.add("embedding","lm_head_q8",{1,w.k,w.n,1,1},{groups(w.k,128),1,1},
             {{0,token},{1,*w.payload},{2,*w.scales},{3,y,true}});
  return y;
}

const Buffer& ModelGpu::norm(const Buffer& x, uint32_t rows, uint32_t width, const ModelMatrix* w) {
  const auto& y = allocate(size_t(rows) * width);
  batch_.add("rms","block_ops",{rows,width,1,w ? 1u : 2u,0},{rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,norm_parameters_},{3,y,true}});
  return y;
}

const Buffer& ModelGpu::clip(const Buffer& x, uint32_t rows, uint32_t width, float threshold,
                             bool scale_position, const ModelMatrix* w) {
  auto& p = parameters(c_.epsilon,threshold);
  if (scale_position) position_scales_.push_back(&p);
  const auto& y = allocate(size_t(rows) * width);
  batch_.add("clip","block_ops",{rows,width,1,w ? 1u : 2u,1},{rows,1,1},
             {{0,x},{1,w ? *w->payload : x},{2,p},{3,y,true}});
  return y;
}

void ModelGpu::set_position_scale(float value) {
  for (auto* p : position_scales_) p->data<float>()[2] = value;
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

const Buffer& ModelGpu::softcap(const Buffer& x, uint32_t width) {
  return c_.softcap > 0 ? op("softcap",3,x,width,nullptr) : x;
}

const Buffer& ModelGpu::select_row(const Buffer& x, uint32_t width, uint32_t row) {
  return op("select_row",7,x,width,nullptr,row + 1);
}

const Buffer& ModelGpu::mix(std::span<const Buffer* const> earlier, const Buffer& current,
                            ModelMatrix queries) {
  const auto rows = uint32_t(earlier.size()) + 1;
  if (rows > 5) throw std::logic_error("Inkling depth bank exceeds five sources");
  std::array<const Buffer*, 5> x;
  x.fill(&current);
  std::ranges::copy(earlier,x.begin());
  const auto& normalized = allocate(size_t(rows) * c_.hidden);
  batch_.add("depth_sources","block_ops",{rows,c_.hidden,1,1,8},{rows,1,1},
             {{0,*x[0]},{1,*x[1]},{2,mix_parameters_},{3,normalized,true},{4,*x[2]},{5,*x[3]},{6,*x[4]}});
  const auto& scores = dense("depth_scores",normalized,queries,rows);
  const auto& y = allocate(size_t(queries.n) * c_.hidden);
  batch_.add("depth_mix","block_ops",{queries.n,c_.hidden,rows,1,4},{groups(c_.hidden,128),queries.n,1},
             {{0,normalized},{1,scores},{3,y,true}});
  return y;
}
}
