#pragma once
#include "runner/decode_batch.hpp"
#include "runner/restore_selector.hpp"
// The Qwen4 trunk on Level Zero; FP32 or NVFP4 KV, independent sequence state.
// The CPU reads engram rows and optional expert misses. Sampling runs on the GPU.
#include "model/config.hpp"
#include "model/vision.hpp"
#include <array>
#include "runner/checkpoint_pool.hpp"
#include "runner/checkpoint_stream.hpp"
#include "runner/write_through.hpp"
#include "runner/kv_copy_source.hpp"
#include "ze/copy_batch.hpp"
#include "runner/expert_activity.hpp"
#include "runner/state_rows.hpp"
#include "model/engram.hpp"
#include "layers/attn.hpp"
#include "dflash2/width.hpp"
#include "dflash2/ze_draft.hpp"
#include "speculation/draft_gate.hpp"
#include "layers/gdn.hpp"
#include "layers/head.hpp"
#include "layers/moe.hpp"
#include "layers/ple.hpp"
#include "model/engram_reader.hpp"
#include "runner/prefill.hpp"
#include "runner/penalties.hpp"
#include "runner/prompt_graphs.hpp"
#include "layers/screen.hpp"
#include "speculation/taps.hpp"
#include "speculation/verify.hpp"
#include "speculation/mtp_prefill.hpp"
#include "runner/weights.hpp"
#include "runner/grammar.hpp"
#include "text/tokenizer.hpp"

#include <deque>
#include <map>
#include <memory>
#include <optional>
#include <random>
#include <vector>

