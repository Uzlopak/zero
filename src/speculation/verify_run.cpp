// A run of the verify trunk, its picks and its commit (verify.cpp creates it).
#include "speculation/verify.hpp"
#include "speculation/gdn_pending.hpp"
#include "layers/attn.hpp"
#include "runner/model_sampler.hpp"
#include "runner/sampling.hpp"
#include "runner/grammar.hpp"

#include <cstring>

namespace zero {
Result<const ZeBuffer*> Qwen4ZeVerify::scratch(const std::string& name, size_t floats) {
  if(scratch_arena_) {
    ZERO_ASSIGN(buffer,scratch_arena_->take(floats*4));owned_.push_back(std::move(buffer));
    buffers_[name]=&owned_.back();return &owned_.back();
  }
  ZERO_ASSIGN(buffer,w_.zeros(floats*4));
  buffers_[name]=buffer;
  return buffer;
}

std::span<uint8_t> Qwen4ZeVerify::rows(uint32_t t) {
  if (t>=width) return {};
  return {rows_.data<uint8_t>()+t*row_bytes_,row_bytes_};
}

const void* Qwen4ZeVerify::residual(uint32_t t) const {
  if (t>=width) return nullptr;
  return static_cast<const char*>(buffers_.at("residual")->mapped())+size_t(t)*c_.hidden*c_.hc_count*4;
}

int32_t Qwen4ZeVerify::pick(uint32_t t) const {
  if (!sample_gate_ || !ran_ || t>=width) return -1;
  bool sample=sampling_;
  for(const auto& segment:segments_)if(t>=segment.first&&t<segment.first+segment.count)sample=segment.sampled;
  return sample?sampled_.data<int32_t>()[t*4]:picks_.data<int32_t>()[t*16];
}

Status Qwen4ZeVerify::run(std::span<const uint32_t> tokens, uint32_t position, const std::function<Status()>& read_rows,
                          std::span<const SampleParams> draws, ZeProfile* profile, Qwen4ZeGrammar* grammar, Qwen4Penalties* penalties) {
  if (tokens.size()!=width) return failure("Qwen4: a verify run has a fixed width");
  if (!sample_gate_ && (!draws.empty() || grammar || penalties)) return failure("Qwen4: a prompt prefix cannot sample");
  if (!draws.empty() && draws.size()!=width) return failure("Qwen4: a verify run takes one draw per row");
  // A graph that writes the state itself starts from a settled one.
  if (!pending_ && w_.gdn_owed()) ZERO_CHECK(w_.pending_gdn()->settle());
  ran_=false;
  constrained_=grammar && grammar->enabled();
  auto& selection_batch=grammar_batches_[constrained_?grammar->variant():0u];
  if (constrained_ && grammar_owner_ && grammar_owner_!=grammar) return failure("verifier grammar owner changed");
  if (constrained_ && !selection_batch) {
    ZERO_ASSIGN(batch,ZeBatch::create(context_,32));
    ZERO_CHECK(grammar->record(batch,{*buffers_.at("vocab_logits"),*buffers_.at("vocab_partials"),picks_,
        *buffers_.at("sample_partials"),params_,sampled_,ids_},width,*sample_gate_));
    ZERO_CHECK(batch.prepare()); selection_batch.emplace(std::move(batch)); grammar_owner_=grammar;
  }
  sampling_=!draws.empty();
  if (sampling_) {
    for (uint32_t t=0;t<width;++t) std::memcpy(params_.data<uint8_t>()+t*16,&draws[t],sizeof(SampleParams));
    // With penalties the sampler must wait for the adjusted row and its new maximum.
    if (penalties) ZERO_CHECK(sample_gate_->close());
    else ZERO_CHECK(sample_gate_->open());
  } else if (sample_gate_) {
    ZERO_CHECK(sample_gate_->close());
  }
  std::memcpy(ids_.mapped(),tokens.data(),width*4);
  uint32_t* step=step_.data<uint32_t>();
  for (uint32_t t=0;t<=width;++t) step[t*4]=position+(t?t-1:0);
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,position+width-1,c_.indexer_top_k/c_.pool));
  commit_step_.data<uint32_t>()[0]=position;
  // As decode: the GPU is released and waited for even when the read fails.
  ZERO_CHECK(trunk_->start(profile!=nullptr));
  const Status read=read_rows();
  ZERO_CHECK(trunk_->release());
  ZERO_CHECK(trunk_->finish());
  ZERO_CHECK(read);
  if (pending_) pending_->passed();
  if (penalties) {
    const auto& logits=*buffers_.at("vocab_logits");
    ZERO_CHECK(penalties->prepare(penalty_batch_,logits,*buffers_.at("vocab_partials"),picks_,width));
    ZERO_CHECK(penalty_batch_->run(profile!=nullptr));
    ZERO_CHECK(collect_batch(*penalty_batch_,profile));
    if (sampling_ && constrained_) ZERO_CHECK(sample_gate_->open());
    if (sampling_ && !constrained_) {
      if (!penalty_sample_) {
        ZERO_ASSIGN(batch,ZeBatch::create(context_,16));
        ZERO_CHECK(qwen4_record_sample(batch,kernels_.at("sample").kernel,
            {logits,picks_,*buffers_.at("sample_partials"),params_,sampled_},c_.vocab,true,nullptr,nullptr,width));
        ZERO_CHECK(batch.prepare());
        penalty_sample_.emplace(std::move(batch));
      }
      ZERO_CHECK(penalty_sample_->run(profile!=nullptr));
      ZERO_CHECK(collect_batch(*penalty_sample_,profile));
    }
  }
  if (constrained_) ZERO_CHECK(selection_batch->run(profile!=nullptr));
  ran_=true;
  if (!profile) return {};
  ZERO_CHECK(collect_batch(*trunk_,profile));
  if (constrained_) {
    ZERO_ASSIGN(selection,selection_batch->timings());
    double selection_busy=0;
    for(size_t i=0;i<selection.dispatch_ms.size();++i) {
      (*profile)["verify constrained "+selection_batch->name(i)].ms+=selection.dispatch_ms[i];
      selection_busy+=selection.dispatch_ms[i];
    }
    (*profile)["verify constrained (between dispatches)"].ms+=selection.total_ms-selection_busy;
  }
  return {};
}

