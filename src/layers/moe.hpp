#pragma once
// Qwen4 mixture of experts on Level Zero for one token. Routing happens on the
// GPU; the expert kernels read the chosen expert from the route buffer.
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <string>
#include <vector>

namespace zero {
// Router kernels reserve bit 31 of n for FP32 matrices with zero low words omitted.
// The output stride and downstream expert counts always use the unflagged row count.
[[nodiscard]] Result<uint32_t> qwen4_router_rows(const ZeBuffer&, uint32_t rows, uint32_t width);

struct Qwen4ZeMoeShape { uint32_t hidden, experts, used, width, shared_width; };
class Qwen4ZeMoe {
 public:
  [[nodiscard]] static Result<Qwen4ZeMoe> create(ZeContext&, const std::string& kernel_directory);
  struct Matrix { const ZeBuffer &words, &scales; };  // Q8_0
  struct Weights {
    const ZeBuffer &router, &shared_gate_row;   // FP32 matrices, each optionally stored as high words
    const ZeBuffer &gate, &up, &down;           // experts: IQ4_XS, IQ4_XS, Q4_K, packed
    Matrix shared_gate, shared_up, shared_down;
    // Every matrix Q5_K, packed by qwen4_ze_pack (the MTP block): the experts then run gate, up, SwiGLU and
    // down as separate products (moe_q5k), the shared matrices as dense_q5k with their `words` (scales unused).
    bool q5k=false;
    // Optional cache remap. The sum still uses the original routing weights.
    const ZeBuffer* slots=nullptr;
    uint32_t capacity=0;
    std::function<Status()> prepare={};
  };
  // logits: experts; routes: 2 used; gate_sum: 1; act: used * width;
  // outputs: used * hidden; shared_gate, shared_up, shared_act: shared_width; shared: hidden.
  struct Scratch {
    const ZeBuffer &logits, &routes, &gate_sum, &act, &outputs, &shared_gate, &shared_up, &shared_act,
        &shared;
  };
  // `step` is {position, 1, ...}. y receives `hidden` values.
  [[nodiscard]] Status record(ZeBatch&, const Qwen4ZeMoeShape&, const ZeBuffer& x, const ZeBuffer& y,
                              const Weights&, const Scratch&, const ZeBuffer& step) const;
 private:
  Qwen4ZeMoe() = default;
  std::vector<Qwen4ZeKernel> kernels_;
};
}
