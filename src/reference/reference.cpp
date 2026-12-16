// Model flow, tensor access and hyper-connections.
#include "reference/reference.hpp"
#include "model/ple_hash.hpp"
#include "model/tensors.hpp"
#include "format/qwen4_decode.hpp"
#include "reference/ops.hpp"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <thread>

namespace zero {
Qwen4Reference::Qwen4Reference(const GgufFile& file, const Qwen4Engram& engram, Qwen4Config config)
    : file_(&file), engram_(&engram), c_(std::move(config)), layers_(c_.layers), residuals_(c_.layers) {
  for (const auto& t:file.tensors()) tensors_.emplace(t.name,&t);
  const size_t channels=size_t(2)*c_.key_heads*c_.state_size+c_.inner;
  for (uint32_t i=0;i<c_.layers;++i) {
    if (!c_.recurrent[i]) continue;
    layers_[i].history.assign(channels*(c_.conv_taps-1),0.f);
    layers_[i].state.assign(size_t(c_.value_heads)*c_.state_size*c_.state_size,0.f);
  }
  ple_history_.assign(size_t(c_.hidden)*c_.hc_count*(c_.ple.conv_taps-1)*c_.ple.ngram,0.f);
}

void Qwen4Reference::reset() {
  for (auto& layer:layers_) {
    std::ranges::fill(layer.history,0.f);
    std::ranges::fill(layer.state,0.f);
    layer.keys.clear();
    layer.values.clear();
    layer.index_keys.clear();
    layer.index_pooled.clear();
  }
  std::ranges::fill(ple_history_,0.f);
  draft_layer_.keys.clear();
  draft_layer_.values.clear();
  draft_layer_.index_keys.clear();
  draft_layer_.index_pooled.clear();
  tokens_.clear();
  logits_.clear();
  draft_logits_.clear();
  position_=draft_position_=0;
  failed_=false;
}

Result<Qwen4Reference> Qwen4Reference::create(const GgufFile& file, const Qwen4Engram& engram) {
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,config));
  return Qwen4Reference(file,engram,std::move(config));
}

Status Qwen4Reference::limit_qsa(uint32_t top_k) {
  if (!top_k || top_k%c_.pool || position_ || draft_position_) return failure("Qwen4: invalid QSA budget");
  c_.indexer_top_k=top_k;
  return {};
}

Status Qwen4Reference::store_nvfp4() {
  if (position_ || draft_position_ || c_.head_dim%16) return failure("Qwen4: NVFP4 cache set too late");
  nvfp4_=true;
  return {};
}

Result<const GgufTensor*> Qwen4Reference::tensor(const std::string& name) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen4: missing tensor "+name);
  return found->second;
}

Result<std::vector<float>> Qwen4Reference::values(const std::string& name, size_t count) const {
  ZERO_ASSIGN(t,tensor(name));
  const size_t width=t->shape.empty()?0:size_t(t->shape[0]);
  if (!width || count%width) return failure("Qwen4: unexpected size of "+name);
  ZERO_ASSIGN(row,qwen4_row_bytes(t->type,width));
  if (count/width*row!=t->byte_size) return failure("Qwen4: unexpected size of "+name);
  Vector out(count);
  for (size_t r=0;r<count/width;++r)
    ZERO_CHECK(qwen4_decode_row(t->type,{file_->data()+t->byte_offset+r*row,row},std::span(out).subspan(r*width,width)));
  return out;
}

Result<std::vector<float>> Qwen4Reference::mul(const std::string& name, std::span<const float> x, size_t n,
    size_t first) const {
  ZERO_ASSIGN(t,tensor(name));
  ZERO_ASSIGN(row,qwen4_row_bytes(t->type,x.size()));
  if (t->shape.empty() || t->shape[0]!=x.size() || !n || first+n>t->byte_size/row)
    return failure("Qwen4: matrix shape mismatch in "+name);
  const uint8_t* data=file_->data()+t->byte_offset+first*row;
  Vector y(n);
  std::atomic<bool> failed=false;
  const auto run=[&](size_t begin, size_t end) {
    Vector weights(x.size());
    for (size_t r=begin;r<end;++r) {
      if (!qwen4_decode_row(t->type,{data+r*row,row},weights)) { failed=true; return; }
      float sum=0;
      for (size_t i=0;i<x.size();++i) sum+=weights[i]*x[i];
      y[r]=sum;
    }
  };
  const size_t workers=n<64?1:std::max(1u,std::thread::hardware_concurrency());
  const size_t chunk=(n+workers-1)/workers;
  {
    std::vector<std::jthread> threads;
    for (size_t begin=chunk;begin<n;begin+=chunk) threads.emplace_back(run,begin,std::min(begin+chunk,n));
    run(0,std::min(chunk,n));
  }
  if (failed) return failure("Qwen4: cannot decode "+name);
  return y;
}

Result<std::vector<float>> Qwen4Reference::embedding(uint32_t token) {
  ZERO_ASSIGN(t,tensor("token_embd.weight"));
  ZERO_ASSIGN(row,qwen4_row_bytes(t->type,c_.hidden));
  Vector h(c_.hidden);
  ZERO_CHECK(qwen4_decode_row(t->type,{file_->data()+t->byte_offset+token*row,row},h));
  return h;
}

