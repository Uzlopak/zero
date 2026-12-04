#pragma once
#include "non_moe_gpu.hpp"

namespace zero {
constexpr bool xmx_decode_workgroup_supported(uint32_t n) {
  return n==32 || n==48 || n==64 || n==96 || n==128 || n==192 || n==256 || n==512;
}
struct XmxDecodeBuffers {
  const Buffer &input, &weights, &parameters, &routes, &gate_scale, &step;
  Buffer &planes, &invalid, &handoff;
};
// Device-produced routes are validated by the shaders after their producer barrier.
// activation_ready requires an earlier batch producer of the interleaved planes,
// validity word and three indirect fallback arguments; KernelBatch orders reads.
[[nodiscard]] Status record_xmx_decode_candidate(KernelBatch&, uint32_t experts,
    const XmxDecodeBuffers&, uint32_t k_splits=1, bool device_routes=false,
    uint32_t workgroup=32, uint32_t output_tiles=1, bool activation_ready=false);
[[nodiscard]] Status record_xmx_decode_global(KernelBatch&,uint32_t experts,
    const XmxDecodeBuffers&,Buffer& partials,uint32_t k_splits,uint32_t workgroup,
    bool device_routes=false);
}
