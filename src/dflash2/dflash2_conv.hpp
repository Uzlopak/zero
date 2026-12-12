#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <span>
#include <vector>

namespace zero {
// DFlash 2's grouped dynamic convolution along a block's rows, one side of the pair:
//   out[t][c] = sum over k < kernel, t - k >= 0, of
//               (base[side][k][c] + dynamic[t][side*kernel*groups + k*groups + c/group]) * x[t-k][c]
// Rows before the block's first are zero. x and out are rows x hidden, dynamic rows x (2*kernel*groups) with
// groups = hidden / group, and base 2 x kernel x hidden, all row-major. Side 0 prepares a sublayer's input,
// side 1 finishes its output; both sides read one dynamic row set projected from the prepared side's input.
[[nodiscard]] Result<std::vector<float>> dflash2_conv(std::span<const float> x, std::span<const float> dynamic,
                                                     std::span<const float> base, uint32_t rows, uint32_t hidden,
                                                     uint32_t kernel, uint32_t group, uint32_t side);
}
