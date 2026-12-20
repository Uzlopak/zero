#pragma once
#include <ATen/ATen.h>
#include <filesystem>
#include <functional>
#include <string>

namespace asr_ref {
using Weights = std::function<at::Tensor(const std::string&)>;
at::Tensor read_bf16(const std::filesystem::path&, int64_t width);
void save_bf16(const std::filesystem::path&, const at::Tensor&);
} // namespace asr_ref
