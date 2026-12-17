#pragma once
// A chunk of prompt tokens through the whole trunk at once. Most Q8_0 projections use INT16
// activations. The 35B DeltaNet alpha and beta
// projections share the Q5_K projection's FP16 activations and rounding errors.
// Experts use FP16 and are grouped over the chunk.
// Results differ slightly from the one-token path. No head: Qwen4Ze runs its own on the residual
// of the chunk's last token (residual()).
#include "model/config.hpp"
#include "model/engram.hpp"
#include "layers/attn.hpp"
#include "runner/kernel.hpp"
#include "speculation/taps.hpp"
#include "speculation/verify.hpp"
#include "runner/weights.hpp"
#include "ze/batch.hpp"

#include <array>
#include <bit>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace zero {
class Qwen4ZePrefill {
 public:
  // Widest first so narrower graphs can borrow the first graph's scratch buffers.
  static constexpr std::array<uint32_t,8> widths{1024,512,256,128,64,32,16,8};
  // Up to 32 runs, attn_g8 assigns one 64-key chunk to each nonempty
  // run. Omitting trailing empties preserves that partition at every row.
  [[nodiscard]] static constexpr uint32_t dense_segments(uint32_t position,uint32_t width) {
    return std::min(qwen4_attn_segments,(position+width-1)/64+1);
  }
  [[nodiscard]] static constexpr std::span<const uint32_t> widths_for(uint32_t positions) {
    std::span<const uint32_t> fits=widths;
    // The head reads the last residual directly, so it needs no spare KV position.
    while (!fits.empty() && positions<fits.front()) fits=fits.subspan(1);
    return fits;
  }
  // Preserve scalar arithmetic for the leading remainder. Each original graph chooses its
  // attention path from its last row, so leave sparse and crossing runs on their original schedule.
  struct Plan { uint32_t prefix=0,combined=0; };
  static constexpr Plan plan(uint32_t count,uint32_t start,uint32_t blocks,uint32_t capacity) {
    if (count<widths.back()) return {};
    const uint32_t first=count%widths.back(),batch=count-first;
    Plan result;
    if (first>=2 && !qwen4_qsa_selects_at(start+first-1,blocks)) result.prefix=first;
    if (!std::has_single_bit(batch) && batch<=capacity && !qwen4_qsa_selects_at(start+count-1,blocks))
      result.combined=batch;
    return result;
  }
  uint32_t capacity() const { return capacity_; }
  const uint32_t width;  // tokens per chunk, a multiple of 8
  // One verification graph opens the same attention gate for all its rows.
  static constexpr uint32_t exact_width(uint32_t start,uint32_t count,uint32_t blocks) {
    for (const uint32_t tile:{Qwen4ZeVerify::prefix_width,Qwen4ZeVerify::prefix_panel})
      if (count>=tile && qwen4_qsa_selects_at(start,blocks)==qwen4_qsa_selects_at(start+tile-1,blocks)) return tile;
    uint32_t width=std::min(count,Qwen4ZeVerify::max_width);
    while (width>1 && qwen4_qsa_selects_at(start,blocks)!=qwen4_qsa_selects_at(start+width-1,blocks)) --width;
    return width;
  }
  // With DFlash 2 the prompt's last `tail` tokens use decode arithmetic for exact taps. How many
  // of a call's `count` tokens those are, when `following` more of the prompt come after the call.
  static constexpr size_t exact_tokens(size_t tail, size_t count, size_t following) {
    return following<tail?std::min(tail-following,count):0;
  }
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZePrefill>> create(ZeContext&, const std::string& directory,
      Qwen4ZeWeights&, const Qwen4Config&, uint32_t layers, const Qwen4Engram& engram, uint32_t positions, uint32_t width,
      const Qwen4ZePrefill* wider=nullptr, bool nvfp4=false, const Qwen4ZeTaps* taps=nullptr,
      bool qsa_pair=true);  // wider: lends its activation buffers; nvfp4: the
      // KV cache's format (qwen4_kv_row_bytes)
  // What create() refuses before loading anything.
  [[nodiscard]] static Status check(const Qwen4Config&, uint32_t layers, uint32_t positions, uint32_t width,
                                    const Qwen4ZePrefill* wider);
  // Engram rows of the chunk's token t, to be filled by the host before run().
  std::span<uint8_t> rows(uint32_t t);
  // Device address of token t's residual after the last run(), hidden * streams floats.
  const void* residual(uint32_t t) const;
  const ZeBuffer& residuals() const { return *buffers_.at("residual"); }
  // Runs `width` tokens starting at `position`. With `profile`, adds each dispatch's GPU time to its name.
  [[nodiscard]] Status run(std::span<const uint32_t> tokens, uint32_t position,
                           ZeProfile* profile=nullptr);

 private:
  Qwen4ZePrefill(ZeContext& context, Qwen4ZeWeights& weights, const Qwen4Config& config, uint32_t tokens)
      : width(tokens), context_(context), w_(weights), c_(config) {}
  // layers: how many the chunk runs (a layer's last combine norms the next one's streams when that is next).
  [[nodiscard]] Status record_layer(ZeBatch&, uint32_t layer, uint32_t layers);
  ZeContext& context_;
  Qwen4ZeWeights& w_;
  const Qwen4Config& c_;
  const Qwen4ZeTaps* taps_=nullptr;
  std::map<std::string,Qwen4ZeKernel> kernels_;
  std::map<std::string,const ZeBuffer*> buffers_;  // activations, by name
  std::vector<ZeBatch> batches_;
  std::vector<ZeBuffer> layer_counts_;  // streaming records all layers together, retain counts for profiling
  std::optional<ZeGate> dense_gate_, sparse_gate_;  // attention, see qwen4_qsa_open
  uint32_t stride_=1;                              // the most QSA blocks the caches hold
  uint32_t capacity_=0;
  bool qsa_pair_=false;                           // two exact E4M3 queries per score subgroup
  // step_: the chunk's {position, tokens, epsilon, rope_base}, then the same for each token alone,
  // (the last entry is unused).
  ZeBuffer ids_, step_, rows_, counts_;  // counts_: the expert list lengths, read back when profiling
  size_t row_bytes_=0;
  const char* ple_decoder_=nullptr;
};
}
