// The two token mixers and the mixture of experts.
#include "qwen4/reference/qwen4_reference.hpp"
#include "reference/qwen35_ops.hpp"
#include "qwen4/reference/qwen4_ops.hpp"
#include "qwen4/reference/qwen4_kv_nvfp4.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
Result<std::vector<float>> Qwen4Reference::delta_net(const std::string& prefix, std::span<const float> x,
    Layer& layer) const {
  const size_t width=c_.state_size, keys=size_t(c_.key_heads)*width, channels=2*keys+c_.inner;
  ZERO_ASSIGN(projected,mul(prefix+"attn_qkv_gate.weight",x,channels+c_.inner));
  const auto qkv=std::span<const float>(projected).first(channels), z=std::span<const float>(projected).subspan(channels);
  ZERO_ASSIGN(beta_alpha,mul(prefix+"ssm_beta_alpha.weight",x,2*size_t(c_.value_heads)));
  ZERO_ASSIGN(kernel,values(prefix+"ssm_conv1d.weight",channels*c_.conv_taps));
  ZERO_ASSIGN(dt,values(prefix+"ssm_dt.bias",c_.value_heads));
  ZERO_ASSIGN(a,values(prefix+"ssm_a",c_.value_heads));
  ZERO_ASSIGN(weight,values(prefix+"ssm_norm.weight",width));
  Vector mixed(channels), out(c_.inner);
  ZERO_CHECK(qwen35_conv_step(layer.history,kernel,qkv,mixed));
  const std::span<float> m(mixed);
  for (size_t at=0;at<2*keys;at+=width) qwen35_l2_norm(m.subspan(at,width),c_.epsilon);
  for (uint32_t h=0;h<c_.value_heads;++h) {
    const size_t key=size_t(h%c_.key_heads)*width;
    const float biased=beta_alpha[c_.value_heads+h]+dt[h];
    const float softplus=biased>20.f?biased:std::log1p(std::exp(biased));
    const auto head=std::span(out).subspan(h*width,width);
    ZERO_CHECK(qwen35_delta_step(std::span(layer.state).subspan(h*width*width,width*width),
        m.subspan(key,width),m.subspan(keys+key,width),m.subspan(2*keys+h*width,width),
        softplus*a[h],1.f/(1.f+std::exp(-beta_alpha[h])),head));
    ZERO_CHECK(qwen35_rms_norm(head,weight,c_.epsilon));
    for (size_t i=0;i<width;++i) head[i]/=1.f+std::exp(-z[h*width+i]);  // sigmoid, not SiLU
  }
  return mul(prefix+"ssm_out.weight",out,c_.hidden);
}

Result<std::vector<float>> Qwen4Reference::attention(const std::string& prefix, std::span<const float> x,
    Layer& layer, uint32_t position) const {
  const size_t d=c_.head_dim;
  ZERO_ASSIGN(qg,mul(prefix+"attn_q.weight",x,2*d*c_.heads));
  ZERO_ASSIGN(k,mul(prefix+"attn_k.weight",x,d*c_.kv_heads));
  ZERO_ASSIGN(v,mul(prefix+"attn_v.weight",x,d*c_.kv_heads));
  ZERO_ASSIGN(q_weight,values(prefix+"attn_q_norm.weight",d));
  ZERO_ASSIGN(k_weight,values(prefix+"attn_k_norm.weight",d));
  Vector q(d*c_.heads);  // the query projection interleaves [query][gate] per head
  for (uint32_t h=0;h<c_.heads;++h) {
    const auto head=std::span(q).subspan(h*d,d);
    std::copy_n(qg.begin()+ptrdiff_t(2*h*d),d,head.begin());
    ZERO_CHECK(qwen35_rms_norm(head,q_weight,c_.epsilon));
    ZERO_CHECK(qwen35_rope(head,position,c_.rope_dims,c_.rope_base));
  }
  for (uint32_t h=0;h<c_.kv_heads;++h) {
    const auto head=std::span(k).subspan(h*d,d);
    ZERO_CHECK(qwen35_rms_norm(head,k_weight,c_.epsilon));
    ZERO_CHECK(qwen35_rope(head,position,c_.rope_dims,c_.rope_base));
  }
  if (nvfp4_)
    for (size_t at=0;at<k.size();at+=d) {
      ZERO_CHECK(qwen4_nvfp4_round(std::span(k).subspan(at,d)));
      ZERO_CHECK(qwen4_nvfp4_round(std::span(v).subspan(at,d)));
    }
  layer.keys.insert(layer.keys.end(),k.begin(),k.end());
  layer.values.insert(layer.values.end(),v.begin(),v.end());
  ZERO_ASSIGN(cells,select(prefix,x,layer,position));
  Vector out(q.size());
  if (cells.size()==size_t(position)+1) {
    ZERO_CHECK(qwen35_attend(q,layer.keys,layer.values,c_.heads,c_.kv_heads,c_.head_dim,out));
  } else {
    // The selected cells' keys and values, in position order.
    const size_t row=size_t(c_.kv_heads)*d;
    Vector keys, values;
    for (const uint32_t cell:cells) {
      keys.insert(keys.end(),layer.keys.begin()+ptrdiff_t(cell*row),layer.keys.begin()+ptrdiff_t((cell+1)*row));
      values.insert(values.end(),layer.values.begin()+ptrdiff_t(cell*row),layer.values.begin()+ptrdiff_t((cell+1)*row));
    }
    ZERO_CHECK(qwen35_attend(q,keys,values,c_.heads,c_.kv_heads,c_.head_dim,out));
  }
  for (size_t i=0;i<out.size();++i) out[i]/=1.f+std::exp(-qg[2*(i/d)*d+d+i%d]);
  return mul(prefix+"attn_output.weight",out,c_.hidden);
}

Result<std::vector<float>> Qwen4Reference::experts(const std::string& prefix, std::span<const float> x) const {
  // SiLU(gate) * up, then down; `first` rows select an expert.
  const auto block=[&](const std::string& suffix, size_t width, size_t expert)->Result<Vector> {
    ZERO_ASSIGN(gate,mul(prefix+"ffn_gate"+suffix,x,width,expert*width));
    ZERO_ASSIGN(up,mul(prefix+"ffn_up"+suffix,x,width,expert*width));
    for (size_t i=0;i<width;++i) up[i]*=gate[i]/(1.f+std::exp(-gate[i]));
    return mul(prefix+"ffn_down"+suffix,up,c_.hidden,expert*c_.hidden);
  };
  ZERO_ASSIGN(logits,mul(prefix+"ffn_gate_inp.weight",x,c_.experts));
  ZERO_ASSIGN(routes,qwen4_route(logits,c_.experts_used));
  ZERO_ASSIGN(shared,block("_shexp.weight",c_.shared_width,0));
  ZERO_ASSIGN(shared_gate,mul(prefix+"ffn_gate_inp_shexp.weight",x,1));
  const float scale=1.f/(1.f+std::exp(-shared_gate[0]));
  for (float& v:shared) v*=scale;
  for (const auto& route:routes) {
    ZERO_ASSIGN(y,block("_exps.weight",c_.expert_width,route.expert));
    for (size_t i=0;i<y.size();++i) shared[i]+=route.weight*y[i];
  }
  return shared;
}
}
