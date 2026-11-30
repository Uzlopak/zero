#pragma once
#include "dispatch_analytics.hpp"

namespace zero {
// Only modeled shader paths return traffic. Descriptor capacities are used to
// validate tensor shapes, never as an estimate of bytes transferred.
[[nodiscard]] Result<std::optional<ModeledTraffic>> modeled_tensor_traffic(const RecordedDispatch&);
}
