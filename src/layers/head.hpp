#pragma once
// The two ends of Qwen4 on Level Zero for one token: the token embedding into the
// residual streams, and the head mixer, vocabulary projection and greedy choice.
#include "layers/hc.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <utility>
#include <vector>

namespace zero {
class Qwen4ZeHead {
 public:
  [[nodiscard]] static Result<Qwen4ZeHead> create(ZeContext&, const std::string& kernel_directory);
  // `table`: Q5_K rows as qwen4_ze_pack gives them. ids[0] is the token.
  [[nodiscard]] Status embed(ZeBatch&, const ZeBuffer& ids, const ZeBuffer& table, const ZeBuffer& residual,
                             uint32_t hidden, uint32_t streams, uint32_t vocab) const;
  // `output`: Q6_K as qwen4_ze_pack gives it. logits: vocab; partials: two per
  // 1024 logits, of which the paired head uses the first two for its best score; token: the greedy choice, -1 for unusable logits.
  struct Output { const ZeBuffer &output, &logits, &partials, &token; };
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeHc&, const Qwen4ZeHcShape&, const ZeBuffer& residual,
                              const Qwen4ZeHc::Weights&, const Qwen4ZeHc::State&, const Output&, uint32_t vocab) const;
 private:
  enum Kernel : uint8_t { embedding, dense, paired, greedy, choice, count };
  explicit Qwen4ZeHead(std::vector<Qwen4ZeKernel> kernels) : k_(std::move(kernels)) {}
  const ZeKernel& kernel(Kernel k) const { return k_[k].kernel; }
  std::vector<Qwen4ZeKernel> k_;  // by Kernel
};
}
