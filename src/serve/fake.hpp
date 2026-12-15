#pragma once
#include "serve/api.hpp"

namespace zero::serve {
// A CPU engine without weights, for developing clients and testing: one token
// per byte, and the reply repeats the last message, so markers such as <think>
// or <tool_call> in a message exercise the reply parser.
ServeEngine fake_engine(uint32_t context = 8192,uint32_t sequences = 1);
}
