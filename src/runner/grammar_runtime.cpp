#include "runner/ze.hpp"
#include "runner/shared.hpp"
#include "runner/model_sampler.hpp"

namespace zero {
Status Qwen4Ze::set_filters(const SamplingFilters& filters,const Tokenizer* tokenizer) {
  if (!grammar_ && filters.enabled()) ZERO_CHECK(prepare_grammar(tokenizer));
  return grammar_?grammar_->set_filters(filters):Status{};
}
Status Qwen4Ze::force_token(std::optional<uint32_t> token,const Tokenizer* tokenizer) {
  if (!grammar_ && token) ZERO_CHECK(prepare_grammar(tokenizer));
  return grammar_?grammar_->force(token):Status{};
}
Status Qwen4Ze::prepare_grammar(const Tokenizer* tokenizer) {
  if (!grammar_) {
    if (!tokenizer || !tokenizer->byte_bpe() || tokenizer->size()!=c_.vocab)
      return failure("GPU constraints require the model's byte-BPE vocabulary",ErrorCode::unsupported);
    const auto end=tokenizer->special_id("<|im_end|>"), eos=tokenizer->eos_id(), think=tokenizer->special_id("</think>");
    std::vector<GrammarToken> vocabulary; vocabulary.reserve(c_.vocab);
    for (uint32_t token=0;token<c_.vocab;++token) {
      const auto id=int32_t(token);
      ZERO_ASSIGN(bytes,tokenizer->decode(std::span(&id,1)));
      const uint32_t kind=(end && id==*end)||(eos && id==*eos)?1u:
          tokenizer->is_special(id) && (!think || id!=*think)?2u:0u;
      vocabulary.push_back({std::move(bytes),kind});
    }
    ZERO_ASSIGN(grammar,Qwen4ZeGrammar::create(*context_,kernel_directory_,vocabulary));
    grammar_=std::move(grammar);
  }
  return {};
}
Status Qwen4Ze::set_grammar(const ByteGrammar* program,const Tokenizer* tokenizer) {
  if (!program) return grammar_?grammar_->configure(nullptr):Status{};
  ZERO_CHECK(prepare_grammar(tokenizer));
  return grammar_->configure(program);
}
Status Qwen4Ze::select_constrained() {
  auto& slot=grammar_batches_[grammar_->variant()];
  if (!grammar_sample_gate_) {
    ZERO_ASSIGN(gate,ZeGate::create(*context_,false,16*(Qwen4ZeGrammar::variants+1))); grammar_sample_gate_.emplace(std::move(gate));
  }
  if (!slot) {
    ZERO_ASSIGN(batch,ZeBatch::create(*context_,32));
    ZERO_CHECK(grammar_->record(batch,{*s_->vocab_logits,*s_->vocab_partials,state_,*s_->sample_partials,params_,token_,ids_},
        1,*grammar_sample_gate_));
    ZERO_CHECK(batch.prepare()); slot.emplace(std::move(batch));
  }
  speculated_=false; sampled_=temperature_>0;
  if (sampled_) {
    ZERO_ASSIGN(params,sample_params(temperature_,top_p_,draw())); *params_.data<SampleParams>()=params;
    ZERO_CHECK(grammar_sample_gate_->open());
  } else ZERO_CHECK(grammar_sample_gate_->close());
  ZERO_CHECK(submit(*slot)); selected_=true;
  return {};
}
}