namespace zero {
class ExpertFile;
class DiskCache;
enum class KvSharing { disabled, release_pages, always };
struct Qwen4ZeOptions {
  std::string model_path,expert_cache_unpacked_path;
  uint32_t positions=0;   // the KV caches' length; 0: Qwen4Ze::default_positions (at most the model's context)
  uint32_t qsa=0;         // positions sparse attention keeps, a multiple of 4, for checks at short context; 0: the
                          // model's indexer top-k (2048)
  uint32_t layers=0;      // load only the first layers, for checking; no head then
  bool trace=false;       // one submission per layer, so residuals can be read
  bool expert_activity=false;  // collect per-layer counts for completed target passes
  bool batched=true;      // prompts in chunks (approximate, see prefill.hpp)
  bool draft_prefill=true; // cache-only MTP updates for prompts and follow rows; false: full-block oracle
  bool qsa_pair=true;     // exact two-query NVFP4 score tiles in prefill; false: one-query oracle
  bool nvfp4_kv=false;    // the KV cache as NVFP4 rows (qwen4_kv_row_bytes), 144 bytes a head row instead of 1 KB
  bool vision_server=false; // share the grouped prefill schedule across text and image widths
  bool paged_state=false; // fixed cache addresses, device pages added as this sequence grows
  KvSharing share_kv=KvSharing::disabled;
  bool draft=false;       // load the MTP block (blk.<layers>, about 0.6 GB more) for draft()
  uint32_t drafts=1;      // with draft: tokens speculate() drafts per step, 1 to 3; past the first the block runs on
                          // its own output streams (the MTP layer is trained for several steps)
  uint32_t dflash2_exact_tail=0;  // Opt in to decode arithmetic for the last N prompt rows.
  bool dflash2_sampled=false;   // with dflash2 and sampling: the drafter samples its path (its own draws, apart from the sampling
                                // sequence, so the output stays the same) instead of taking the best; never keeps more drafts
  bool adaptive=true;     // with dflash2: the verify width follows the confidences (dflash2_width.hpp).
                          // With draft: granit's draft-length rule (draft_rule.hpp) stops the chain at a draft
                          // unlikely to be kept, and speculate() verifies the drafts before it; false: every draft
  bool screen=true;       // with draft: the draft head ranks the vocabulary with a 2-bit copy (0.17 GB) and
                          // scores only the rows near its best (screen.hpp); draft_logits() is -inf elsewhere
  std::string dflash2;          // a DFlash 2 drafter directory (dflash2_model.hpp): speculate() drafts with it instead of the
                                // MTP block (exclusive with draft); sets taps, drafts is 1 to 3 as for the block
  uint32_t ngram=0;             // with dflash2: draft from an earlier repeat of the last this many tokens (ngram.cpp); 0: off
  CheckpointLimits checkpoints;  // the sequence's checkpoints in host memory (checkpoint())
  double checkpoint_replay_ms=0;  // cost per token for pooled eviction, zero keeps global LRU
  std::shared_ptr<DiskCache> disk_cache;  // optional, shared by sibling sequences
  std::shared_ptr<DiskCache> start_cache;  // optional: conversation-start checkpoints, --start-cache-dir
  std::shared_ptr<CheckpointMetrics> checkpoint_metrics;
  std::vector<uint32_t> taps;   // DFlash 2 taps (taps.hpp): the trunk layers whose next attention read is kept per position
  uint32_t max_expert_cache=0;  // resident by default, otherwise maximum device slots per trunk layer
  uint32_t eviction_idle_seconds=default_eviction_idle_seconds;
  uint32_t idle_core_slots=0;
  uint32_t core_idle_seconds=default_expert_cache_core_idle_seconds;
  uint32_t expert_cache_memory_reserve_mib=default_expert_cache_memory_reserve_mib;
  uint32_t expert_cache_read_threads=default_expert_cache_read_threads;
  bool remember_experts=false;  // keep a list of the cached experts beside the model, for restore_experts()
};
class Qwen4Ze {
 public:
  ~Qwen4Ze();
  // Sibling sequences, one pending token plus capped drafts each, at most eight
  // rows together. Results keep input order and each sequence's scalar RNG path.
  struct BatchStep { Qwen4Ze* sequence;uint32_t pending,maximum;bool prompt=false; };
  [[nodiscard]] static Result<DecodeBatch> speculate_batch(std::span<const BatchStep>);
  const void* sequence_group() const { return vision_||options_.trace||layers_!=c_.layers?nullptr:group_.get(); }
  static constexpr uint32_t default_positions=8192;
  // The GGUF and the engram are borrowed and must outlive the model. Fails
  // before loading if the weights would not fit in available memory.
  [[nodiscard]] static Result<std::unique_ptr<Qwen4Ze>> create(const GgufFile&, const Qwen4Engram&,
      const std::string& kernel_directory, const Qwen4ZeOptions& = {});
  // Siblings share the context, weights, stage scratch, expert cache and optional activity totals. Serialize calls.
  [[nodiscard]] Result<std::unique_ptr<Qwen4Ze>> new_sequence();
  std::shared_ptr<const ExpertActivity> expert_activity() const { return activity_; }
  void observe_experts(ExpertActivity::Observer observer) { if (activity_) activity_->observe(std::move(observer)); }
  std::shared_ptr<const ExpertLoadMetrics> expert_load_metrics() const {
    if (auto* cache=weights_->experts()) return cache->load_metrics();
    return std::make_shared<ExpertLoadMetrics>(uint64_t(layers_)*c_.experts);
  }
  std::string expert_cache_file() const;
  // Loads the experts the list kept by remember_experts names. Call once the engine has all its sequences.
  [[nodiscard]] Status restore_experts() {
    auto* cache=weights_->experts();
    return cache?cache->restore():Status{};
  }
  size_t expert_cache_bytes() const {
    return weights_->experts()?weights_->experts()->committed_bytes():0;
  }
  ExpertReads expert_reads() const {
    return weights_->experts()?weights_->experts()->reads():ExpertReads{};
  }
  uint32_t positions() const { return positions_; }
  std::shared_ptr<ZeContext> vision_context() const { return context_; }
  std::string device_description() const { return context_->name()+" deviceID="+std::to_string(context_->device_id()); }
  size_t position() const { return tokens_.size(); }
  bool has_adjacent_prefill() const { return adjacent_!=nullptr; }
  void reset();
  [[nodiscard]] Status set_vision(const VisionPrompt&);
  [[nodiscard]] Result<bool> keep_vision();
  [[nodiscard]] Status restore_vision(size_t end);
  // `following`: more tokens of the same prompt that later calls bring (options.dflash2_exact_tail counts from its end).
  [[nodiscard]] Status prefill(std::span<const uint32_t> tokens, size_t following=0);
  size_t prefill_slice(size_t count,size_t limit) const {
    const auto start=tokens_.size();
    if (start>=positions_ || count>positions_-start) return count;
    return Qwen4ZePrefill::scheduled_width(uint32_t(start),count,limit,qsa_blocks());
  }
  // Advance prompt state without selecting a token or consuming a sampling draw.
  [[nodiscard]] Status prefill_only(std::span<const uint32_t> tokens, size_t following);
  // False leaves both sequences untouched for independent scheduling.
  [[nodiscard]] Result<bool> prefill_pair(Qwen4Ze& peer,std::span<const uint32_t>,std::span<const uint32_t>);
  [[nodiscard]] Result<bool> prefill_layers(std::span<const uint32_t>,size_t following,
                                            const std::function<void()>& yield);
  static constexpr size_t prefill_piece=Qwen4ZePrefill::widths.front();  // tokens a call best brings
  // How many of the next `count` prompt tokens one call should bring: two pieces when they can share expert reads.
  size_t prompt_piece(size_t count) const {
    return count>=adjacent_width && !adjacent_refused_ && pairs_chunks()?adjacent_width:std::min(count,prefill_piece);
  }
  [[nodiscard]] Status forward(uint32_t token) { return prefill_impl({&token,1},0,true,true); }
  [[nodiscard]] Result<int32_t> selected() const;
  [[nodiscard]] Status set_sampling(double temperature, double top_p, uint64_t seed, PenaltyParams penalties={});
  [[nodiscard]] Status install_synthetic(std::span<const double>,uint64_t seed);
  [[nodiscard]] Status set_filters(const SamplingFilters&,const Tokenizer*);
  std::span<const TokenProbability> probabilities(uint32_t row) const {
    return grammar_?grammar_->probabilities(row):std::span<const TokenProbability>{};
  }
  [[nodiscard]] Status set_grammar(const ByteGrammar*, const Tokenizer*);
  [[nodiscard]] Status force_token(std::optional<uint32_t>,const Tokenizer*);
  void constraint_selection(bool on) { grammar_select_ = on; }
  // Copies of device memory, for checking: the last logits, and with `trace` the
  // residual after `layer` of the last token. Valid until the next call.
  // While enabled, each submission's GPU time per dispatch name is summed into profile().
  void enable_profile(bool on) { profiling_=on; }
  void observe_prefill(Qwen4ZePrefill::Observer observer) { prefill_observer_=std::move(observer); }
  void set_batched(bool on) { options_.batched=on; }
  const ZeProfile& profile() const { return profile_; }
  void clear_profile() { profile_.clear(); }
  [[nodiscard]] Result<std::span<const float>> logits();
  [[nodiscard]] Result<std::span<const float>> residual(uint32_t layer) const;
  // With options.draft: the MTP block on `token` and the residual the last forward() left, its greedy guess at
  // the token after it. Draft i pairs token i with the residual after position i - 1, so it runs between
  // forward(token i - 1) and forward(token i); each call is the block's next position (its own KV cache).
  [[nodiscard]] Status draft(uint32_t token);
  [[nodiscard]] Result<int32_t> draft_token() const;
  [[nodiscard]] Result<std::span<const float>> draft_logits();
  // With options.draft: one speculative step from `pending`, the selected token. The MTP block drafts up to
  // options.drafts tokens after it, one trunk pass (Qwen4ZeVerify) checks them all, and the sequence advances
  // past `pending` and the drafts before the first wrong one. Returns the tokens now known: the accepted
  // drafts and the token after them; the last is the new selected() token, not yet in the sequence.
  [[nodiscard]] Result<std::vector<uint32_t>> speculate(uint32_t pending,uint32_t maximum=UINT32_MAX);
  // Checkpoints of the sequence in host memory (checkpoints.hpp), from which a later prompt that starts with its
  // tokens goes on: the recurrent state cannot step back. checkpoint() keeps the sequence as it stands (`end`: a
  // later, longer one of it replaces this one); one that memory cannot take is left out. restore_checkpoint()
  // returns to the longest whose tokens are a proper prefix of `input` and more than `beyond`, and gives their
  // number (0: none, the sequence untouched).
  [[nodiscard]] Status checkpoint(bool end=false,CheckpointRetention retention={});
  [[nodiscard]] Status flush_disk_cache();
  // After a reply: queues the sequence's newest checkpoint for the disk cache. Never waits for a write.
  [[nodiscard]] Status write_through();
  // Host memory checkpoints leave free for everything else: the oldest go, or none is kept, rather than take it.
  void set_checkpoint_reserve(uint64_t bytes) { reserve_=bytes; }
  // Siblings receive this registry only after their shared layout is verified.
  const void* prefill_group() const {
    return pool_ && !options_.draft && !options_.disk_cache && options_.checkpoints.bytes &&
           options_.checkpoints.count ? registry_.get() : nullptr;
  }
  size_t shared_checkpoint(SharedCheckpointProbe& view) const;
  [[nodiscard]] Result<std::optional<GrowthTrace>> predict_growth(std::span<const uint32_t>,size_t drafts) const;
  void bind_growth(GrowthGuard* guard) {
    if (pool_) pool_->bind_growth(pool_slot_,guard);
    weights_->growth_guard_=guard;
  }
  bool reclaim_growth() { return pool_ && pool_->evict(true); }
  [[nodiscard]] Result<size_t> trim_idle() {
    if (!weights_->paged_state() || options_.draft || dflash_ || options_.ngram || vision_ || failed_) return 0;
    return weights_->trim_idle(tokens_.size());
  }
  void observe_growth(GrowthTrace* trace) {
    if (!trace && weights_->growth_trace_ && weights_->growth_guard_)
      weights_->growth_trace_->unused=weights_->growth_guard_->remaining();
    weights_->growth_trace_=trace;
  }
  [[nodiscard]] std::optional<size_t> local_checkpoint(std::span<const uint32_t> input) const;
  [[nodiscard]] Result<size_t> restore_checkpoint(std::span<const uint32_t> input, size_t beyond=0,
                                                  const RestoreSelector& choose={});
  size_t checkpoint_count() const { return checkpoints_.entries().size()+size_t(visual_backup_.end!=0); }
  size_t checkpoint_bytes() const { return checkpoints_.bytes()+visual_backup_.bytes; }
  [[nodiscard]] std::optional<size_t> pooled_checkpoint_bytes() const;
  // The prompt cache: save_state writes the checkpoints and the sequence as it stands to `path`. load_state adds
  // the file's checkpoints, when this model and these options wrote it, and restores as restore_checkpoint does
  // from nothing.
  [[nodiscard]] Status save_state(const std::string& path);
  [[nodiscard]] Result<size_t> load_state(const std::string& path, std::span<const uint32_t> input);
  // With options.taps: position `position`'s taps, taps().size() * hidden floats (the ring keeps the last qwen4_tap_rows positions).
  [[nodiscard]] Status read_taps(uint32_t position, std::vector<float>& out) const;
  // With options.dflash2: the drafter's path after `pending` (the selected token, not yet in the sequence) at the
  // sequence's next position, block - 1 ids and each one's confidence; for checking against Dflash2Reference.
  [[nodiscard]] Status dflash_path(uint32_t pending, std::vector<uint32_t>& ids, std::vector<float>& confidence);
  // With options.ngram: the tokens that followed the latest earlier repeat of the last options.ngram tokens (with `pending`), at most `limit`, and the repeat's length; empty when none.
  [[nodiscard]] Result<std::vector<uint32_t>> ngram_draft(uint32_t pending, uint32_t limit, uint32_t& matched);
  uint32_t drafted() const { return drafts_; }    // drafts verified since creation
  uint32_t accepted() const { return hits_; }     // of them, accepted
  [[nodiscard]] std::optional<float> mtp_threshold() const {
    if (draft_block_ && options_.adaptive) return threshold_.value();
    return {};
  }
  // The same by position in the draft (0 the first draft): how many verified, and how many of those accepted.
  const std::array<uint32_t,7>& drafted_at() const { return drafts_at_; }
  const std::array<uint32_t,7>& accepted_at() const { return hits_at_; }
  // With ZERO_ZE_ROUTES=1: the routes of the last speculative step's verify (verify.hpp, route_log), by layer; empty otherwise.
  struct RouteLog {
    std::span<const uint32_t> words;  // [layer][token][2 * used]: expert ids, then their weights
    uint32_t width=0, layers=0, used=0;
    size_t gate_up_bytes=0, down_bytes=0;  // of one expert: gate and up together, and down
  };
  [[nodiscard]] RouteLog route_log() const;

