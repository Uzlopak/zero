#pragma once
#include "core/status.hpp"

namespace zero::serve {
// `zero serve --diffusion-model FILE --llm FILE --vae FILE [--port N]`: Qwen-Image on 127.0.0.1.
[[nodiscard]] Result<int> run_image_server(int argc, const char* const* argv);
}
