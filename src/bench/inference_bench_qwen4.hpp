#pragma once
#include "format/gguf.hpp"
#include "bench/inference_bench.hpp"

namespace zero {
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_qwen4_inference_bench(
    const GgufFile&,InferenceBenchOptions&,InferenceBenchMetadata&);
}
