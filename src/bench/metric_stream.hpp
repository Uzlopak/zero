#pragma once
#include "bench/bench.hpp"
#include <memory>
namespace zero {
// ZERO_ZE_METRIC_STREAM=PREFIX opts into continuous hardware sampling for measured repetitions.
[[nodiscard]] Result<std::unique_ptr<InferenceBenchObserver>> inference_bench_metric_stream(InferenceBenchMetadata&);
}
