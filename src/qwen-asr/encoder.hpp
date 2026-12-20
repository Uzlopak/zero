#pragma once
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <optional>

namespace zero {
class SafeTensorsFile;
namespace asr {
using AttentionTensors = std::array<std::span<const uint8_t>, 10>;
using MlpTensors = std::array<std::span<const uint8_t>, 6>;
enum class EncoderStage { attention, block, tower };

// One workspace per encoder. Batches that use it must execute serially.
class Encoder {
public:
  [[nodiscard]] static Result<Encoder> load(ZeContext& ctx, const std::string& dir, const SafeTensorsFile& file,
                                            EncoderStage stage);
  // One block with caller-supplied weights for isolated tests.
  [[nodiscard]] static Result<Encoder> create(ZeContext& ctx, const std::string& dir,
                                              const AttentionTensors& tensors, const MlpTensors* mlp = nullptr);
  [[nodiscard]] Status record(ZeBatch& batch, const ZeBuffer& input, const ZeBuffer& output, uint32_t rows) const;
  uint32_t dispatches(uint32_t rows) const {
    return (uint32_t(layers_.size()) * (mlp_ ? 7u : 4u) + (project_ ? 3u : 0u)) *
           (rows / window + (rows % window != 0));
  }
  uint32_t output_width() const { return project_ ? 1024 : 896; }
  size_t scratch_bytes() const { return hidden_.size() + workspace_.size(); }

private:
  static constexpr uint32_t window = 104;
  struct Pair {
    ZeBuffer weight, bias;
  };
  struct Layer {
    Pair norm, qkv, out, final_norm, up, down;
  };
  Encoder(Qwen4ZeKernel norm, Qwen4ZeKernel linear, Qwen4ZeKernel attention)
      : norm_(std::move(norm)), linear_(std::move(linear)), attention_(std::move(attention)) {}
  [[nodiscard]] Status append(ZeContext& ctx, const AttentionTensors& tensors, const MlpTensors* mlp);
  std::vector<Layer> layers_;
  Pair post_, proj1_, proj2_;
  Qwen4ZeKernel norm_, linear_, attention_;
  std::optional<Qwen4ZeKernel> mlp_;
  bool project_ = false;
  ZeBuffer gelu_, hidden_, workspace_;
};
} // namespace asr
} // namespace zero