 private:
  friend struct CacheInspection;
  friend struct CheckpointRestoreTest;
  friend struct VisionHandoffProbe;
  // Expert placement changes weight lookup, not the projection arithmetic.
  // Verification borrows the eight-row graph's kernels and scratch in both modes.
  Qwen4ZePrefill* packed_trunk() const {
    return options_.nvfp4_kv && options_.batched && layers_==c_.layers && !chunks_.empty() ? chunks_.back().get() : nullptr;
  }
  struct Layer;
  Qwen4Ze(const GgufFile&, const Qwen4Engram&, Qwen4Config, const Qwen4ZeOptions&);
  [[nodiscard]] Status initialize(const std::string& directory);
  void initialize_group();
  void invalidate_joint();
  void bind_prefix(std::shared_ptr<Segment>);
  [[nodiscard]] Status ensure_private_layout();
  [[nodiscard]] Status release_abandoned(size_t end);
  bool can_share_kv() const;
  bool shareable_length(size_t count) const;
  [[nodiscard]] Result<std::shared_ptr<Segment>> retain_prefix(const Checkpoint&) const;
  [[nodiscard]] Status publish_prefix(Checkpoint&);
  [[nodiscard]] Status host_snapshots(std::vector<std::shared_ptr<const Checkpoint>>&) const;
  struct Proposal { std::vector<uint32_t> tokens;std::vector<float> chances;bool dflash=false; };
  [[nodiscard]] Result<Proposal> propose(uint32_t pending,uint32_t maximum);
  [[nodiscard]] Result<Proposal> read_proposal(uint32_t pending,uint32_t cap);
  [[nodiscard]] static Result<std::vector<Proposal>> propose_joint(std::span<const BatchStep>);
  [[nodiscard]] Status record_pair(ZeBatch&,std::deque<ZeGate>&,Qwen4Ze&,uint32_t,uint32_t);
  void prepare_draft(uint32_t token,uint32_t drafts);
  struct Group;
  [[nodiscard]] Status record_layer(ZeBatch&, uint32_t layer);
  [[nodiscard]] Status record_logits(ZeBatch&);
  [[nodiscard]] Result<Qwen4Penalties*> penalty_history(uint32_t rows);
  [[nodiscard]] Status select_logits();
  [[nodiscard]] Status select_constrained();
  // Blocks sparse attention keeps, and the most the caches hold.
  uint32_t qsa_blocks() const { return c_.indexer_top_k/c_.pool; }
  uint32_t qsa_stride() const { return std::max(1u,positions_/c_.pool); }
  // The indexer of the attention layer at `prefix`: its weights, its caches (made here) and the shared scratch;
  // behind the decode gates with `gated`.
  [[nodiscard]] Result<Qwen4ZeAttn::Qsa> indexer(const std::string& prefix, bool gated);
  // How the state buffer `name` splits by position, and a hash of what a saved sequence depends on.
  StateRows state_rows(const std::string& name, size_t size) const noexcept;
  [[nodiscard]] Result<uint64_t> state_identity() const;
  uint64_t source_identity_=0;
  // The sequence as a checkpoint, its rows shared with those taken or restored before, and back.
  [[nodiscard]] Result<std::shared_ptr<const Checkpoint>> capture(bool end,CheckpointRetention retention={});
  // The buffers kept entire: the recurrent ones and, with the MTP block, its residual.
  std::vector<std::pair<const void*,size_t>> whole_buffers() const;
  // Once the buffers exist: checkpoints_ takes its bytes from host allocations.
  void keep_checkpoints_in_host_memory();
  void join_checkpoint_pool(std::shared_ptr<CheckpointPool> pool);
  [[nodiscard]] Status keep_checkpoint(std::shared_ptr<const Checkpoint> entry);
  // Drops the copies in memory of what was removed from the disk caches.
  void forget_removed();
  WriteThrough write_through_;
  uint64_t removed_seen_=0,removed_starts_seen_=0;
  // KV rows stay in the state until something would overwrite them. rewind() is that moment for the positions from
  // `position` on: it copies out what checkpoints still share there and takes those segments off live_.
  [[nodiscard]] Status rewind(size_t position);
  [[nodiscard]] Status fetch_rows(Segment&) const;
  [[nodiscard]] Status materialize(const Checkpoint&) const;
  // The checkpoint as a file stream: host buffers as they are, live and device-prefix rows copied 16 MiB at a time.
  [[nodiscard]] Result<StreamCheckpoint> anchor_stream(const Checkpoint&) const;
  void clear_sequence_metadata();
  [[nodiscard]] Status apply(const Checkpoint&,size_t* copied=nullptr,size_t* device_bytes=nullptr);
  bool fits_state(const Checkpoint&) const noexcept;
  [[nodiscard]] Status initialize_draft(const std::string& directory);
  [[nodiscard]] Status initialize_dflash2(const std::string& directory);
  [[nodiscard]] Status initialize_ngram(const std::string& directory);
  // With options.ngram: the step when the sequence repeats its last tokens; nullopt when it does not (the model drafter or a plain step follows).
  [[nodiscard]] Result<std::optional<std::vector<uint32_t>>> speculate_ngram(uint32_t pending, size_t position,uint32_t maximum);
  // Verifies row_tokens (the pending token and its drafts) in one trunk pass and returns the tokens now known.
  [[nodiscard]] Result<std::vector<uint32_t>> verify_drafts(const std::vector<uint32_t>& row_tokens, size_t position,
                                                           const std::vector<float>& chances);
  [[nodiscard]] Result<std::vector<uint32_t>> speculate_dflash(uint32_t pending,uint32_t maximum);
  // The host-visible buffers of one draft: its token id, its step (position, token count, epsilon, RoPE base)
  // and the greedy choice (state word 0), which a chained draft after it reads as its id.
  struct DraftIo {
    const ZeBuffer *ids, *step, *state;
  };
  // The MTP block; with `head`, its head mixer, the output matrix and the greedy draft after it. Its input is
  // the trunk's residual (s_->residual), or with `chained` the block's own output of the last draft.
  [[nodiscard]] Status record_draft(ZeBatch&, bool head, bool chained, const DraftIo&,bool defer_screen=false);
  // Runs `drafts` block positions from the next one: the first on `token` and the residual in s_->residual.
  [[nodiscard]] Status run_block(ZeBatch&, uint32_t token, uint32_t drafts=1);
  // With options.draft, before the trunk takes `token` at `position`: the block without its head on it and the
  // residual in s_->residual (after position - 1), so the block's cache covers every position. Skipped for a
  // position the block has seen (draft() ran there).
  [[nodiscard]] Status follow(uint32_t token, size_t position);
  // Moves the MTP block past the accepted drafts of a verify pass, whose rows start at `first`, and keeps the residual after the last one.
  [[nodiscard]] Status follow_accepted(std::span<const uint32_t> accepted, const Qwen4ZeVerify& verify, uint32_t first);
  [[nodiscard]] Result<ZeBatch*> batch(uint32_t capacity);
  [[nodiscard]] Status prefill_impl(std::span<const uint32_t>,size_t following,bool select_last,bool decode=false,
                                    const std::function<void()>& yield={});
  [[nodiscard]] Status exact_prefix(std::span<const uint32_t>,bool select_last=false);
  // Puts the delta-net tokens still owed by a speculative round or by one-token decoding into the state
  // (gdn_pending.hpp), before anything but those two reads it.
  [[nodiscard]] Status settle();
  [[nodiscard]] Status step(uint32_t token, bool last, bool decode=false);
  [[nodiscard]] Status chunk(Qwen4ZePrefill&,std::span<const uint32_t> tokens,
                             const std::function<void()>& yield={},bool decode=false);
  // Copies a chunk's last residual into the one-token path's, for the head.
  [[nodiscard]] Status adopt(const void* last);
  [[nodiscard]] Status adopt(const Qwen4ZePrefill& graph) { return adopt(graph.residual(graph.live()-1)); }
  // Runs the head on the residual: greedy or sampled token selection.
  [[nodiscard]] Status select();
  // The next uniform draw of the sampling sequence.
  double draw();
  [[nodiscard]] Status submit(ZeBatch&);
  // With profiling: adds the batch's dispatch times, under its dispatch names after `prefix`.
  [[nodiscard]] Status collect(const ZeBatch&, const std::string& prefix={});
  [[nodiscard]] Status read(const ZeBuffer& device, std::vector<float>& out);
  [[nodiscard]] Status keep_residual(uint32_t layer);

