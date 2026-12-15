#pragma once
#include "core/status.hpp"
#include <level_zero/zet_api.h>

namespace zero {
// Lowest ComputeBasic domain with the requested sampling bit set; ties keep the first match.
[[nodiscard]] Result<zet_metric_group_handle_t> ze_metric_group(
    ze_device_handle_t, zet_metric_group_sampling_type_flags_t);
}
