#include "serve/prefill.hpp"

namespace zero::serve {
Result<ChatRequest> encode_chat_prompt(const ServeEngine& engine, const ApiRequest& request) {
  ZERO_ASSIGN(prompt,engine.encode_chat(request.template_json));
  if (request.assistant_prefix.empty()) return prompt;
  if (!engine.tokenize) return failure("assistant continuation requires a tokenizer",ErrorCode::unsupported);
  // The template opens the assistant turn. Encode its supplied text separately so a literal
  // ChatML marker cannot become a control token and no end-of-message marker is appended.
  ZERO_ASSIGN(prefix,engine.tokenize(request.assistant_prefix));
  prompt.tokens.insert(prompt.tokens.end(),prefix.begin(),prefix.end());
  if (prompt.assistant_masks) prompt.assistant_masks->insert(prompt.assistant_masks->end(),prefix.size(),1);
  return prompt;
}
}
