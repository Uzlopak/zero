#pragma once
#include "serve/serve_backend.hpp"
#include "serve/serve_backend_files.hpp"

namespace zero::serve {
// Qwen4 on Level Zero: the engram table and the speculation settings come from BackendOptions::qwen4.
[[nodiscard]] Result<ServeEngine> load_qwen4(const BackendOptions&, std::shared_ptr<Files>);
}
