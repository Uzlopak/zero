#pragma once
// The verify trunk of speculative decoding: `width` tokens (the next token and the drafts after it) through
// the whole model and the head in one pass, each computed exactly as one-token decoding computes it (the
// m-token kernels are bit-identical per token, see qwen4_ze_tokens_test), so row t's choice, greedy or sampled
// with the row's draw, is the token plain decoding would pick after token t with that draw. The recurrent
// states (the delta nets' conv history and memory, the engram history) are read but not written; commit()
// keeps the first `accepted` tokens: the conv and engram histories move at once, the memory with the next pass
// (gdn_pending.hpp). A prompt prefix always accepts every row, so its convolution
// and delta-net states can advance in the trunk.
// Attention writes every token's keys and values: a rejected token's are overwritten when its position
// comes again.
#include "runner/model_sampler.hpp"
#include "model/config.hpp"
#include "model/engram.hpp"
#include "runner/kernel.hpp"
#include "runner/grammar.hpp"
#include "runner/penalties.hpp"
#include "speculation/taps.hpp"
#include "runner/weights.hpp"
#include "ze/batch.hpp"

#include <functional>
#include <array>
#include <deque>
#include <map>
#include <memory>
#include <optional>
#include <span>
#include <string>

namespace zero {

class GdnPending;
class Qwen4ZePrefill;
class Qwen4ZeVerify {
 public:
  static constexpr uint32_t max_width=8;
  struct SegmentSpec { Qwen4ZeWeights* weights;const Qwen4ZeTaps* taps;uint32_t rows; };
  struct SegmentRun { std::span<const uint32_t> tokens;uint32_t position;std::span<const SampleParams> draws;Qwen4ZeGrammar* grammar;Qwen4Penalties* penalties=nullptr; };
  // Prefix mode commits every input row without projecting vocabulary logits.
  enum class Mode { verify, prefix };
  const uint32_t width;
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeVerify>> create(ZeContext&, const std::string& directory,
      Qwen4ZeWeights&, const Qwen4Config&, const Qwen4Engram& engram, uint32_t positions, uint32_t width,
      bool nvfp4=false, const Qwen4ZeTaps* taps=nullptr,std::span<const SegmentSpec> segments={},
      Mode mode=Mode::verify,Qwen4ZePrefill* packed=nullptr,ZeArena* joint_scratch=nullptr);
  [[nodiscard]] Status run_joint(std::span<const SegmentRun>,const std::function<Status()>& read_rows,ZeProfile* profile=nullptr);
  [[nodiscard]] Status commit_joint(std::span<const uint32_t> accepted,ZeProfile* profile=nullptr);
  // Engram rows of token t, filled by `read_rows` during run() while the GPU runs the layers before the engram.
  std::span<uint8_t> rows(uint32_t t);
  // With ZERO_ZE_ROUTES=1: per layer, per token, the chosen expert ids then their weights (2 * experts_used words), of the last run.
  const ZeBuffer* route_log() const { return route_log_?&*route_log_:nullptr; }
  // Runs `width` tokens from `position`. With `draws` (one per row), each row samples as one-token decoding's
  // sampler does with that draw; without, each row is greedy. With `profile`, adds each dispatch's GPU time
  // under "verify <name>".
  [[nodiscard]] Status run(std::span<const uint32_t> tokens, uint32_t position, const std::function<Status()>& read_rows,
                           std::span<const SampleParams> draws={}, ZeProfile* profile=nullptr, Qwen4ZeGrammar* grammar=nullptr,
                           Qwen4Penalties* penalties=nullptr);
  [[nodiscard]] Result<uint32_t> constrained_acceptance(uint32_t segment=0) const;
  // After run(): row t's choice, -1 for unusable logits.
  int32_t pick(uint32_t t) const;
  // Applies the recurrent updates of the first `accepted` tokens of the last run, 1 <= accepted <= width.
  [[nodiscard]] Status commit(uint32_t accepted, ZeProfile* profile=nullptr);
  // Device address of token t's residual after the last layer of the last run, hidden * streams floats.
  const void* residual(uint32_t t) const;
  // Device buffer of the last run's logits, width rows of vocab. Prefix graphs have no head.
  const ZeBuffer* logits() const { return sample_gate_?buffers_.at("vocab_logits"):nullptr; }