Status Qwen4ZeVerify::commit(uint32_t accepted, ZeProfile* profile) {
  if (!ran_ || !accepted || accepted>width || (!sample_gate_ && accepted!=width))
    return failure("Qwen4: invalid verify commit");
  commit_step_.data<uint32_t>()[1]=accepted;
  ZERO_CHECK(commit_->run(profile!=nullptr));
  if (pending_) pending_->accept(accepted);
  ran_=false;
  if (!profile) return {};
  ZERO_ASSIGN(times,commit_->timings());
  for (size_t i=0;i<times.dispatch_ms.size();++i) (*profile)["verify "+commit_->name(i)].ms+=times.dispatch_ms[i];
  return {};
}

Result<uint32_t> Qwen4ZeVerify::constrained_acceptance(uint32_t segment) const {
  if(!segments_.empty()) {
    if(!ran_||segment>=segments_.size()||!segments_[segment].constrained)return failure("no constrained segment");
    const auto& s=segments_[segment];const auto accepted=picks_.data<uint32_t>()[s.first*16+9];
    if(accepted>=s.count)return failure("invalid constrained segment acceptance");
    return accepted;
  }
  if (!ran_ || !constrained_) return failure("no constrained verification has completed");
  const uint32_t accepted=picks_.data<uint32_t>()[9];
  if (accepted>=width) return failure("invalid GPU grammar acceptance count",ErrorCode::validation);
  return accepted;
}
}
