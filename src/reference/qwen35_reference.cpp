#include "reference/qwen35_reference.hpp"
#include "format/q8_codec.hpp"
#include "reference/qwen35_ops.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace zero {
Qwen35Reference::Qwen35Reference(const GgufFile& file, Qwen35Config config)
    : file_(&file), c_(std::move(config)), layers_(c_.blocks) {
  for (const auto& tensor:file.tensors()) tensors_.emplace(tensor.name,&tensor);
  for (uint32_t i=0;i<c_.blocks;++i) {
    if (!c_.recurrent[i]) continue;
    const size_t channels=size_t(2)*c_.key_heads*c_.state_size+c_.inner;
    layers_[i].history.assign(channels*(c_.conv_taps-1),0.f);
    layers_[i].state.assign(size_t(c_.value_heads)*c_.state_size*c_.state_size,0.f);
  }
}

Result<Qwen35Reference> Qwen35Reference::create(const GgufFile& file) {
  ZERO_ASSIGN(config,Qwen35Config::create(file));
  return Qwen35Reference(file,std::move(config));
}

Result<std::span<const uint8_t>> Qwen35Reference::q8(const std::string& name, uint64_t k, uint64_t n) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen3.5: missing tensor "+name);
  const auto& t=*found->second;
  if (t.type!=GgufType::Q8_0 || t.shape!=std::vector<uint64_t>{k,n} || t.byte_size!=n*(k/32*34) ||
      t.byte_offset>file_->mapped_size() || t.byte_size>file_->mapped_size()-t.byte_offset)
    return failure("Qwen3.5: invalid Q8_0 tensor "+name);
  return std::span<const uint8_t>{file_->data()+t.byte_offset,size_t(t.byte_size)};
}

Result<std::vector<float>> Qwen35Reference::f32(const std::string& name, size_t count) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen3.5: missing tensor "+name);
  const auto& t=*found->second;
  if (t.type!=GgufType::F32 || t.byte_size!=count*sizeof(float) || t.byte_offset>file_->mapped_size() ||
      t.byte_size>file_->mapped_size()-t.byte_offset)
    return failure("Qwen3.5: invalid F32 tensor "+name);
  std::vector<float> values(count);
  std::memcpy(values.data(),file_->data()+t.byte_offset,t.byte_size);
  return values;
}

Result<std::vector<float>> Qwen35Reference::mul(const std::string& name, std::span<const float> x, size_t n) const {
  ZERO_ASSIGN(raw,q8(name,x.size(),n));
  std::vector<float> y(n);
  ZERO_CHECK(qwen35_q8_matvec(raw,x,y));
  return y;
}

Result<std::vector<float>> Qwen35Reference::norm(std::span<const float> x, const std::string& name) const {
  ZERO_ASSIGN(weight,f32(name,x.size()));
  std::vector<float> y(x.begin(),x.end());
  ZERO_CHECK(qwen35_rms_norm(y,weight,c_.epsilon));
  return y;
}

Result<std::vector<float>> Qwen35Reference::delta_net(const std::string& prefix, std::span<const float> x,
    Layer& layer) const {
  const size_t width=c_.state_size, keys=size_t(c_.key_heads)*width, channels=2*keys+c_.inner;
  ZERO_ASSIGN(qkv,mul(prefix+"attn_qkv.weight",x,channels));
  ZERO_ASSIGN(z,mul(prefix+"attn_gate.weight",x,c_.inner));
  ZERO_ASSIGN(beta,mul(prefix+"ssm_beta.weight",x,c_.value_heads));
  ZERO_ASSIGN(alpha,mul(prefix+"ssm_alpha.weight",x,c_.value_heads));
  ZERO_ASSIGN(kernel,f32(prefix+"ssm_conv1d.weight",channels*c_.conv_taps));
  ZERO_ASSIGN(dt,f32(prefix+"ssm_dt.bias",c_.value_heads));
  ZERO_ASSIGN(a,f32(prefix+"ssm_a",c_.value_heads));
  ZERO_ASSIGN(weight,f32(prefix+"ssm_norm.weight",width));
  std::vector<float> mixed(channels), out(c_.inner);
  ZERO_CHECK(qwen35_conv_step(layer.history,kernel,qkv,mixed));
  const std::span<float> m(mixed);
  for (size_t at=0;at<2*keys;at+=width) qwen35_l2_norm(m.subspan(at,width),c_.epsilon);
  for (uint32_t h=0;h<c_.value_heads;++h) {
    const size_t key=(h%c_.key_heads)*width;
    const float biased=alpha[h]+dt[h];
    const float softplus=biased>20.f?biased:std::log1p(std::exp(biased));
    const auto head=std::span(out).subspan(h*width,width);
    ZERO_CHECK(qwen35_delta_step(std::span(layer.state).subspan(h*width*width,width*width),
        m.subspan(key,width),m.subspan(keys+key,width),m.subspan(2*keys+h*width,width),
        softplus*a[h],1.f/(1.f+std::exp(-beta[h])),head));
    ZERO_CHECK(qwen35_rms_norm(head,weight,c_.epsilon));
    for (size_t i=0;i<width;++i) {
      const float gate=z[h*width+i];
      head[i]*=gate/(1.f+std::exp(-gate));
    }
  }
  return mul(prefix+"ssm_out.weight",out,c_.hidden);
}