Result<std::vector<float>> Qwen4Reference::mix(const std::string& prefix, std::span<const float> residual,
    Vector* inject) const {
  const size_t wide=residual.size();
  ZERO_ASSIGN(weight,values(prefix+"_norm.weight",wide));
  Vector normed(residual.begin(),residual.end());
  ZERO_CHECK(qwen4_stream_norm(normed,weight,c_.hc_count,c_.epsilon));
  // Inside a layer one matrix gives the low-rank rows and then the scatter rows.
  ZERO_ASSIGN(low,mul(prefix+(inject?"_down_inject.weight":"_down.weight"),normed,
      c_.hc_rank+(inject?c_.hc_count:0)));
  for (float& v:low) v/=float(c_.hc_count);
  if (inject) {
    inject->assign(low.begin()+c_.hc_rank,low.end());
    low.resize(c_.hc_rank);
  }
  for (float& v:low) v/=1.f+std::exp(-v);
  ZERO_ASSIGN(gate,mul(prefix+"_up.weight",low,wide));
  Vector mixed(c_.hidden);
  ZERO_CHECK(qwen4_hc_mix(normed,gate,mixed));
  return mixed;
}

Status Qwen4Reference::engram(Vector& residual) {
  const std::string p="blk."+std::to_string(c_.ple.layer)+".ple_";
  const size_t wide=residual.size();
  ZERO_ASSIGN(key,mul(p+"key.weight",ple_embedding_,wide));
  ZERO_ASSIGN(value,mul(p+"value.weight",ple_embedding_,c_.hidden));
  ZERO_ASSIGN(key_weight,values(p+"norm_key.weight",wide));
  ZERO_ASSIGN(query_weight,values(p+"norm_query.weight",wide));
  ZERO_ASSIGN(conv_weight,values(p+"norm_conv.weight",wide));
  ZERO_ASSIGN(kernel,values(p+"conv1d.weight",wide*c_.ple.conv_taps));
  Vector query(residual), gated(wide), normed(wide), convolved(wide);
  ZERO_CHECK(qwen4_stream_norm(key,key_weight,c_.hc_count,c_.epsilon));
  ZERO_CHECK(qwen4_stream_norm(query,query_weight,c_.hc_count,c_.epsilon));
  ZERO_CHECK(qwen4_ple_gate(key,query,value,gated));
  normed=gated;
  ZERO_CHECK(qwen4_stream_norm(normed,conv_weight,c_.hc_count,c_.epsilon));
  ZERO_CHECK(qwen4_dilated_conv(ple_history_,kernel,normed,c_.ple.ngram,convolved));
  for (size_t i=0;i<wide;++i) residual[i]+=gated[i]+convolved[i];
  return {};
}

Result<std::span<const float>> Qwen4Reference::forward(uint32_t token, bool logits) {
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the sequence");
  if (token>=c_.vocab || position_>=c_.context)
    return failure("Qwen4: token or position out of range");
  failed_=true;
  tokens_.push_back(token);
  std::vector<uint32_t> rows;
  ZERO_CHECK(qwen4_ple_rows(c_.ple,tokens_,position_,rows));
  std::vector<uint8_t> raw(rows.size()*engram_->row_bytes());
  ZERO_CHECK(engram_->read(rows,raw));
  ple_embedding_.assign(size_t(c_.ple.width)*rows.size(),0.f);
  for (size_t r=0;r<rows.size();++r)
    ZERO_CHECK(qwen4_decode_row(engram_->type(),std::span(raw).subspan(r*engram_->row_bytes(),engram_->row_bytes()),
        std::span(ple_embedding_).subspan(r*c_.ple.width,c_.ple.width)));
  ZERO_ASSIGN(h,embedding(token));
  Vector residual;
  for (uint32_t s=0;s<c_.hc_count;++s) residual.insert(residual.end(),h.begin(),h.end());
  for (uint32_t i=0;i<c_.layers;++i) {
    const auto p="blk."+std::to_string(i)+".";
    if (i==c_.ple.layer) ZERO_CHECK(engram(residual));
    Vector inject;
    ZERO_ASSIGN(x,mix(p+"hc_attn",residual,&inject));
    if (keep_inputs_) attention_inputs_[i]=x;
    ZERO_ASSIGN(mixed,c_.recurrent[i]?delta_net(p,x,layers_[i]):attention(p,x,layers_[i],position_));
    ZERO_CHECK(qwen4_hc_combine(residual,mixed,inject));
    ZERO_ASSIGN(y,mix(p+"hc_ffn",residual,&inject));
    ZERO_ASSIGN(ffn,experts(p,y));
    ZERO_CHECK(qwen4_hc_combine(residual,ffn,inject));
    residuals_[i]=residual;
  }
  logits_.clear();
  if (logits) {
    ZERO_ASSIGN(last,mix("output_hc",residual,nullptr));
    ZERO_ASSIGN(out,mul("output.weight",last,c_.vocab));
    logits_=std::move(out);
  }
  ++position_;
  failed_=false;
  return std::span<const float>(logits_);
}
}
