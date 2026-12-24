#include "format/qwen4_decode.hpp"
#include "reference/base/ops.hpp"
#include "reference/qwen-image/ops.hpp"
#include "reference/qwen-image/text.hpp"
#include <algorithm>
#include <cmath>

namespace zero::qwen_image {
namespace {
Status block_pass(const TextConfig& c, const TextBlock& block, std::vector<float>& x, float rope_base) {
  const size_t tokens=x.size()/c.hidden;
  std::vector<float> h=x;
  ZERO_ASSIGN(attn_norm,decode_vector(block.attn_norm));
  rms_norm_rows(h,attn_norm,1e-6f);
  ZERO_ASSIGN(q,linear(block.q,h));
  ZERO_ASSIGN(k,linear(block.k,h));
  ZERO_ASSIGN(v,linear(block.v,h));
  ZERO_ASSIGN(q_norm,decode_vector(block.q_norm));
  ZERO_ASSIGN(k_norm,decode_vector(block.k_norm));
  rms_norm_rows(q,q_norm,1e-6f);
  rms_norm_rows(k,k_norm,1e-6f);
  for (size_t at=0;at<q.size();at+=c.head_dim)
    ZERO_CHECK(ref_rope(std::span(q).subspan(at,c.head_dim),
        static_cast<uint32_t>(at/(size_t(c.heads)*c.head_dim)),c.head_dim,rope_base));
  for (size_t at=0;at<k.size();at+=c.head_dim)
    ZERO_CHECK(ref_rope(std::span(k).subspan(at,c.head_dim),
        static_cast<uint32_t>(at/(size_t(c.kv_heads)*c.head_dim)),c.head_dim,rope_base));
  // Grouped-query attention: query head h reads key/value head h / group.
  const size_t width=size_t(c.heads)*c.head_dim, group=c.heads/c.kv_heads;
  std::vector<float> keys(tokens*width), values(tokens*width);
  for (size_t t=0;t<tokens;++t)
    for (size_t head=0;head<c.heads;++head) {
      const size_t from=(t*c.kv_heads+head/group)*c.head_dim, to=t*width+head*c.head_dim;
      std::copy_n(k.begin()+static_cast<std::ptrdiff_t>(from),c.head_dim,keys.begin()+static_cast<std::ptrdiff_t>(to));
      std::copy_n(v.begin()+static_cast<std::ptrdiff_t>(from),c.head_dim,values.begin()+static_cast<std::ptrdiff_t>(to));
    }
  ZERO_ASSIGN(attended,attention(q,keys,values,static_cast<uint32_t>(width),c.head_dim,true));
  ZERO_ASSIGN(projected,linear(block.output,attended));
  for (size_t i=0;i<x.size();++i) x[i]+=projected[i];
  h=x;
  ZERO_ASSIGN(ffn_norm,decode_vector(block.ffn_norm));
  rms_norm_rows(h,ffn_norm,1e-6f);
  ZERO_ASSIGN(gate,linear(block.gate,h));
  ZERO_ASSIGN(up,linear(block.up,h));
  for (size_t i=0;i<gate.size();++i) up[i]*=gate[i]/(1.0f+std::exp(-gate[i]));
  ZERO_ASSIGN(down,linear(block.down,up));
  for (size_t i=0;i<x.size();++i) x[i]+=down[i];
  return {};
}
}

Result<std::vector<float>> encode_text(const TextWeights& w, std::span<const uint32_t> tokens, uint32_t drop,
                                       float rope_base) {
  const TextConfig& c=w.config;
  if (drop>=tokens.size()) return failure("Qwen-Image: no prompt tokens left");
  ZERO_ASSIGN(row_bytes,qwen4_row_bytes(w.embedding.type,c.hidden));
  if (w.embedding.raw.size()!=row_bytes*c.vocabulary)
    return failure("Qwen-Image: embedding size mismatch",ErrorCode::validation);
  std::vector<float> x(tokens.size()*c.hidden);
  for (size_t t=0;t<tokens.size();++t) {
    if (tokens[t]>=c.vocabulary) return failure("Qwen-Image: token outside the vocabulary");
    ZERO_CHECK(qwen4_decode_row(w.embedding.type,w.embedding.raw.subspan(tokens[t]*row_bytes,row_bytes),
                                std::span(x).subspan(t*c.hidden,c.hidden)));
  }
  for (const TextBlock& block:w.blocks) ZERO_CHECK(block_pass(c,block,x,rope_base));
  x.erase(x.begin(),x.begin()+static_cast<std::ptrdiff_t>(size_t(drop)*c.hidden));
  return x;
}
}
