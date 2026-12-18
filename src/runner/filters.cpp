#include "runner/grammar.hpp"

#include <array>
#include <bit>
#include <cmath>

namespace zero {
Status Qwen4ZeGrammar::set_filters(const SamplingFilters& options) {
  filters_=false;
  use_advanced_=false;
  ZERO_CHECK(options.advanced.validate());
  probability_count_=0;
  if (options.top_logprobs>20 || (options.top_logprobs && !options.logprobs) ||
      !(options.min_p>=0 && options.min_p<=1)) return failure("invalid sampling filters");
  if (!options.enabled()) return {};
  for (auto [id,bias]:options.bias) {
    if (id>=vocab_ || !(bias>=-100 && bias<=100)) return failure("invalid logit_bias");
  }
  if (!settings_.size()) {
    for (const char* name:{"sampler_chain","sampler_shortlist","sampling_report"}) {
      ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context_,directory_,name));
      const auto& info=kernel.kernel.info();
      if (info.subgroup_size!=8 || info.registers!=128 || info.spill_bytes || info.private_bytes)
        return failure("sampling kernel exceeds SIMD8/128-register/no-spill contract",ErrorCode::validation);
      kernels_.emplace(name,std::move(kernel));
    }
    ZERO_ASSIGN(settings,ZeBuffer::create(context_,20,ZeMemory::device));
    ZERO_ASSIGN(bias,ZeBuffer::create(context_,size_t(vocab_)*4,ZeMemory::device));
    ZERO_ASSIGN(reports,ZeBuffer::create(context_,8*21*sizeof(TokenProbability)));
    settings_=std::move(settings);bias_=std::move(bias);reports_=std::move(reports);
  }
  // Keep the addresses bound to cached command lists stable across requests.
  if (!options.bias.empty()) {
    std::vector<float> dense(vocab_);
    for (auto [id,bias]:options.bias) dense[id]=bias;
    ZERO_CHECK(context_.copy(bias_.mapped(),dense.data(),bias_.size()));
  }
  if (options.advanced.enabled()) {
    if (!advanced_) {
      ZERO_ASSIGN(advanced,Qwen4Advanced::create(context_,directory_,vocab_,metadata_,bytes_));
      advanced_=std::move(advanced);
    }
    ZERO_CHECK(advanced_->configure(options));
    use_advanced_=true;
  }
  const float cutoff=!use_advanced_ && options.min_p>0?float(std::log(options.min_p)):-INFINITY;
  const std::array<uint32_t,5> settings{use_advanced_?0u:options.top_k,std::bit_cast<uint32_t>(cutoff),!options.bias.empty(),
                                       options.logprobs,options.top_logprobs};
  ZERO_CHECK(context_.copy(settings_.mapped(),settings.data(),settings_.size()));
  filters_=true;
  probability_count_=options.logprobs?1+options.top_logprobs:0;
  return {};
}
std::span<const TokenProbability> Qwen4ZeGrammar::probabilities(uint32_t row) const {
  static_assert(sizeof(TokenProbability)==8);
  if (!probability_count_ || row>=8) return {};
  const auto* values=reports_.data<TokenProbability>()+row*21;
  uint32_t count=0;
  while (count<probability_count_ && values[count].id<vocab_) ++count;
  return {values,count};
}
}
