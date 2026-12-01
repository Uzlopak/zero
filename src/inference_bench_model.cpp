#include "inference_bench_model.hpp"
#include "gguf.hpp"

namespace zero {
Status InferenceBenchModel::reset() { return runner_.reset(); }
Status InferenceBenchModel::prefill(std::span<const uint32_t> ids,bool logits) {
  ZERO_CHECK(runner_.prefill(ids,logits));
  return {};
}
Status InferenceBenchModel::forward(uint32_t id) {
  ZERO_CHECK(runner_.forward(id,true));
  return {};
}
Status InferenceBenchModel::synchronize() { return runner_.synchronize(); }
uint32_t InferenceBenchModel::position() const { return runner_.position(); }

Result<InferenceBenchTokens> inference_bench_tokens(const GgufFile& file,uint32_t vocab) {
  if (!vocab) return failure("benchmark requires a nonempty model vocabulary");
  const auto& meta=file.metadata();
  const auto flag=meta.find("tokenizer.ggml.add_bos_token");
  if (flag!=meta.end() && flag->second.type!=7) return failure("add_bos_token must be a GGUF boolean");
  // Inkling's raw prompt path has no implicit BOS. Honor an explicit GGUF
  // add_bos_token policy without constructing a tokenizer or a chat template.
  InferenceBenchTokens policy{vocab,{}};
  if (flag==meta.end() || !flag->second.boolean) return policy;
  const auto bos=meta.find("tokenizer.ggml.bos_token_id");
  if (bos==meta.end()) return failure("GGUF requires BOS but has no bos_token_id");
  const auto& id=bos->second;
  const bool unsigned_id=id.type==4 || id.type==10;
  const bool signed_id=id.type==5 || id.type==11;
  if ((!unsigned_id && !signed_id) || (signed_id && id.signed_integer<0)) return failure("invalid GGUF BOS ID");
  const uint64_t value=unsigned_id ? id.integer : uint64_t(id.signed_integer);
  if (value>=vocab) return failure("GGUF BOS ID is outside model vocabulary");
  policy.bos=uint32_t(value);
  return policy;
}
}
