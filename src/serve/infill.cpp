#include "serve/infill.hpp"
#include "text/tokenizer.hpp"

namespace zero::serve {
std::optional<std::array<int32_t,3>> find_fim_tokens(const Tokenizer& tokenizer) {
  const auto prefix=tokenizer.special_id("<|fim_prefix|>");
  const auto suffix=tokenizer.special_id("<|fim_suffix|>");
  const auto middle=tokenizer.special_id("<|fim_middle|>");
  if (!prefix || !suffix || !middle) return {};
  return std::array{*prefix,*suffix,*middle};
}

Result<std::vector<int32_t>> encode_infill_prompt(const ServeEngine& engine, const ApiRequest& request) {
  if (!engine.fim_tokens || !engine.tokenize)
    return failure("this model lacks the required FIM prefix, suffix and middle tokens",ErrorCode::unsupported);
  const std::array<std::string_view,3> parts{request.input_prefix,request.input_suffix,request.prompt};
  std::vector<int32_t> tokens;
  for (size_t i=0;i<parts.size();++i) {
    // Only the three explicit IDs are control tokens. Code may contain literal marker spellings.
    tokens.push_back((*engine.fim_tokens)[i]);
    if (parts[i].empty()) continue;
    ZERO_ASSIGN(encoded,engine.tokenize(parts[i]));
    tokens.insert(tokens.end(),encoded.begin(),encoded.end());
  }
  return tokens;
}
}
