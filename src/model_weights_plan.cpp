#include "model_weights.hpp"
#include <unordered_map>

namespace zero {
Result<std::vector<VkDeviceSize>> model_weight_buffer_sizes(VkDeviceContext& ctx,
    const GgufFile& file,const ModelConfig& config) {
  std::unordered_map<std::string_view,const GgufTensor*> tensors;
  for (const auto& t:file.tensors()) tensors.emplace(t.name,&t);
  const auto find=[&](const std::string& name)->Result<const GgufTensor*> {
    const auto found=tensors.find(name);
    if (found==tensors.end()) return failure("missing weight in slab plan: "+name);
    return found->second;
  };
  std::vector<VkDeviceSize> sizes;
  const auto range=ctx.properties().limits.maxStorageBufferRange;
  const auto dense=[&](uint64_t k,uint64_t n)->Status {
    if (!k || k%32 || !n || k>UINT32_MAX || n>UINT32_MAX || k>range/n)
      return failure("dense slab-plan shape exceeds storage range");
    const auto values=k*n;
    sizes.push_back(values); sizes.push_back(((values/32+1)/2)*4);
    return {};
  };
  // Match prepare_dense(): combine Q/K/V, then allocate payload and scales;
  // CPU-readable auxiliaries belong to the separate mapped host arena.
  for (const auto& t:file.tensors()) {
    if (t.type!=GgufType::Q8_0 || t.shape.size()!=2 || dense_host_readable(t.name) ||
        t.name.ends_with(".attn_k.weight") || t.name.ends_with(".attn_v.weight")) continue;
    if (t.name.ends_with(".attn_q.weight")) {
      const auto prefix=t.name.substr(0,t.name.size()-std::string_view("attn_q.weight").size());
      ZERO_ASSIGN(k,find(prefix+"attn_k.weight")); ZERO_ASSIGN(v,find(prefix+"attn_v.weight"));
      if (k->type!=GgufType::Q8_0 || v->type!=GgufType::Q8_0 || k->shape.size()!=2 || v->shape.size()!=2 ||
          k->shape[0]!=t.shape[0] || v->shape!=k->shape || t.shape[1]>UINT32_MAX || k->shape[1]>UINT32_MAX)
        return failure("invalid QKV group in slab plan");
      ZERO_CHECK(dense(t.shape[0],t.shape[1]+2*k->shape[1]));
    } else ZERO_CHECK(dense(t.shape[0],t.shape[1]));
  }
  // ModelMoeWeights uploads each physical layer's Gate/Up then Down. XMX
  // layouts use unmapped device buffers; scalar fallbacks use mapped owners.
  if (ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout()) {
    for (uint32_t layer=0;layer<config.blocks;++layer) {
      const auto prefix="blk."+std::to_string(layer)+".";
      ZERO_ASSIGN(gate,find(prefix+"ffn_gate_up_exps.weight"));
      ZERO_ASSIGN(down,find(prefix+"ffn_down_exps.weight"));
      if ((gate->type!=GgufType::NVFP4 && gate->type!=GgufType::Q8_0) || down->type!=gate->type)
        return failure("unsupported expert type in slab plan");
      if (gate->byte_size<=range && down->byte_size<=range) {
        sizes.push_back(gate->byte_size); sizes.push_back(down->byte_size);
      }
    }
  }
  return sizes;
}
}
