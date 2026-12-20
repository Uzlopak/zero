#pragma once
#include "reference.hpp"
#include <filesystem>

namespace asr_ref {
// FP32 [128,frames] input; eager uses independent 104-row encoder windows.
at::Tensor encode(const Weights& weights, const at::Tensor& mel, bool eager);
void capture_encoder(const Weights& weights, const at::Tensor& mel, const std::filesystem::path& directory,
                     bool encoder);
} // namespace asr_ref
