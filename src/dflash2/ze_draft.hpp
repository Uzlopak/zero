#pragma once
// The DFlash 2 draft step on the GPU, from the trunk's tap ring to a drafted path: the missing taps go through the
// drafter's context (Dflash2Ze::ingest), the anchor and mask rows are embedded from the target's Q5_K table, the block
// pass runs, the 7 normed rows go through the target's Q6_K head and a top-16, the selector's gate and its parallel
// walk (dflash2_select_ze) choose the path, greedy or, with draws, sampled. The host reads only the drafted ids and their confidences.
#include "dflash2/ze.hpp"
#include "model/config.hpp"
#include "speculation/taps.hpp"

namespace zero {
class Dflash2ZeDraft {
 public:
  // `taps` must outlive this and tap the drafter's layers (config().targets).
  [[nodiscard]] static Result<Dflash2ZeDraft> create(ZeContext&, const std::string& kernel_directory,
                                                    const std::string& drafter_directory, Qwen4ZeWeights&,
                                                    const Qwen4Config&, const Qwen4ZeTaps& taps);
  // Whether a drafter of `c` with taps of `slots` x `width` fits the target and the draft kernels.
  [[nodiscard]] static Status check(const Dflash2Config& c, const Qwen4Config& target, uint32_t slots, uint32_t width);
  const Dflash2Config& config() const { return drafter_.config(); }
  // The path after `anchor` at position `pos`: block - 1 token ids and each one's share of its row's candidates.
  // The context is the taps of the positions before `pos`, which must all be in the ring.
  // `draws`: one uniform draw per row to sample the path (a negative one keeps its row greedy); empty: greedy.
  [[nodiscard]] Status draft(uint32_t anchor, uint32_t pos, std::vector<uint32_t>& ids, std::vector<float>& confidence,
                             std::span<const float> draws={});
  // The sequence restarted: the context is empty again.
  void reset() { ingested_=0; }
  void set_profile(ZeProfile* sink) { drafter_.set_profile(sink); }

 private:
  Dflash2ZeDraft(Dflash2Ze drafter, const Qwen4ZeTaps& taps, ZeBatch embed, ZeBatch head)
      : drafter_(std::move(drafter)), taps_(taps), embed_(std::move(embed)), head_(std::move(head)) {}
  [[nodiscard]] Status catch_up(uint32_t pos);
  Dflash2Ze drafter_;
  const Qwen4ZeTaps& taps_;
  ZeBatch embed_, head_;
  ZeBuffer words_, picks_, confidence_, draws_;   // {anchor, mask id}; the drafted ids; their confidences; the rows' draws
  uint32_t ingested_=0;
};
}
