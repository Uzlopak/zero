#pragma once
#include "non_moe_gpu.hpp"
namespace zero {
// Diagnostic read-only stream. Each logical subgroup16 writes an unsigned
// modulo-2^32 checksum over its portion; no model arithmetic is performed.
[[nodiscard]] Status record_q8_head_stream(KernelBatch&,const Buffer& input,
    uint32_t words,const Buffer& checksums,uint32_t chunks=8);
}
