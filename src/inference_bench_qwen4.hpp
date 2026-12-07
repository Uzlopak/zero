#pragma once
#include "gguf.hpp"
#include "inference_bench.hpp"

namespace zero {
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_qwen4_inference_bench(
    const GgufFile&,InferenceBenchOptions&,InferenceBenchMetadata&);
}
