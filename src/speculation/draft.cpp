// The MTP block (nextn, blk.<layers>) on Level Zero for one draft token, after Qwen4Reference::draft: the
// normed token embedding joined with each normed residual stream, eh_proj back to the streams, one
// trunk-style block (full attention with its own KV cache, then the experts), the block's head mixer and the
// trunk's output matrix with a greedy choice, then granit's draft-length rule on the choice's probability
// (draft_gate.hpp). Every block matrix is Q5_K (the modules' q5k paths).
#include "runner/group.hpp"
#include "runner/shared.hpp"
#include "layers/dense.hpp"

#include <algorithm>
#include <bit>
#include <cstring>

namespace zero {
Status Qwen4Ze::initialize_draft(const std::string& directory) {
  auto& ze=*context_;
  ZERO_ASSIGN(join,Qwen4ZeKernel::load(ze,directory,"mtp_join_m"));
  mtp_join_.emplace(std::move(join));
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(ze,directory,"dense_q5k_m8"));
  dense_q5k_.emplace(std::move(dense));
  const auto host=[&](ZeBuffer& buffer, size_t bytes)->Status {
    ZERO_ASSIGN(made,ZeBuffer::create(ze,bytes));
    buffer=std::move(made);
    return {};
  };
  ZERO_CHECK(host(draft_ids_,4));
  ZERO_CHECK(host(draft_step_,16));
  ZERO_CHECK(host(draft_state_,64));
  Shared& s=*s_;
  const size_t wide=size_t(c_.hidden)*c_.hc_count;
  const std::pair<const ZeBuffer**,size_t> sizes[]{{&s.draft_residual,wide},{&s.draft_embedding,c_.hidden},
      {&s.joined,2*wide},{&s.draft_logits,c_.vocab},{&s.draft_partials,(c_.vocab+1023)/1024*2}};
  for (const auto& [buffer,count]:sizes) {
    ZERO_ASSIGN(made,weights_->zeros(count*4));
    *buffer=made;
  }
  if (options_.screen) {
    std::span<const uint8_t> raw;
    if (!group_->screen_table) {
      ZERO_ASSIGN(source,weights_->source("output.weight",GgufType::Q6_K,c_.vocab,c_.hidden));
      raw=source;
    }
    ZERO_ASSIGN(screen,Qwen4ZeScreen::create(ze,directory,raw,c_.vocab,c_.hidden,group_->screen_table));
    group_->screen_table=screen.table();
    screen_.emplace(std::move(screen));
  }
  ZERO_ASSIGN(gate,Qwen4ZeDraftGate::create(ze,directory,c_.vocab));
  draft_gate_.emplace(std::move(gate));
  // After each draft with a head: its probability under granit's rule (draft_rule.hpp), from the screen's
  // scores where the head left -inf, and whether the next draft runs.
  const ZeBuffer& screened=screen_?screen_->scores():*s.draft_logits;
  const auto decide=[&](ZeBatch& batch, uint32_t draft, const ZeBuffer& state, const ZeGate* next) {
    return draft_gate_->record(batch,draft,screened,*s.draft_logits,state,next);
  };
  // A block records about 56 dispatches, the rule two more.
  ZERO_ASSIGN(batch,ZeBatch::create(ze,80));
  draft_.emplace(std::move(batch));
  const DraftIo io{&draft_ids_,&draft_step_,&draft_state_};
  ZERO_CHECK(record_draft(*draft_,true,false,io));
  ZERO_CHECK(decide(*draft_,0,draft_state_,nullptr));
  ZERO_CHECK(draft_->prepare());
  if(options_.draft_prefill) {
    ZERO_ASSIGN(cache,Qwen4ZeMtpCache::create(ze,directory,*weights_,c_,*attn_,positions_,mtp_join_->kernel,dense_q5k_->kernel));
    draft_cache_=std::move(cache);
  }
  ZERO_ASSIGN(block,ZeBatch::create(ze,80));
  draft_block_.emplace(std::move(block));
  // Follow and accepted rows always restart from the trunk residual. Only a prediction
  // chain consumes the MTP block's own output. Checkpoints retain the trunk residual.
  if(draft_cache_) {
    draft_block_->set_section("mtp follow cache");
    ZERO_CHECK(draft_cache_->record(*draft_block_,draft_ids_,draft_step_,*s.residual,1));
  } else {
    ZERO_CHECK(record_draft(*draft_block_,false,false,io));
  }
  ZERO_CHECK(draft_block_->prepare());
  if (options_.drafts<1 || options_.drafts>3) return failure("Qwen4: the MTP block chains 1 to 3 drafts per step");
  // Draft i > 0 of a chain: its own step and choice, its id the choice of draft i - 1 (state word 0).
  for (uint32_t i=1;i<options_.drafts;++i) {
    ZERO_CHECK(host(chain_steps_.emplace_back(),16));
    ZERO_CHECK(host(chain_states_.emplace_back(),64));
  }
  for (uint32_t count=2;count<=options_.drafts;++count) {
    ZERO_ASSIGN(chain,ZeBatch::create(ze,80*count));
    // The gates of drafts 1 .. count - 1, each opened or cleared by the decision after the draft before it.
    const size_t first=chain_gates_.size();
    for (uint32_t i=1;i<count;++i) {
      ZERO_ASSIGN(made,ZeGate::create(ze,true));
      chain_gates_.push_back(std::move(made));
    }
    const auto gate_of=[&](uint32_t i) { return i<count?&chain_gates_[first+i-1]:nullptr; };
    ZERO_CHECK(record_draft(chain,true,false,io));
    ZERO_CHECK(decide(chain,0,draft_state_,gate_of(1)));
    for (uint32_t i=1;i<count;++i) {
      chain.set_gate(gate_of(i));
      ZERO_CHECK(record_draft(chain,true,true,{i==1?&draft_state_:&chain_states_[i-2],&chain_steps_[i-1],
          &chain_states_[i-1]}));
      ZERO_CHECK(decide(chain,i,chain_states_[i-1],gate_of(i+1)));
    }
    ZERO_CHECK(chain.prepare());
    draft_chains_.push_back(std::move(chain));
  }
  // A verify trunk per width: the selected token and its drafts, fewer near the end of the context.
  for (uint32_t width=2;width<=options_.drafts+1;++width) {
    ZERO_ASSIGN(verify,Qwen4ZeVerify::create(ze,directory,*weights_,c_,engram_,positions_,width,
        options_.nvfp4_kv,taps_?&*taps_:nullptr,{},Qwen4ZeVerify::Mode::verify,packed_trunk()));
    verify_.push_back(std::move(verify));
  }
  if(draft_cache_) for(const auto& chunk:chunks_) {
    const Qwen4ZeMtpPrefill::Recorder record=[&](ZeBatch& commands,const ZeBuffer& ids,const ZeBuffer& step,
                                                const ZeBuffer& residual,uint32_t tokens) {
      return draft_cache_->record(commands,ids,step,residual,tokens);
    };
    ZERO_ASSIGN(prefill,Qwen4ZeMtpPrefill::create(ze,chunk->residuals(),chunk->width,
        c_.hidden*c_.hc_count,positions_,record,c_.epsilon,c_.rope_base));
    draft_prefill_.push_back(std::move(prefill));
  }
  return {};
}

