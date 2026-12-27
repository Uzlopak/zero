#include "speculation/gdn_pending.hpp"
#include "runner/weights.hpp"

#include <cstring>

namespace zero {
Result<std::unique_ptr<GdnPending>> GdnPending::create(ZeContext& context,const std::string& directory,
    Qwen4ZeWeights& weights,const Qwen4Config& config) {
  auto out=std::unique_ptr<GdnPending>(new GdnPending(weights,config));
  out->context_=&context;
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,"gdn_replay"));
  out->kernel_.emplace(std::move(kernel));
  ZERO_ASSIGN(word,ZeBuffer::create(context,size_t(config.layers)*16));
  ZERO_ASSIGN(idle,ZeBuffer::create(context,16));
  std::memset(word.mapped(),0,word.size());
  std::memset(idle.mapped(),0,idle.size());
  out->word_=std::move(word);
  out->idle_=std::move(idle);
  return out;
}

Status GdnPending::add(ZeBatch& batch,const Entry& e,const Pass& pass,bool wait) {
  return batch.add("gdn_replay",kernel_->kernel,{c_.state_size/64,c_.value_heads,1},{128,1,1},
      {pass.mixed,*e.layer.dt,*e.layer.a,pass.out,*e.layer.memory,pass.alpha,pass.beta,*e.log,pass.step,word_arg(e.slot),
       ZeArg::u32(c_.value_heads),ZeArg::u32(c_.key_heads)},wait);
}

Result<const GdnPending::Entry*> GdnPending::entry(const std::string& prefix,const Layer& layer) {
  auto found=layers_.find(prefix);
  if (found==layers_.end()) {
    if (layers_.size()>=c_.layers) return failure("more delta nets than layers",ErrorCode::internal);
    // Two halves of max_tokens records a head: 128 floats of the key, 128 deltas, the decay, padding to 272.
    ZERO_ASSIGN(log,weights_.zeros(size_t(2)*max_tokens*c_.value_heads*272*4));
    found=layers_.emplace(prefix,Entry{layer,log,uint32_t(layers_.size())}).first;
  }
  if (found->second.layer.memory!=layer.memory) return failure("a delta net's state moved",ErrorCode::internal);
  return &found->second;
}

Status GdnPending::record(ZeBatch& batch,const std::string& prefix,const Layer& layer,const Pass& pass,bool wait) {
  ZERO_ASSIGN(found,entry(prefix,layer));
  return add(batch,*found,pass,wait);
}

Result<GdnPending::Lazy> GdnPending::lazy(const std::string& prefix,const Layer& layer) {
  ZERO_ASSIGN(found,entry(prefix,layer));
  return Lazy{*found->log,word_arg(found->slot)};
}

void GdnPending::before_decode(uint32_t position) {
  // The layers take turns, so that every token stores the same share of them.
  for (uint32_t i=0;i<layers_.size();++i) word(i)[2]=word(i)[0]+1>=period || (position+i)%period==0;
}

void GdnPending::decoded() {
  for (uint32_t i=0;i<layers_.size();++i) word(i)[0]=word(i)[2]?0:word(i)[0]+1;
}

void GdnPending::passed() {
  for (uint32_t i=0;i<c_.layers;++i) {
    word(i)[0]=0;
    word(i)[1]^=1u;
  }
}

void GdnPending::accept(uint32_t tokens) {
  for (uint32_t i=0;i<c_.layers;++i) word(i)[0]=tokens;
}

bool GdnPending::owed() const {
  for (uint32_t i=0;i<c_.layers;++i)
    if (word(i)[0]) return true;
  return false;
}

void GdnPending::discard() {
  for (uint32_t i=0;i<c_.layers;++i) word(i)[0]=0;
}

Status GdnPending::settle(bool profile) {
  if (!owed()) return {};
  if (!settle_ || settled_layers_!=layers_.size()) {
    ZERO_ASSIGN(batch,ZeBatch::create(*context_,uint32_t(layers_.size())));
    size_t left=layers_.size();
    for (const auto& [prefix,entry]:layers_)  // without tokens the kernel reads none of the pass's buffers
      ZERO_CHECK(add(batch,entry,{*entry.log,*entry.log,*entry.log,*entry.log,idle_},--left==0));
    ZERO_CHECK(batch.prepare());
    settle_.emplace(std::move(batch));
    settled_layers_=layers_.size();
  }
  ZERO_CHECK(settle_->run(profile));
  discard();
  return {};
}
}