 private:
  friend class Qwen4ZePrefill;
  Qwen4ZeVerify(ZeContext& context, Qwen4ZeWeights& weights, const Qwen4Config& config, uint32_t tokens)
      : width(tokens), context_(context), w_(weights), c_(config) {}
  [[nodiscard]] Status record_layer(ZeBatch&, uint32_t layer);
  [[nodiscard]] Status record_delta_net(ZeBatch&, uint32_t layer);
  [[nodiscard]] Status record_attention(ZeBatch&, uint32_t layer);
  [[nodiscard]] Status record_experts(ZeBatch&, uint32_t layer);
  [[nodiscard]] Status record_head(ZeBatch&);
  // One dispatch of a loaded kernel, 128 lanes a group; project() is the Q8_0 projection of all `width` rows.
  [[nodiscard]] Status dispatch(ZeBatch&,const char* kernel,std::array<uint32_t,3> grid,std::initializer_list<ZeArg>,
      bool wait=true);
  [[nodiscard]] Status project(ZeBatch&,const char* name,const ZeArg& x,const ZeArg& words,const ZeArg& scales,
      const ZeArg& y,uint32_t k,uint32_t n,bool wait=true);
  const ZeBuffer& buffer(const char* name) const { return *buffers_.at(name); }
  [[nodiscard]] Status joint_ple(ZeBatch&,const std::string&,const ZeBuffer& conv);
  [[nodiscard]] Status defer_gdn(ZeBatch&,const std::string&,const ZeBuffer& input,const ZeBuffer& mixed,
      const ZeBuffer& alpha,const ZeBuffer& history,const ZeBuffer& memory,const ZeBuffer& dt,const ZeBuffer& a);
  [[nodiscard]] Status joint_gdn(ZeBatch&,const std::string&,const ZeBuffer& input,const ZeBuffer& mixed,
      const ZeBuffer& alpha,const ZeBuffer& conv,const ZeBuffer& dt,const ZeBuffer& a);
  [[nodiscard]] Status joint_attn(ZeBatch&,const std::string&,const ZeBuffer& qn,const ZeBuffer& kn,
      const ZeBuffer& index_qn,const ZeBuffer& index_kn);
  [[nodiscard]] Status joint_taps(ZeBatch&,uint32_t layer);
  [[nodiscard]] Status initialize_segments(const std::string& directory,std::span<const SegmentSpec>);
  [[nodiscard]] Status record_segment_sample(uint32_t);
  [[nodiscard]] Status collect_batch(const ZeBatch&,ZeProfile*);
  [[nodiscard]] Result<const ZeBuffer*> view(const ZeBuffer&,size_t offset,size_t bytes);
  [[nodiscard]] Result<const ZeBuffer*> scratch(const std::string& name, size_t floats);
  ZeContext& context_;
  Qwen4ZeWeights& w_;
  const Qwen4Config& c_;
  const Qwen4ZeTaps* taps_=nullptr;
  GdnPending* pending_=nullptr;  // the one sequence's; none for a graph that writes the state itself
  std::map<std::string,Qwen4ZeKernel> kernels_;
  std::map<std::string,const ZeBuffer*> buffers_;  // activations and per-layer commit inputs, by name
  struct Segment {
    Qwen4ZeWeights* weights;const Qwen4ZeTaps* taps;uint32_t first,count;
    GdnPending* pending=nullptr;
    ZeBuffer step,commit;
    ZeGate dense,sparse,sample;
    std::optional<ZeBatch> sampling,penalty_batch;
    std::array<std::optional<ZeBatch>,Qwen4ZeGrammar::variants> grammar;
    uint32_t variant=0;
    Qwen4ZeGrammar* grammar_owner=nullptr;
    bool sampled=false,constrained=false;
    std::array<const ZeBuffer*,7> selection{};
  };
  std::optional<ZeArena> private_arena_;
  ZeArena* scratch_arena_=nullptr;
  std::deque<ZeBuffer> owned_,views_;
  std::vector<Segment> segments_;
  std::optional<ZeBuffer> route_log_;
  std::optional<ZeGate> sample_gate_;              // the sampler passes run only with draws
  std::optional<ZeGate> dense_gate_, sparse_gate_;  // attention, see qwen4_qsa_open
  uint32_t stride_=1;                              // the most QSA blocks the caches hold
  std::optional<ZeBatch> trunk_, commit_, penalty_batch_, penalty_sample_;
  std::array<std::optional<ZeBatch>,Qwen4ZeGrammar::variants> grammar_batches_;
  Qwen4ZeGrammar* grammar_owner_=nullptr;
  // step_: the run's {position, tokens, epsilon, rope_base}, then the same for each token alone; commit_step_:
  // {position, accepted, ...}. picks_: 64 bytes per row, its greedy choice and then the sampler's state
  // (sample.cl); params_ and sampled_: 16 bytes per row, its draw (SampleParams) and its sampled token.
  ZeBuffer ids_, step_, commit_step_, rows_, picks_, params_, sampled_;
  size_t row_bytes_=0;
  const char* ple_decoder_=nullptr;
  bool ran_=false, sampling_=false, constrained_=false;
};

// The drafts that stand after run() or run_joint(): `tokens` were the rows from `first` on, the selected token
// and its drafts. Row t's choice is the token after row t's token, so draft t + 1 stands while every row before
// it agrees.
inline uint32_t qwen4_accepted(const Qwen4ZeVerify& verify, std::span<const uint32_t> tokens, uint32_t first=0) {
  uint32_t accepted=0;
  while (accepted+1<tokens.size() && verify.pick(first+accepted)==int32_t(tokens[accepted+1])) ++accepted;
  return accepted;
}
}
