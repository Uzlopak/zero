#pragma once
// What VaeGpu's recording functions share.
#include "qwen-image/vae_gpu.hpp"
#include "runner/kernel.hpp"
#include <map>
#include <optional>
#include <vector>

namespace zero::qwen_image {
struct VaeGpu::State {
  enum Kernel { conv, prep, dup, latent, rgba, pack, scores, softmax, values, kernels };
  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::map<std::string,ZeBuffer> buffers;  // ZeArg keeps their addresses, which a map does not move
  std::optional<ZeBatch> recording;
  uint32_t latent_height{}, latent_width{}, latent_channels{};
  Planes output;              // the last convolution's
  std::string output_buffer;  // its key
  ZeBuffer noise, pixels;     // shared: what the host writes and reads

  // The buffer of this name, created zero-filled in device memory on first use. A name holds one shape.
  [[nodiscard]] Result<ZeBuffer*> device(const std::string& name, size_t bytes);
  // An activation tensor: FP32 (4 bytes a value) or the FP16 input of a convolution (2).
  [[nodiscard]] Result<ZeBuffer*> tensor(const char* role, const Planes&, uint32_t bytes_per_value);
  [[nodiscard]] Result<ZeBuffer*> upload(const std::string& name, const void* source, size_t bytes);
  [[nodiscard]] Status convolve(const std::string& name, const Conv&, const ZeBuffer& x, const Planes& in,
                                ZeBuffer& y, bool add);
  enum class Prep : uint32_t { copy, norm, norm_silu, nearest };
  // FP32 `in` to the FP16 buffer of the output's shape.
  [[nodiscard]] Result<ZeBuffer*> prepare(const std::string& name, Prep, const ZeBuffer& x, const Planes& in,
                                          std::span<const float> gamma);
  // Both return the FP32 stream behind the block, which is the input buffer when the width stays.
  [[nodiscard]] Result<ZeBuffer*> residual(const std::string& name, const ResidualBlock&, ZeBuffer& x, Planes&);
  [[nodiscard]] Status attend(const VaeDecoder&, ZeBuffer& x, const Planes&);
  [[nodiscard]] Status record(const VaeDecoder&);
};
}
