#pragma once
#include "gguf.hpp"
#include "inference_bench.hpp"

namespace zero {
// Loads a Qwen3.5 model on the chosen backend and measures it; `o.ubatch` and
// the runner-specific fields of `metadata` are filled in.
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_qwen35_inference_bench(
    const GgufFile&,InferenceBenchOptions& o,InferenceBenchMetadata& metadata);
}
