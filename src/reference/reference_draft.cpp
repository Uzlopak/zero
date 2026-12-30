// The MTP block (nextn) of the CPU reference, after llama.cpp's qwen4exp graph_mtp.
#include "reference/reference.hpp"
#include "reference/ops.hpp"

#include <algorithm>

namespace zero {
Result<std::span<const float>> Qwen4Reference::draft(uint32_t token, std::span<const float> residual,
                                                     std::vector<float>* carry) {
  const size_t wide=size_t(c_.hidden)*c_.hc_count;
  if (token>=c_.vocab || residual.size()!=wide || draft_position_>=c_.context)
    return failure("Qwen4: draft input out of range");
  const auto p="blk."+std::to_string(c_.layers)+".";
  // Each stream joins the normed token embedding (shared by all streams) with its own stream of the normed
  // residual; eh_proj maps the pair back to one stream. The residual takes one RMS over all streams together.
  ZERO_ASSIGN(enorm,values(p+"nextn.enorm.weight",c_.hidden));
  ZERO_ASSIGN(hnorm,values(p+"nextn.hnorm.weight",wide));
  ZERO_ASSIGN(e,embedding(token));
  ZERO_CHECK(qwen4_stream_norm(e,enorm,1,c_.epsilon));
  Vector h(residual.begin(),residual.end());
  ZERO_CHECK(qwen4_stream_norm(h,hnorm,1,c_.epsilon));
  Vector streams, joined(2*size_t(c_.hidden));
  std::copy(e.begin(),e.end(),joined.begin());
  for (uint32_t s=0;s<c_.hc_count;++s) {
    std::copy_n(h.begin()+ptrdiff_t(s)*c_.hidden,c_.hidden,joined.begin()+c_.hidden);
    ZERO_ASSIGN(stream,mul(p+"nextn.eh_proj.weight",joined,c_.hidden));
    streams.insert(streams.end(),stream.begin(),stream.end());
  }
  // One trunk-style block: full attention with its own cache, then the experts.
  Vector inject;
  ZERO_ASSIGN(x,mix(p+"hc_attn",streams,&inject));
  ZERO_ASSIGN(mixed,attention(p,x,draft_layer_,draft_position_));
  ZERO_CHECK(qwen4_hc_combine(streams,mixed,inject));
  ZERO_ASSIGN(y,mix(p+"hc_ffn",streams,&inject));
  ZERO_ASSIGN(ffn,experts(p,y));
  ZERO_CHECK(qwen4_hc_combine(streams,ffn,inject));
  // The block's own head mixer, then the trunk's output matrix.
  ZERO_ASSIGN(last,mix(p+"nextn.hc_head",streams,nullptr));
  ZERO_ASSIGN(out,mul("output.weight",last,c_.vocab));
  draft_logits_=std::move(out);
  if (carry) *carry=std::move(streams);
  ++draft_position_;
  return std::span<const float>(draft_logits_);
}
}
