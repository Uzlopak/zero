#pragma once
#include "status.hpp"
#include <cstddef>
#include <cstdint>
#include <span>

namespace zero {
// CPU prototype for the expert layouts. The caller owns a writable GGUF-layout
// span; no GPU may access it until this synchronous permutation returns.
// Scratch is reused per expert, rather than allocating another tensor.
[[nodiscard]] Result<size_t> xmx_inplace_scratch_bytes(uint32_t rows,uint32_t blocks,bool gate,bool q8);
[[nodiscard]] Status repack_xmx_in_place(std::span<uint8_t>,uint32_t rows,uint32_t blocks,
    uint32_t experts,bool gate,bool q8);
}
