#pragma once
#include "runner/growth_trace.hpp"
#include "runner/growth_guard.hpp"
// Qwen4 tensors in Level Zero device memory, repacked once at load into the
// layouts the kernels read. Owns every buffer it returns: views into one arena of 2 MiB-paged
// device memory (see ze_arena.hpp).
#include "format/gguf.hpp"
#include "runner/expert_cache.hpp"
#include "format/read_ahead.hpp"
#include "ze/arena.hpp"
#include "ze/copier.hpp"
#include "ze/paged.hpp"
#include "runner/state_rows.hpp"
#include "runner/kv_prefix.hpp"

#include <cstdint>
#include <deque>
#include <functional>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <unordered_map>
#include <utility>
#include <vector>

namespace zero {
class GdnPending;
struct Qwen4ZeQ8 { const ZeBuffer *words=nullptr, *scales=nullptr; };
class Qwen4ZeWeights {
 public:
  // `staging` is the size of each of the two upload slots.
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeWeights>> create(ZeContext&, const GgufFile&,
                                                                      size_t staging = size_t(64) << 20);
  // Children borrow immutable tensors and the serialized expert cache. State and activations remain private.
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeWeights>> sequence(std::shared_ptr<const Qwen4ZeWeights>);
  struct StateWrite { Qwen4ZeWeights* weights; size_t begin,end; };
  [[nodiscard]] static Status prepare_writes(std::span<const StateWrite>);
  [[nodiscard]] Result<GrowthTrace> predict_growth(size_t prompt,size_t shared,size_t drafts) const;
  [[nodiscard]] Result<size_t> trim_idle(size_t end);
  // Returns the pages above position `end` (and above an active claim's horizon); keeps the first mapping.
  [[nodiscard]] Result<size_t> release_tail(size_t end);
  [[nodiscard]] Status prepare_write(size_t begin,size_t end) {
    const StateWrite write{this,begin,end};
    return prepare_writes({&write,1});
  }
  const std::shared_ptr<const KvPrefix>& prefix() const { return prefix_; }
  [[nodiscard]] Result<KvBinding> bind_prefix(ZeBatch& batch,const std::string& layer,
      const ZeBuffer& k,const ZeBuffer& v,uint32_t heads) const {
    if (!prefix_ || !kv_kernels_) return failure("missing shared KV binding");
    return kv_kernels_->bind(batch,prefix_,layer,k,v,heads,prefix_rows_);
  }
  bool paged_state() const { return positions_!=0; }
  Qwen4ZeWeights(const Qwen4ZeWeights&) = delete;  // the graphs hold pointers into it (no moves either)
  Qwen4ZeWeights& operator=(const Qwen4ZeWeights&) = delete;
  // Uploads return with their last copy still running: the buffers hold their bytes once this has returned, so
  // call it before any dispatch or read of them.
  [[nodiscard]] Status finish();
  // The tensor's bytes as stored (FP32, BF16).
  [[nodiscard]] Result<const ZeBuffer*> plain(const std::string& name, GgufType, size_t rows, size_t width);
  // One immutable layout for all router kernels. Omit only a completely zero low word plane.
  [[nodiscard]] Result<const ZeBuffer*> router(const std::string& name, size_t rows, size_t width);
  // Expert down uses groups of eight Q4_K rows. Gate and up share the 32-row IQ4_XS layout.
  [[nodiscard]] Result<const ZeBuffer*> grouped(const std::string& name, GgufType, size_t rows, size_t width);
  // The delta net's Q5_K projection as qwen4_ze_interleave_q5k gives it. No other kernel reads this order.
  [[nodiscard]] Result<const ZeBuffer*> interleaved(const std::string& name, size_t rows, size_t width);
  // Q4_K, Q5_K, Q6_K or IQ4_XS blocks as qwen4_ze_pack gives them.
  [[nodiscard]] Result<const ZeBuffer*> packed(const std::string& name, GgufType, size_t rows, size_t width);
  // Q8_0 split into words and scales, the words of eight rows interleaved (pack_q8_interleaved): the matrices
  // hc_down_* reads.
  [[nodiscard]] Result<Qwen4ZeQ8> q8(const std::string& name, size_t rows, size_t width);
  // The same split in tiles of eight rows (pack_q8_tiles): every other Q8_0 matrix.
  [[nodiscard]] Result<Qwen4ZeQ8> q8_tiled(const std::string& name, size_t rows, size_t width);
  // An FP16 tensor widened to FP32.
  [[nodiscard]] Result<const ZeBuffer*> widened(const std::string& name, size_t rows, size_t width);
  // Sequence state shared by the graphs; cache() finds one made earlier.
  [[nodiscard]] Result<const ZeBuffer*> state(const std::string& name, size_t bytes);
  [[nodiscard]] Result<const ZeBuffer*> cache(const std::string& name) const;
  // Every buffer state() made, in creation order: what a saved sequence consists of.
  const std::vector<std::pair<std::string,const ZeBuffer*>>& states() const noexcept { return states_; }
  // A zeroed device buffer for sequence state or activations.
  [[nodiscard]] Result<const ZeBuffer*> zeros(size_t bytes);
  [[nodiscard]] Result<const ZeBuffer*> prefill_buffer(const std::string& name,size_t bytes);
  // The delta-net updates accepted but not yet in the state, made with the first verify graph (gdn_pending.hpp).
  [[nodiscard]] Result<GdnPending*> pending_gdn(const std::string& directory,const Qwen4Config&);
  GdnPending* pending_gdn() const { return pending_gdn_.get(); }
  // Whether the delta-net state in memory lacks accepted tokens: nothing but a verify pass may read it then.
  bool gdn_owed() const;
  ExpertCache* experts() const { return inherited_ ? inherited_->experts() : experts_.get(); }
  [[nodiscard]] Result<ExpertPlanes> expert_planes(const Qwen4Config&,uint32_t layer,bool scalar);
  size_t device_bytes() const noexcept;
  bool captures_experts() const { return !expert_layers_.empty(); }
  const ZeBuffer& expert_buffer(size_t layer,const ZeBuffer& scratch) const {
    return layer<expert_layers_.size()?expert_layers_[layer]:scratch;
  }
  // The tensor's bytes in the GGUF, for packers that read it on the CPU. They stay until the next call here or
  // the second read_ahead() after this one.
  [[nodiscard]] Result<std::span<const uint8_t>> source(const std::string& name, GgufType, size_t rows,
                                                        size_t width);
  // Starts reading the tensors named prefix* in the background, for the calls that follow.
  [[nodiscard]] Status read_ahead(const std::string& prefix);