  const GgufFile& file_;
  const Qwen4Engram& engram_;
  Qwen4Config c_;
  Qwen4ZeOptions options_;
  std::shared_ptr<ExpertFile> expert_file_;
  uint32_t positions_=0, layers_=0;
  std::shared_ptr<ZeContext> context_;
  std::optional<ZeBuffer> synthetic_;
  std::shared_ptr<Qwen4ZeWeights> weights_;
  // Shared MTP tables and recorded commands must be released before the Level Zero context.
  std::shared_ptr<Group> group_;
  static constexpr size_t expert_stride=256;  // max(256 experts, 8 rows * 16 choices * 2 words)
  std::shared_ptr<ExpertActivity> activity_;
  ZeBuffer expert_host_;
  [[nodiscard]] Status prepare_experts();
  [[nodiscard]] Status collect_experts(uint32_t rows,uint32_t prompt_mask);
  [[nodiscard]] Status collect_prompt(const Qwen4ZePrefill& graph);
  PenaltyParams penalties_;
  std::unique_ptr<Qwen4Penalties> penalty_state_;
  std::optional<ZeBatch> penalty_batch_;
  bool penalized_=false;
  std::optional<Qwen4ZeHc> hc_;
  std::optional<Qwen4ZeGdn> gdn_;
  GdnPending* gdn_lazy_=nullptr;  // owned by weights_; set when the trunk's delta nets are gdn_decode
  std::optional<Qwen4ZeAttn> attn_;
  std::optional<Qwen4ZeMoe> moe_;
  std::optional<Qwen4ZePle> ple_;
  std::optional<Qwen4ZeHead> head_;
  std::optional<Qwen4ZeTaps> taps_;                  // with options.taps
  std::optional<Qwen4ZeKernel> sample_,sample_mass_,sample_pick_;
  std::optional<Qwen4ZeKernel> mtp_join_, dense_q5k_;   // with options.draft
  Dflash2Width width_;                                 // with options.dflash2 and adaptive: the verify width (dflash2_width.hpp)
  std::optional<Dflash2ZeDraft> dflash_;               // with options.dflash2
  // With options.ngram: ngram_draft over the sequence (shared USM: the host writes the tokens, reads the draft).
  std::optional<Qwen4ZeKernel> ngram_kernel_;
  std::optional<ZeBatch> ngram_batch_;
  std::optional<ZeBuffer> ngram_history_, ngram_out_, ngram_params_;
  std::optional<Qwen4ZeScreen> screen_;                // with options.draft and options.screen
  std::vector<std::unique_ptr<Qwen4ZePrefill>> chunks_;  // widest first; empty when no prompt can fill one
  // Exact remainders and combined batches vary independently. Fixed power-of-two
  // graphs stay in chunks_ and never displace these dynamically recorded widths.
  PromptGraphs<Qwen4ZeVerify,3> prefixes_;
  PromptGraphs<Qwen4ZePrefill,3> combined_;
  std::unique_ptr<Qwen4ZePrefill> adjacent_;
  bool adjacent_refused_=false;  // memory was short; callers bring single pieces until the next reset
  bool pairs_chunks() const;
  PromptGraphs<Qwen4ZePrefill,4> split_chunks_;
  std::shared_ptr<Segment> bound_prefix_;
  VisionBuffers vision_inputs_;
  bool vision_=false;
  std::shared_ptr<CheckpointPool> pool_;
  size_t pool_slot_=0;
  std::optional<CheckpointBudget::Reservation> visual_charge_;
  struct VisualBackup {
    std::vector<HostBytes> buffers;
    size_t end=0,bytes=0;
  } visual_backup_;
  PromptGraphs<Qwen4ZePrefill,3> vision_graphs_;
  void clear_vision_graphs();
  [[nodiscard]] Status set_vision_rows(const VisionPrompt&,const ZeBuffer& rows,const ZeContext& owner);
  [[nodiscard]] Status set_vision_impl(const VisionPrompt&,const ZeBuffer* rows,const ZeContext* owner);
  [[nodiscard]] Status vision_prefill(std::span<const uint32_t>,bool select_last,bool decode);
  std::deque<ZeBatch> trunk_;
  std::optional<ZeBatch> tail_;
  std::optional<ZeBatch> sample_nucleus_,sample_categorical_;
  std::optional<ZeBatch> draft_;              // the MTP block and its head, with options.draft
  std::optional<ZeBatch> draft_block_;        // one MTP cache update (follow or accepted draft)
  std::unique_ptr<Qwen4ZeMtpCache> draft_cache_;
  // By count, from two accepted drafts on: one MTP cache update for all of them. Made when first needed.
  struct Follow { ZeBuffer ids, step, residuals; std::array<std::optional<ZeBatch>,Qwen4ZeVerify::max_width> batches; };
  std::optional<Follow> follow_;
  std::vector<std::unique_ptr<Qwen4ZeMtpPrefill>> draft_prefill_; // same order as chunks_
  PromptGraphs<Qwen4ZeMtpPrefill,3> vision_follow_;
  // By count - 2: 2 .. options.drafts chained drafts in one submission, each drafting on the one before's
  // output and choice without the host in between. Each draft past the first runs behind a gate the draft
  // before opens or clears (draft_gate_).
  std::vector<ZeBatch> draft_chains_;
  std::optional<Qwen4ZeDraftGate> draft_gate_;
  std::deque<ZeGate> chain_gates_;
  Qwen4DraftThreshold threshold_;
  // Verify trunks by width - 2: the selected token and 1 .. options.drafts drafts.
  std::unique_ptr<Qwen4ZeGrammar> grammar_;
  [[nodiscard]] Status prepare_grammar(const Tokenizer*);
  std::optional<ZeGate> grammar_sample_gate_;
  std::array<std::optional<ZeBatch>,Qwen4ZeGrammar::variants> grammar_batches_;
  std::string kernel_directory_;
  bool grammar_select_ = false;
  std::vector<std::unique_ptr<Qwen4ZeVerify>> verify_;
  std::unique_ptr<Qwen4ZePrefill> vision_trunk_;
  PromptGraphs<Qwen4ZeVerify,3> vision_verify_;
  [[nodiscard]] Result<Qwen4ZeVerify*> vision_verifier(uint32_t width);
  const Qwen4ZeVerify* last_verify_=nullptr;
  uint32_t drafts_=0, hits_=0;
  std::array<uint32_t,7> drafts_at_{}, hits_at_{};
  std::optional<ZeGate> decode_head_gate_;
  std::optional<ZeGate> dense_gate_, sparse_gate_;  // decode attention, see qwen4_qsa_open
  // Written or read by the host each token.
  ZeBuffer ids_, step_, rows_, state_, params_, token_;
  std::unique_ptr<Qwen4EngramReader> engram_reader_;  // drains before rows_ is destroyed
  ZeBuffer draft_ids_, draft_step_, draft_state_;
  std::vector<ZeBuffer> chain_steps_, chain_states_;  // drafts after the first: step and choice per draft
  uint32_t draft_position_=0;
  bool drafted_=false, speculated_=false;  // speculated_: the selection came from the verify trunk
  struct Shared;
  std::shared_ptr<Shared> s_;                   // activation buffers every layer reuses
  std::vector<uint32_t> tokens_;
  CheckpointStore checkpoints_;
  struct HostSpare { std::mutex mutex; ZeBuffer block; bool enabled=true; };
  std::shared_ptr<HostSpare> spare_=std::make_shared<HostSpare>();
  mutable ZeCopyBatch checkpoint_copies_;
  bool device_kv_copy_=false;
  KvCopyOwner kv_source_;
  uint64_t checkpoint_layout_=0;
  std::shared_ptr<CheckpointRegistry> registry_=std::make_shared<CheckpointRegistry>();
  uint64_t reserve_=minimum_sequence_free_bytes;
  uint64_t checkpoint_reserve() const {
    if (pool_) return reserve_+pool_->protected_bytes();
    const auto* guard=weights_?weights_->growth_guard_:nullptr;
    return reserve_+(guard?guard->protected_bytes():0);
  }
  std::vector<std::shared_ptr<Segment>> live_;  // the state's rows from position 0, as checkpoints share them
  std::vector<float> logits_;
  std::vector<float> draft_logits_;
  std::vector<std::vector<float>> residuals_;   // with trace
  ZeBuffer staging_;
  std::mt19937_64 rng_, draft_rng_;   // the sampling sequence; the sampled drafter's draws
  // Draws speculate() took for rows past a rejected draft, in order: the next tokens sampled use them, so
  // every token takes the draw it would take one at a time.
  std::deque<double> pending_draws_;
  double temperature_=0, top_p_=1;
  bool failed_=false, selected_=false, sampled_=false, profiling_=false;
  ZeProfile profile_;
  Qwen4ZePrefill::Observer prefill_observer_;
};
}
