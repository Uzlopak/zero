#pragma once
// A chunk of prompt tokens through the whole trunk at once. Most Q8_0 projections use INT16
// activations. The 35B DeltaNet alpha and beta
// projections share the Q5_K projection's FP16 activations and rounding errors.
// Experts use FP16 and are grouped over the chunk.
// Resident NVFP4 decode and verification reuse this arithmetic. Qwen4Ze
// runs the head on the last residual of a prompt chunk.
#include "model/config.hpp"
#include "model/engram.hpp"
#include "layers/attn_policy.hpp"
#include "runner/kernel.hpp"
#include "runner/prefill_adjacent.hpp"
#include "speculation/taps.hpp"
#include "speculation/verify.hpp"
#include "runner/weights.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace zero {
struct VisionBuffers { ZeBuffer positions,embeddings; };
class Qwen4ZePrefill {
 public:
  // Widest first so narrower graphs can borrow the first graph's scratch buffers.
  static constexpr std::array<uint32_t,8> widths{1024,512,256,128,64,32,16,8};
  static_assert(widths.front()==adjacent_chunk);
  struct Pair { Qwen4ZeWeights* peer; uint32_t split; };
  // Only projection scratch is padded. Keep each span on one attention path.
  static constexpr uint32_t pair_width(uint32_t start,size_t count,uint32_t blocks) {
    if (count<8 || count>512 || qwen4_qsa_selects_at(start,blocks)!=
        qwen4_qsa_selects_at(start+uint32_t(count)-1,blocks)) return 0;
    return uint32_t(count);
  }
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
  // The widest graph takes any multiple of eight tokens, so a prompt runs in as few pieces as possible. Only where the attention path
  // changes within the piece it is cut like the fixed widths, which keeps the bits. Eight tokens are faster in their own graph.
  static constexpr uint32_t flexible_piece(uint32_t start,uint32_t left,uint32_t blocks) {
    const uint32_t piece=std::min(left,widths.front());
    if (piece<=widths.back() || qwen4_qsa_selects_at(start,blocks)==qwen4_qsa_selects_at(start+piece-1,blocks)) return piece;
    return std::bit_floor(piece);
  }
  // Keep the original leading exact rows in this piece. The graph chooses
  // its attention path by its last row, including at the sparse transition.
  static constexpr size_t scheduled_width(uint32_t start,size_t count,size_t limit,uint32_t blocks) {
    if (limit>=count || limit<8) return count;
    const auto take=limit-(limit-count%8)%8;
    if (qwen4_qsa_selects_at(uint32_t(start+take-1),blocks)!=
        qwen4_qsa_selects_at(uint32_t(start+count-1),blocks)) return count;
    return take;
  }
  uint32_t capacity() const { return capacity_; }
  const uint32_t width;  // live rows, including short visual tails
  static constexpr bool flexible_for(uint32_t positions) { return positions>=widths.front(); }
  static constexpr bool group_layers(bool paged,bool nvfp4,bool vision_server) {
    return paged && (nvfp4 || vision_server);
  }
  static constexpr bool single_batch(uint32_t tokens,bool streaming,bool grouped) {
    return tokens==1 || streaming || grouped;
  }
  static constexpr uint32_t midpoint(uint32_t tokens,uint32_t layers,bool streaming,bool paged_nvfp4) {
    if (tokens!=widths.front() || !paged_nvfp4 || streaming) return 0;
    // On the 40-layer trunk, host preparation, embedding and PLE make
    // the first 20 layers slower. Move one layer into the second list.
    return layers==40?19:layers/2;
  }
  bool can_yield() const { return midpoint_!=0; }
  // Grouped submissions retain every histogram. Streamed lists include a second half for hits.
  const ZeBuffer* layer_histograms() const {
    return layer_counts_.empty()?nullptr:buffers_.at("counts");
  }
  // The fixed 16-key/32-value-head kernels advance four or eight state
  // rows per SIMD8 subgroup, with 16 subgroups in each workgroup.
  struct GdnDispatch { const char* kernel; uint32_t groups_per_head; };
  static constexpr GdnDispatch gdn_dispatch(uint32_t tokens) {
    return tokens==1?GdnDispatch{"gdn_decode",2}:GdnDispatch{"gdn_prefill",1};
  }
  // One graph opens the same attention gate for all its rows.
  static constexpr uint32_t exact_width(uint32_t start,uint32_t count,uint32_t blocks) {
    uint32_t width=std::min(count,Qwen4ZeVerify::max_width);
    while (width>1 && qwen4_qsa_selects_at(start,blocks)!=qwen4_qsa_selects_at(start+width-1,blocks)) --width;
    return width;
  }
  // Only projection scratch is tiled. The step used for KV and recurrent
  // state must still describe the live rows, including a partial last tile.
  static constexpr uint32_t projection_width(uint32_t live) {
    return (live+7u)&~7u;
  }
  // A full tile run uses its last row's attention gate. Append the partial
  // tile only if doing so preserves that gate and every tail row's gate.
  static constexpr uint32_t vision_width(uint32_t start,uint32_t count,uint32_t blocks) {
    const uint32_t full=count/8*8;
    if (!full) return exact_width(start,count,blocks);
    if (full<count && qwen4_qsa_selects_at(start+full-1,blocks)!=qwen4_qsa_selects_at(start+count-1,blocks))
      return full;
    return count;
  }
  // With DFlash 2 the prompt's last `tail` tokens use decode arithmetic for exact taps. How many
  // of a call's `count` tokens those are, when `following` more of the prompt come after the call.
  static constexpr size_t exact_tokens(size_t tail, size_t count, size_t following) {
    return following<tail?std::min(tail-following,count):0;
  }
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZePrefill>> create(ZeContext&, const std::string& directory,
      Qwen4ZeWeights&, const Qwen4Config&, uint32_t layers, const Qwen4Engram& engram, uint32_t positions, uint32_t width,
      const Qwen4ZePrefill* wider=nullptr, bool nvfp4=false, const Qwen4ZeTaps* taps=nullptr,
      bool qsa_pair=true, const VisionBuffers* vision=nullptr, bool vision_server=false,Pair pair={nullptr,0},
      bool flexible=false);  // wider: lends its activation buffers; nvfp4: the
      // KV cache's format (qwen4_kv_row_bytes)
  // What create() refuses before loading anything.
  [[nodiscard]] static Status check(const Qwen4Config&, uint32_t layers, uint32_t positions, uint32_t width,
                                    const Qwen4ZePrefill* wider);
  // Engram rows of the chunk's token t, to be filled by the host before run().
  std::span<uint8_t> rows(uint32_t t, uint32_t count=1);
  // Any multiple of eight tokens up to the width: the host sets every dispatch's group count before a run.
  bool flexible() const { return flexible_; }
  uint32_t live() const { return live_; }  // rows of the last run
  // The one-token graph applies the delta-net records still owed by itself (gdn_pending.hpp): no settle() before it.
  bool lazy_state() const { return gdn_lazy_!=nullptr; }
  // Device address of token t's residual after the last run(), hidden * streams floats.
  const void* residual(uint32_t t) const;
  const ZeBuffer& residuals() const { return *buffers_.at("residual"); }
  // Diagnostic views expire on return. Cells are present only for sparse attention layers.
  using Observer=std::function<Status(uint32_t position,uint32_t layer,uint32_t rows,
                                      std::span<const uint32_t> counts,std::span<const uint32_t> cells)>;
  // The one-token graph waits before the engram's layer, so its rows may still be on their way when it is submitted.
  bool holds() const { return holds_; }
  // Runs `width` tokens starting at `position`. With `profile`, adds each dispatch's GPU time to its name. With
  // `arrive`, which needs holds() and no profile, the rows are complete once it returns: the GPU meanwhile runs the
  // layers before them.
  [[nodiscard]] Status run(std::span<const uint32_t> tokens, uint32_t position,
                           ZeProfile* profile=nullptr,const std::function<void()>& yield={},
                           std::span<const uint32_t> peer={},uint32_t peer_position=0,const Observer* observer=nullptr,
                           const std::function<Status()>* arrive=nullptr);

