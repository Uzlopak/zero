#pragma once
#include "serve/api.hpp"

namespace zero::serve {
[[nodiscard]] Result<ChatRequest> encode_chat_prompt(const ServeEngine&, const ApiRequest&);
}
