#pragma once

#include "gguf.hpp"
#include "non_moe_gpu.hpp"
#include <deque>

namespace zero {
struct MatrixWeights {
  uint32_t k;
  uint32_t n;
  GgufType type;
  std::span<const uint8_t> raw;
};

struct KernelValue {
  Buffer buffer;
  std::vector<float> reference;
};

struct GqaParams {
  uint32_t m, dim, heads, kv_heads, past, capacity, window, relative_width, relative_extent;
};

class InklingKernels {
 public:
  [[nodiscard]] static Result<InklingKernels> create(VkDeviceContext&, float norm_epsilon = 1e-6f);
  InklingKernels(InklingKernels&&) noexcept = default;
  InklingKernels(const InklingKernels&) = delete;
  InklingKernels& operator=(const InklingKernels&) = delete;
  [[nodiscard]] Result<KernelValue*> input(std::span<const float>);
  [[nodiscard]] Result<KernelValue*> dense(std::string name, uint32_t m, const KernelValue&, MatrixWeights,
                     bool lm_head = false);
  [[nodiscard]] Result<std::array<const KernelValue*, 3>> qkv(uint32_t m, std::array<const KernelValue*, 3>,
                                        std::array<MatrixWeights, 3>);
  [[nodiscard]] Result<KernelValue*> embedding(std::span<const uint32_t> ids, MatrixWeights);
  [[nodiscard]] Result<KernelValue*> norm(std::string name, uint32_t rows, uint32_t width, const KernelValue&,
                    std::span<const float> weight = {});
  [[nodiscard]] Result<KernelValue*> clip(std::string name, uint32_t rows, uint32_t width, const KernelValue&,
                    float threshold, float position_scale, std::span<const float> weight = {});
  [[nodiscard]] Result<KernelValue*> elementwise(std::string name, const KernelValue&, const KernelValue&,
                           bool sigmoid_gate);
  [[nodiscard]] Result<KernelValue*> logit_softcap(const KernelValue&, float cap);
  [[nodiscard]] Result<KernelValue*> depth_mix(std::string name, const KernelValue& current,
                         const KernelValue& history, MatrixWeights queries);
  [[nodiscard]] Result<KernelValue*> select_row(std::string name, const KernelValue&, uint32_t width, uint32_t row);
  [[nodiscard]] Result<KernelValue*> loop_gate(std::string name, const KernelValue&, const KernelValue& message,
                        MatrixWeights down, MatrixWeights gain, MatrixWeights forget,
                        uint32_t message_row = 0);
  struct ConvResult { KernelValue& output; KernelValue& state; };
  [[nodiscard]] Result<ConvResult> convolve(std::string name, uint32_t m, uint32_t channels, uint32_t taps,
                      const KernelValue&, std::span<const float> weights, const KernelValue& state,
                      uint32_t dynamic_heads = 0, const KernelValue* dynamic_taps = nullptr);
  [[nodiscard]] Result<KernelValue*> attention(const GqaParams&, const KernelValue& q, const KernelValue& k,
                        const KernelValue& v, const KernelValue& cache_k, const KernelValue& cache_v,
                        const KernelValue& relative, const KernelValue& relative_bias,
                        const KernelValue& sink, bool append);
  KernelBatch& batch() { return batch_; }
  [[nodiscard]] Result<std::unordered_map<std::string, float>> verify() const;

 private:
  InklingKernels(VkDeviceContext& ctx, float epsilon, KernelBatch batch)
      : ctx_(ctx), epsilon_(epsilon), batch_(std::move(batch)) {}
  struct Check {
    std::string name;
    const KernelValue* actual;
    // KV cache verification uses the full post-append ring expected value.
    std::vector<float> updated;
  };
  struct Weights { const Buffer& payload; const Buffer& scales; };
  static uint32_t groups(uint32_t n, uint32_t width);
  [[nodiscard]] static Status shape(bool valid, std::string_view name);
  static std::span<const float> view(const KernelValue& x);
  [[nodiscard]] static Result<size_t> row_bytes(MatrixWeights);
  [[nodiscard]] static Result<std::vector<float>> project(uint32_t m, std::span<const float>, MatrixWeights);
  static void rms_inplace(std::span<float>, float epsilon);
  [[nodiscard]] Result<Weights> upload(MatrixWeights);
  [[nodiscard]] Result<KernelValue*> output(std::string name, std::vector<float>);
  [[nodiscard]] Result<Buffer*> params(float threshold = 0, float position_scale = 1, float cap = 0);
  template<class T> Result<Buffer*> upload(std::span<const T> data) {
    ZERO_ASSIGN(buffer, kernel_upload(ctx_, data));
    auxiliary_.push_back(std::move(buffer));
    return &auxiliary_.back();
  }
  void check(std::string name, const KernelValue&);
  VkDeviceContext& ctx_;
  float epsilon_;
  std::deque<Buffer> auxiliary_;
  std::deque<KernelValue> values_;
  std::vector<Check> checks_;
  KernelBatch batch_;
};
}
