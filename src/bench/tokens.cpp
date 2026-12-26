#include "bench/bench.hpp"
#include "format/gguf.hpp"

namespace zero {
Result<InferenceBenchTokens> inference_bench_tokens(const GgufFile& file,uint32_t vocab) {
  if (!vocab) return failure("benchmark requires a nonempty model vocabulary");
  const auto& meta=file.metadata();
  const auto flag=meta.find("tokenizer.ggml.add_bos_token");
  if (flag!=meta.end() && flag->second.type!=GgufMetadata::Bool) return failure("add_bos_token must be a GGUF boolean");
  // The raw prompt path has no implicit BOS. Honor an explicit GGUF
  // add_bos_token policy without constructing a tokenizer or a chat template.
  InferenceBenchTokens policy{vocab,{}};
  if (flag==meta.end() || !flag->second.boolean) return policy;
  const auto bos=meta.find("tokenizer.ggml.bos_token_id");
  if (bos==meta.end()) return failure("GGUF requires BOS but has no bos_token_id");
  const auto& id=bos->second;
  const bool unsigned_id=id.type==GgufMetadata::U32 || id.type==GgufMetadata::U64;
  const bool signed_id=id.type==GgufMetadata::I32 || id.type==GgufMetadata::I64;
  if ((!unsigned_id && !signed_id) || (signed_id && id.signed_integer<0)) return failure("invalid GGUF BOS ID");
  const uint64_t value=unsigned_id ? id.integer : uint64_t(id.signed_integer);
  if (value>=vocab) return failure("GGUF BOS ID is outside model vocabulary");
  policy.bos=uint32_t(value);
  return policy;
}
}
