#pragma once
#include "format/gguf.hpp"
#include "bench/bench.hpp"

namespace zero {
[[nodiscard]] Result<std::vector<InferenceBenchResult>> run_qwen4_inference_bench(
    const GgufFile&,InferenceBenchOptions&,InferenceBenchMetadata&);
}
