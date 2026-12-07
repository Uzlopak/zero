#include "qwen4_cpu_model.hpp"
#include "model_sampling.hpp"

#include <vector>

namespace zero {
void Qwen4CpuModel::reset() {
  model_.reset();
  logits_={};
  position_=0;
}
Status Qwen4CpuModel::step(uint32_t token, bool logits) {
  ZERO_ASSIGN(out,model_.forward(token,logits));
  logits_=out;
  ++position_;
  return {};
}
Status Qwen4CpuModel::prefill(std::span<const uint32_t> tokens) {
  for (size_t i=0;i<tokens.size();++i) ZERO_CHECK(step(tokens[i],i+1==tokens.size()));
  return {};
}
Status Qwen4CpuModel::forward(uint32_t token) { return step(token,true); }
Result<int32_t> Qwen4CpuModel::selected() {
  if (logits_.empty()) return failure("Qwen4: no logits to select from");
  if (temperature_<=0) return model_cli_detail::greedy_token(logits_);
  std::vector<float> scaled(logits_.begin(),logits_.end());
  for (float& v:scaled) v=float(v/temperature_);
  return model_cli_detail::sample(scaled,top_p_,rng_);
}
Status Qwen4CpuModel::set_sampling(double temperature, double top_p, uint64_t seed) {
  if (!(temperature>=0) || !(top_p>0 && top_p<=1)) return failure("invalid --temp or --top-p");
  temperature_=temperature;
  top_p_=top_p;
  rng_.seed(seed);
  return {};
}
}
