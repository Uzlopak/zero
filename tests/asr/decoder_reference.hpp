#pragma once
#include "reference.hpp"
#include <cstdint>
#include <filesystem>
#include <vector>

namespace asr_ref {
void capture_decoder(const Weights& weights, const std::filesystem::path& directory);
void capture_generation(const Weights& weights, const std::filesystem::path& directory);
// IDs include one placeholder per projected audio row. EOS is included.
std::vector<int32_t> generate(const Weights& weights, const at::Tensor& audio,
                              const std::vector<int32_t>& ids, bool eager);
} // namespace asr_ref
