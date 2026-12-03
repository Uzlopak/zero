#include "model_weights.hpp"
#include "vk_buffer_arena.hpp"
#include "startup_trace.hpp"
#include <algorithm>
#include <bit>

namespace zero {
Result<std::optional<Buffer>> pack_exact_bf16(VkDeviceContext& ctx, std::span<const float> values) {
  // A nonzero low half anywhere requires preserving the original F32 tensor.
  if (std::ranges::any_of(values,[](float v) { return (std::bit_cast<uint32_t>(v)&0xffffu)!=0; }))
    return std::nullopt;
  StartupScope startup("Pack exact BF16 weights");
  ZERO_ASSIGN(buffer,kernel_buffer(ctx,values.size()*sizeof(uint16_t)));
  std::ranges::transform(values,buffer.data<uint16_t>(),[](float v) { return uint16_t(std::bit_cast<uint32_t>(v)>>16); });
  startup.add({.source_bytes=values.size_bytes(),.prepared_bytes=buffer.size()});
  return std::optional{std::move(buffer)};
}

Result<ModelMatrix> ModelWeights::loop_down(const std::string& name, uint32_t k, uint32_t n) {
  if (k!=4608 || n!=64 || !ctx_.xmx_anv_accumulator_layout()) return matrix(name,k,n);
  if (const auto it=loop_down_.find(name); it!=loop_down_.end()) return it->second;
  ZERO_ASSIGN(t,tensor(name));
  if (t->type!=GgufType::F32) return matrix(name,k,n);
  ZERO_ASSIGN(values,f32(name,{k,n}));
  if (values.size()!=size_t(k)*n) return failure("invalid loop down matrix "+name);
  ZERO_ASSIGN(packed,pack_exact_bf16(ctx_,values));
  if (!packed) {
    ZERO_ASSIGN(full,matrix(name,k,n));
    return loop_down_.emplace(name,full).first->second;
  }
  buffers_.push_back(std::move(*packed));
  const auto* payload=&buffers_.back();
  return loop_down_.emplace(name,ModelMatrix{payload,payload,k,n,GgufType::BF16}).first->second;
}

Status ModelWeights::finish_preparation() {
  if (!repack_) return {};
  StartupScope startup("Release completed weight preparation resources");
  ZERO_CHECK(repack_->flush());
  repack_.reset();
  return {};
}

Status ModelWeights::prepare_dense() {
  StartupScope startup("Prepare dense Q8 weights in batches");
  BufferArena host_auxiliaries(ctx_);
  BufferArena::Scope host_scope(host_auxiliaries);
  batching_dense_=true;
  for (const auto& t:file_.tensors()) {
    if (t.type!=GgufType::Q8_0 || t.shape.size()!=2) continue;
    if (!t.shape[0] || !t.shape[1] || t.shape[0]>UINT32_MAX || t.shape[1]>UINT32_MAX)
      return failure("dense Q8 dimensions exceed 32-bit shape: "+t.name);
    if (t.name.ends_with(".attn_k.weight") || t.name.ends_with(".attn_v.weight")) continue;
    if (t.name.ends_with(".attn_q.weight")) {
      const auto prefix=t.name.substr(0,t.name.size()-std::string_view("attn_q.weight").size());
      ZERO_ASSIGN(k,tensor(prefix+"attn_k.weight"));
      if (k->shape.size()!=2 || k->shape[1]>UINT32_MAX) return failure("invalid QKV dense shape");
      ZERO_CHECK(qkv(prefix,uint32_t(t.shape[0]),uint32_t(t.shape[1]),uint32_t(k->shape[1])));
    } else ZERO_CHECK(matrix(t.name,uint32_t(t.shape[0]),uint32_t(t.shape[1])));
  }
  // Graph builders may read the host-visible auxiliary outputs immediately.
  // Every deferred descriptor and source range must retire before publication.
  ZERO_CHECK(repack_->flush());
  batching_dense_=false;
  return {};
}
}
