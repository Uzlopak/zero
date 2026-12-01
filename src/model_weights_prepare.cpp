#include "model_weights.hpp"
#include "vk_buffer_arena.hpp"
#include "startup_trace.hpp"

namespace zero {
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