Result<std::vector<float>> Qwen35Reference::attention(const std::string& prefix, std::span<const float> x,
    Layer& layer, uint32_t position) const {
  const size_t d=c_.head_dim;
  ZERO_ASSIGN(qg,mul(prefix+"attn_q.weight",x,2*d*c_.heads));
  ZERO_ASSIGN(k,mul(prefix+"attn_k.weight",x,d*c_.kv_heads));
  ZERO_ASSIGN(v,mul(prefix+"attn_v.weight",x,d*c_.kv_heads));
  ZERO_ASSIGN(q_weight,f32(prefix+"attn_q_norm.weight",d));
  ZERO_ASSIGN(k_weight,f32(prefix+"attn_k_norm.weight",d));
  // The query projection interleaves [query][gate] for each head.
  std::vector<float> q(d*c_.heads);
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
  layer.keys.insert(layer.keys.end(),k.begin(),k.end());
  layer.values.insert(layer.values.end(),v.begin(),v.end());
  std::vector<float> out(q.size());
  ZERO_CHECK(qwen35_attend(q,layer.keys,layer.values,c_.heads,c_.kv_heads,c_.head_dim,out));
  for (size_t i=0;i<out.size();++i) {
    const float gate=qg[2*(i/d)*d+d+i%d];
    out[i]/=1.f+std::exp(-gate);
  }
  return mul(prefix+"attn_output.weight",out,c_.hidden);
}

Result<std::vector<float>> Qwen35Reference::feed_forward(const std::string& prefix, std::span<const float> x) const {
  ZERO_ASSIGN(gate,mul(prefix+"ffn_gate.weight",x,c_.intermediate));
  ZERO_ASSIGN(up,mul(prefix+"ffn_up.weight",x,c_.intermediate));
  for (size_t i=0;i<up.size();++i) up[i]*=gate[i]/(1.f+std::exp(-gate[i]));
  return mul(prefix+"ffn_down.weight",up,c_.hidden);
}

Result<std::vector<float>> Qwen35Reference::embed(uint32_t token) const {
  ZERO_ASSIGN(embedding,q8("token_embd.weight",c_.hidden,c_.vocab));
  const size_t row=embedding.size()/c_.vocab;
  std::vector<float> h(c_.hidden);
  ZERO_CHECK(q8_decode_row(embedding.subspan(token*row,row),h));
  return h;
}

Result<std::span<const float>> Qwen35Reference::forward(uint32_t token, bool logits) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the sequence");
  if (token>=c_.vocab || position_>=c_.context) return failure("Qwen3.5: token or position out of range");
  ZERO_ASSIGN(h,embed(token));
  failed_=true;
  const auto add=[&](const std::vector<float>& delta) {
    for (size_t i=0;i<h.size();++i) h[i]+=delta[i];
  };
  for (uint32_t i=0;i<c_.blocks;++i) {
    const auto prefix="blk."+std::to_string(i)+".";
    ZERO_ASSIGN(x,norm(h,prefix+"attn_norm.weight"));
    ZERO_ASSIGN(mixed,c_.recurrent[i]?delta_net(prefix,x,layers_[i]):attention(prefix,x,layers_[i],position_));
    add(mixed);
    ZERO_ASSIGN(y,norm(h,prefix+"post_attention_norm.weight"));
    ZERO_ASSIGN(ffn,feed_forward(prefix,y));
    add(ffn);
  }
  ZERO_ASSIGN(last,norm(h,"output_norm.weight"));
  hidden_=std::move(last);
  logits_.clear();
  if (logits) {
    ZERO_ASSIGN(out,mul(c_.output_weight,hidden_,c_.vocab));
    logits_=std::move(out);
  }
  ++position_;
  failed_=false;
  return std::span<const float>(logits_);
}

Result<std::span<const float>> Qwen35Reference::draft(uint32_t token, std::span<const float> state) {
  if (!c_.draft_block) return failure("Qwen3.5: the model has no draft block",ErrorCode::unsupported);
  if (token>=c_.vocab || state.size()!=c_.hidden || draft_position_>=c_.context)
    return failure("Qwen3.5: draft input out of range");
  const auto p="blk."+std::to_string(c_.blocks)+".";
  ZERO_ASSIGN(embedding,embed(token));
  ZERO_ASSIGN(joined,norm(embedding,p+"nextn.enorm.weight"));
  ZERO_ASSIGN(carried,norm(state,p+"nextn.hnorm.weight"));
  joined.insert(joined.end(),carried.begin(),carried.end());
  ZERO_ASSIGN(h,mul(p+"nextn.eh_proj.weight",joined,c_.hidden));
  const auto add=[&](const std::vector<float>& delta) {
    for (size_t i=0;i<h.size();++i) h[i]+=delta[i];
  };
  ZERO_ASSIGN(x,norm(h,p+"attn_norm.weight"));
  ZERO_ASSIGN(mixed,attention(p,x,draft_layer_,draft_position_));
  add(mixed);
  ZERO_ASSIGN(y,norm(h,p+"post_attention_norm.weight"));
  ZERO_ASSIGN(ffn,feed_forward(p,y));
  add(ffn);
  ZERO_ASSIGN(last,norm(h,p+"nextn.shared_head_norm.weight"));
  draft_hidden_=std::move(last);
  ZERO_ASSIGN(out,mul(c_.output_weight,draft_hidden_,c_.vocab));
  draft_logits_=std::move(out);
  ++draft_position_;
  return std::span<const float>(draft_logits_);
}

Status Qwen35Reference::rewind_draft(uint32_t position) {
  if (position>draft_position_) return failure("Qwen3.5: cannot rewind the draft forwards");
  draft_layer_.keys.resize(size_t(position)*c_.kv_heads*c_.head_dim);
  draft_layer_.values.resize(size_t(position)*c_.kv_heads*c_.head_dim);
  draft_position_=position;
  return {};
}
}
