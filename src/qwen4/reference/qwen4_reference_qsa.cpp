// The QSA indexer of the CPU reference's attention layers (qwen4_qsa.hpp), after llama.cpp's build_qsa_sel.
#include "qwen4/reference/qwen4_qsa.hpp"
#include "qwen4/reference/qwen4_kv_nvfp4.hpp"
#include "qwen4/reference/qwen4_reference.hpp"

namespace zero {
Result<std::vector<uint32_t>> Qwen4Reference::select(const std::string& prefix, std::span<const float> x, Layer& layer,
    uint32_t position) const {
  const Qwen4QsaShape s{c_.indexer_heads,c_.indexer_dim,c_.pool,c_.indexer_top_k/c_.pool,c_.rope_dims,c_.rope_base,
                        c_.epsilon};
  const size_t width=s.width;
  if (layer.index_keys.size()!=size_t(position)*width) return failure("Qwen4: indexer keys out of step");
  ZERO_ASSIGN(raw,mul(prefix+"indexer.k_proj.weight",x,width));
  layer.index_keys.insert(layer.index_keys.end(),raw.begin(),raw.end());
  // The block this token completes, pooled before the token selects: it is one of the blocks it sees.
  if ((position+1)%s.pool==0) {
    const uint32_t first=position+1-s.pool;
    ZERO_ASSIGN(norm,values(prefix+"indexer.k_norm.weight",width));
    Vector pooled(width);
    ZERO_CHECK(qwen4_qsa_pool(std::span<const float>(layer.index_keys).subspan(first*width,s.pool*width),norm,first,s,
        pooled));
    // The NVFP4 cache mode keeps the pooled keys as E4M3 bytes, unscaled (vLLM's fp8 indexer cache).
    if (nvfp4_) for (float& value:pooled) value=qwen4_e4m3_round(value);
    layer.index_pooled.insert(layer.index_pooled.end(),pooled.begin(),pooled.end());
  }
  if (!qwen4_qsa_selects(position,s)) return qwen4_qsa_cells({},position,s);
  ZERO_ASSIGN(q,mul(prefix+"indexer.q_proj.weight",x,size_t(s.heads)*width));
  ZERO_ASSIGN(norm,values(prefix+"indexer.q_norm.weight",width));
  ZERO_CHECK(qwen4_qsa_query(q,norm,position,s));
  if (nvfp4_) for (float& value:q) value=qwen4_e4m3_round(value);
  Vector scores(layer.index_pooled.size()/width);
  ZERO_CHECK(qwen4_qsa_scores(q,layer.index_pooled,s,scores));
  return qwen4_qsa_cells(scores,position,s);
}
}