 private:
  friend struct CacheInspection;
  friend struct KvGrowthTest;
  friend class KvGrowth;
  friend class Qwen4Ze;
  [[nodiscard]] Status prepare_restore(size_t end,size_t boundary);
  void page_state(size_t positions,size_t blocks,size_t pool) { positions_=positions;blocks_=blocks;pool_=pool; }
  Qwen4ZeWeights(ZeContext&, const GgufFile&, size_t staging, ZeArena&& arena, ZeArena&& weights);
  // Writes bytes [at, at+out.size()) of a tensor's device layout into `out`; both are multiples of the
  // upload's unit. Called from several threads, on ranges apart.
  using Fill = std::function<Status(size_t at, std::span<uint8_t> out)>;
  [[nodiscard]] Result<const ZeBuffer*> upload(size_t bytes, size_t unit, const Fill&);
  [[nodiscard]] Result<const ZeBuffer*> copied(std::span<const uint8_t>);  // upload, as stored
  ZeContext& context_;
  ZeBuffer expert_device_;
  std::vector<ZeBuffer> expert_layers_;
  std::unique_ptr<ExpertCache> experts_;
  ZeArena arena_;    // zero-filled: state and activations
  ZeArena weights_;  // not filled: every weight buffer is written whole
  const GgufFile& file_;
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::deque<ZeBuffer> buffers_;  // views into the arenas, so declared after them: destroyed first
  std::unordered_map<std::string,const ZeBuffer*> named_;
  std::unordered_map<std::string,const ZeBuffer*> prefill_owners_;
  std::vector<std::pair<std::string,const ZeBuffer*>> states_;
  size_t staging_;
  ZeCopier copier_;  // made at the first upload; after the buffers, so copies end before their targets go
  std::optional<ReadAhead> reader_;  // made at the first read, freed by finish()
  [[nodiscard]] Status open_reader();
  size_t total_=0;
  std::shared_ptr<const Qwen4ZeWeights> inherited_;
  std::optional<KvKernels> kv_kernels_;
  std::shared_ptr<const KvPrefix> prefix_;
  uint32_t prefix_rows_=0;
  [[nodiscard]] Result<size_t> growth_bytes(size_t end,size_t boundary) const;
  [[nodiscard]] Status protect_growth(size_t end,size_t boundary);
  GrowthGuard* growth_guard_=nullptr;
  GrowthTrace* growth_trace_=nullptr;
  struct Paged { StateRows rows; std::unique_ptr<ZePagedMemory> memory; bool attention=false; };
  std::vector<Paged> paged_;
  std::shared_ptr<GdnPending> pending_gdn_;  // shared for its deleter: the type is incomplete here
  size_t positions_=0,blocks_=1,pool_=1;
};
}