 private:
  Qwen4ZePrefill(ZeContext& context, Qwen4ZeWeights& weights, const Qwen4Config& config, uint32_t tokens)
      : width(tokens), context_(context), w_(weights), c_(config) {}
  friend class Qwen4ZeVerify;
  // layers: how many the chunk runs (a layer's last combine norms the next one's streams when that is next).
  [[nodiscard]] Status record_layer(ZeBatch&, uint32_t layer, uint32_t layers, Qwen4ZeVerify* pending=nullptr,
                                    PrefillHalf* half=nullptr);
  [[nodiscard]] Status record_adjacent(ZeBatch&,uint32_t layer,uint32_t layers);
  // The submission part of run(), whose tokens end before `end`.
  [[nodiscard]] Status submit(uint32_t position,uint32_t end,ZeProfile*,const std::function<void()>& yield,const Observer*,
                              const std::function<Status()>* arrive);
  ZeContext& context_;
  Qwen4ZeWeights& w_;
  const Qwen4Config& c_;
  const Qwen4ZeTaps* taps_=nullptr;
  const VisionBuffers* vision_=nullptr;
  GdnPending* gdn_lazy_=nullptr;  // set in the width 1 graph, see lazy_state()
  Pair pair_{};
  [[nodiscard]] Status pair_attention(ZeBatch&,const std::string&,const ZeBuffer&,const ZeBuffer&,
                                      const ZeBuffer&,const ZeBuffer&);
  std::map<std::string,Qwen4ZeKernel> kernels_;
  std::map<std::string,const ZeBuffer*> buffers_;  // activations, by name
  ZeBuffer normalized_view_;
  ZeBuffer router_count_;  // moe_route_decode's arrival count; only the width 1 graph has it
  std::unique_ptr<AdjacentPrefill> adjacent_;
  std::vector<ZeBatch> batches_;
  uint32_t midpoint_=0;
  bool holds_=false;
  bool fuse_mix_=false;  // hc_up_mix_32 writes the delta net's FP16 planes itself, instead of `mixed`
  std::vector<ZeBuffer> layer_counts_;  // Preserve every layer's counts when profiling a single submission.
  std::optional<ZeGate> dense_gate_, sparse_gate_;  // attention, see qwen4_qsa_open
  // full: attn_full_prefill_nvfp4, which takes the place of attn_g8 and the merge; merge: attn_merge_q16_compact, for the paths
  // whose kernel does not merge itself (attn_full_prefill_nvfp4 and, on the sparse path, attn_qsa_prefill_nvfp4 do).
  // list: qsa_select and attn_qsa_prefill_nvfp4, which also run without the indexer's query and scores (qwen4_attn_qsa_early).
  std::optional<ZeGate> full_gate_, merge_gate_, list_gate_;
  uint32_t stride_=1;                              // the most QSA blocks the caches hold
  uint32_t capacity_=0;
  bool flexible_=false;
  uint32_t live_=0;
  std::optional<ZeGate> base_gate_;
  bool qsa_pair_=false;                           // two exact E4M3 queries per score subgroup
  // step_: the chunk's {position, tokens, epsilon, rope_base}, then the same for each token alone,
  // then the padded tile width for gdn_out_q16.
  ZeBuffer ids_, step_, rows_, counts_;  // counts_: the expert list lengths, read back when profiling
  size_t row_bytes_=0;
  const char* ple_decoder_=nullptr;
};
}
