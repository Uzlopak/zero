#pragma once
#include <cstdint>

namespace zero {
inline constexpr double metric_gti_scale(uint32_t vendor, uint32_t device) {
  // Only Arc 140T (0x7d51) was calibrated: GTI reports one quarter of known-size traffic.
  // Neither the correction nor its cause is inferred from another GPU's slice topology.
  return vendor==0x8086 && device==0x7d51 ? 4.0 : 1.0;
}
}
