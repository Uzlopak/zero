#pragma once
// The draft head's screened greedy choice on Level Zero. A 2-bit copy of the Q6_K output matrix ranks every
// row from an int8 copy of x (screen_pack, then the screen kernel); the rows within `margin` logits of the
// screen's best are scored exactly by dense_q6k_screened, dense_q6k's own code, so their logits equal the full
// head's; every other logit is -inf, and the greedy choice over them is the draft. The copy reads ~2.5 bits a
// weight against Q6_K's 6.6. It is packed on the CPU once at load; everything per token runs on the GPU.
#include "runner/kernel.hpp"
#include "format/screen_codec.hpp"
#include "ze/batch.hpp"

#include <memory>
#include <span>
#include <vector>

namespace zero {
// The 2-bit copy of a Q6_K matrix (GGUF blocks; `rows` rows of `width` values): per 32 values the codes and
// FP16 step of screen_fit, in tiles of 16 rows. Group (row, block) is at
// at = ((row / 16) * (width / 32) + block) * 16 + row % 16, with its code words codes[2 * at], codes[2 * at + 1]
// and its step steps[at]. The last tile's rows past `rows` are zero.
struct Qwen4ScreenPack {
  std::vector<uint32_t> codes;
  std::vector<uint16_t> steps;
};
[[nodiscard]] Result<Qwen4ScreenPack> qwen4_screen_pack(std::span<const uint8_t> raw, uint32_t rows, uint32_t width);

class Qwen4ZeScreen {
 public:
  // Rows scored within this many logits of the screen's best are scored exactly.
  static constexpr float margin=5.f;
  struct Table;
  const std::shared_ptr<const Table>& table() const { return table_; }
  // `raw`: the GGUF's Q6_K matrix of `rows` rows of `width` values; the copy goes to device memory.
  [[nodiscard]] static Result<Qwen4ZeScreen> create(ZeContext&, const std::string& kernel_directory,
                                                    std::span<const uint8_t> raw, uint32_t rows, uint32_t width,
                                                    std::shared_ptr<const Table> shared={});
  // x: width floats; output: the matrix as qwen4_ze_pack gives it;
  // logits: rows; partials: two per 1024 rows; token: the greedy choice, -1 for unusable logits.
  struct Buffers { const ZeBuffer &x, &output, &logits, &partials, &token; };
  [[nodiscard]] Status record(ZeBatch&, const Buffers&) const;
  [[nodiscard]] Status pack(ZeBatch&,const ZeBuffer& x) const;
  [[nodiscard]] Status score_pair(ZeBatch&,const ZeKernel&,const Qwen4ZeScreen&,
                                  const ZeGate* left,const ZeGate* right) const;
  [[nodiscard]] Status finish(ZeBatch&,const Buffers&) const;
  // The screen's approximate logits of the last run.
  const ZeBuffer& scores() const { return scores_; }
  // Device bytes create() allocates for `rows` of `width`.
  static size_t device_bytes(uint32_t rows, uint32_t width);
  static size_t scratch_bytes(uint32_t rows,uint32_t width);

 private:
  Qwen4ZeScreen(Qwen4ZeKernel p, Qwen4ZeKernel s, Qwen4ZeKernel g, Qwen4ZeKernel r)
      : pack_(std::move(p)), screen_(std::move(s)), greedy_(std::move(g)), rescore_(std::move(r)) {}
  uint32_t rows_=0, width_=0;
  Qwen4ZeKernel pack_, screen_, greedy_, rescore_;
  std::shared_ptr<const Table> table_;
  ZeBuffer activation_, scores_, best_;
};
}