Status Qwen4Ze::draft(uint32_t token) {
  if (!draft_) return failure("Qwen4: the MTP block is not loaded (options.draft)");
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  if (token>=c_.vocab || tokens_.empty() || draft_position_>=positions_)
    return failure("Qwen4: draft input out of range");
  drafted_=false;
  ZERO_CHECK(run_block(*draft_,token));
  drafted_=true;
  return {};
}

Status Qwen4Ze::run_block(ZeBatch& batch, uint32_t token, uint32_t drafts) {
  if (drafts<1 || drafts-1>chain_steps_.size()) return failure("Qwen4: too many chained drafts");
  ZERO_CHECK(weights_->prepare_write(draft_position_,std::min<size_t>(positions_,size_t(draft_position_)+drafts)));
  prepare_draft(token,drafts);
  ZERO_CHECK(batch.run(profiling_));
  ZERO_CHECK(collect(batch,"draft "));
  draft_position_+=drafts;
  return {};
}

void Qwen4Ze::prepare_draft(uint32_t token,uint32_t drafts) {
  *draft_ids_.data<uint32_t>()=token;
  for (uint32_t i=0;i<drafts;++i) {
    const uint32_t values[4]{draft_position_+i,1,std::bit_cast<uint32_t>(c_.epsilon),std::bit_cast<uint32_t>(c_.rope_base)};
    std::memcpy((i==0?draft_step_:chain_steps_[i-1]).mapped(),values,sizeof values);
  }
}

Status Qwen4Ze::follow(uint32_t token, size_t position) {
  // Block position p takes token p + 1; draft_position_ counts the positions done.
  if (!draft_block_ || position==0 || draft_position_>=position) return {};
  if (draft_position_+1<position) return failure("Qwen4: the MTP block fell behind the sequence");
  if (token>=c_.vocab) return failure("Qwen4: draft input out of range");
  return run_block(*draft_block_,token);
}

Result<int32_t> Qwen4Ze::draft_token() const {
  if (!drafted_) return failure("Qwen4: no draft");
  const int32_t token=*draft_state_.data<int32_t>();
  if (token<0) return failure("Qwen4: invalid or empty draft logits",ErrorCode::validation);
  return token;
}

Result<std::span<const float>> Qwen4Ze::draft_logits() {
  if (!drafted_) return failure("Qwen4: no draft");
  ZERO_CHECK(read(*s_->draft_logits,draft_logits_));
  return std::span<const float>(draft_logits_);
}
}
