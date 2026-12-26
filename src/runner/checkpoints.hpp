#pragma once
// Each checkpoint holds a full recurrent snapshot. Append-only KV rows
// can share host segments or a single immutable device prefix.
#include "core/status.hpp"
#include "runner/restore_selector.hpp"
#include "runner/checkpoint_metrics.hpp"
#include "runner/checkpoint_retention.hpp"

#include <functional>
#include <memory>
#include <mutex>
#include <span>
#include <string>
#include <vector>

namespace zero {
// Where checkpoint bytes come from; empty: the heap. The GPU runner gives memory the GPU copies to and from directly.
using HostAlloc=std::function<Result<std::shared_ptr<uint8_t>>(size_t)>;

// Bytes in host memory, or a slice of an allocation they keep alive. Made without exceptions: a checkpoint that
// cannot be allocated is left out.
class HostBytes {
 public:
  [[nodiscard]] static Result<HostBytes> create(size_t size, const HostAlloc& alloc={});
  [[nodiscard]] Result<HostBytes> slice(size_t offset, size_t size) const;
  uint8_t* data() const { return data_.get(); }
  size_t size() const { return size_; }
  size_t backing_size() const { return backing_size_; }
  std::span<uint8_t> span() const { return {data_.get(), size_}; }
  // Aliased slices of a host block share one owner, even at different offsets.
  std::weak_ptr<const uint8_t> backing_owner() const { return data_; }
 private:
  std::shared_ptr<uint8_t> data_;
  size_t size_=0,backing_size_=0;
};
// Buffers of these sizes, back to back in one allocation.
[[nodiscard]] Result<std::vector<HostBytes>> host_block(std::span<const size_t> sizes, const HostAlloc& alloc);

// Rows are copied out only before something would overwrite them: until then `rows` is empty, the GPU state holds
// them, and `pending` is their size.
class KvPrefix;
struct Segment {
  uint32_t from=0, to=0;
  std::vector<HostBytes> rows;
  size_t pending=0;
  // For a published fork, attention slots in rows are empty. All other state is host-backed.
  std::shared_ptr<const KvPrefix> device;
  size_t device_bytes=0;
  size_t bytes() const;
};

struct KvCopySource;
struct Checkpoint {
  std::vector<uint32_t> tokens;
  std::vector<std::shared_ptr<Segment>> segments;  // ascending; the last ends at tokens.size()
  std::vector<HostBytes> whole;                          // the buffers kept entire
  uint32_t draft_position=0;                             // of the MTP block
  bool end=false;  // the sequence as a prompt or a save left it: a longer one of the same sequence replaces it
  CheckpointRetention retention;
  std::weak_ptr<KvCopySource> device_rows;  // Optional runtime hint, never serialized.
  size_t bytes() const;  // whole and every segment, shared or not
  size_t held_bytes() const;  // without the rows that are still only in the GPU state
  bool materialized() const;
};

class CheckpointPrefixIndex;

// Sibling runs are serialized, but admission can inspect published tokens
// during a run. Only slot stores retain snapshots between requests.
class CheckpointRegistry {
 public:
  using Entry=std::shared_ptr<const Checkpoint>;
  // Optional lookup accelerator for one compatible layout. Admission still pins linear readers.
  void index_layout(uint64_t identity);
  void remember(uint64_t identity,const Entry& entry);
  [[nodiscard]] Entry find(uint64_t identity,std::span<const uint32_t> input,size_t beyond) const;
  size_t probe(uint64_t identity,SharedCheckpointProbe& view) const;
 private:
  Entry lookup(uint64_t identity,std::span<const uint32_t> input,size_t beyond,SharedCheckpointProbe* view) const;
  mutable std::mutex mutex_;
  struct Publication {
    uint64_t identity;
    uint32_t first;
    std::weak_ptr<const Checkpoint> checkpoint;
  };
  std::vector<Publication> entries_;
  std::shared_ptr<CheckpointPrefixIndex> index_;
  uint64_t indexed_layout_=0;
};

struct CheckpointLimits {
  size_t count=32;
  size_t bytes=size_t(2048)<<20;  // 0: none are kept
};

// An anchor is kept (protected, written once) only when free host memory covers its bytes and the reserve;
// otherwise it is taken as an ordinary checkpoint. Unknown free memory (0) counts as pressure.
[[nodiscard]] bool anchor_fits(uint64_t bytes, uint64_t free, uint64_t reserve);

class CheckpointStore {
 public:
  explicit CheckpointStore(CheckpointLimits limits={}, HostAlloc memory={},std::shared_ptr<CheckpointMetrics> metrics={})
      : limits_(limits), memory_(std::move(memory)),metrics_(std::move(metrics)) {}
  const HostAlloc& memory() const { return memory_; }
  // Keeps it in place of one with the same tokens (and, for an `end` one, of the shorter `end` ones it extends);
  // the least recently used go until the limits hold. One that alone exceeds them is not kept.
  void add(std::shared_ptr<const Checkpoint>);
  // The longest checkpoint whose tokens are a proper prefix of `input` and more than `beyond`; nullptr for none.
  // Every one on the input's path counts as used, the longest last.
  [[nodiscard]] std::shared_ptr<const Checkpoint> find(std::span<const uint32_t> input, size_t beyond=0, size_t* touched=nullptr);
  // Frees every checkpoint the predicate picks.
  void forget(const std::function<bool(const Checkpoint&)>&);
  // Frees the least recently used one; false when there is none.
  bool evict();
  // Before this segment's rows are copied out: evicts until they fit. False, evicting nothing that could not help,
  // if no kept checkpoint shares them or one that does could never hold them within the limit.
  [[nodiscard]] bool make_room(const Segment&);
  // Frees every checkpoint that shares these rows.
  void drop(const Segment*);
  const std::vector<std::shared_ptr<const Checkpoint>>& entries() const { return entries_; }  // least recently used first
  size_t bytes() const;  // host memory held: a shared segment once, rows still in the GPU state not at all
  [[nodiscard]] bool accepts_tail(std::span<const uint32_t> tokens) const;
  const CheckpointLimits& limits() const { return limits_; }

 private:
  friend class CheckpointPool;
  [[nodiscard]] std::vector<const Checkpoint*> redundant(const Checkpoint& incoming) const;
  [[nodiscard]] const Checkpoint* victim() const;
  CheckpointLimits limits_;
  HostAlloc memory_;
  std::shared_ptr<CheckpointMetrics> metrics_;
  std::vector<std::shared_ptr<const Checkpoint>> entries_;
};

// The prompt cache's file (model/state_file.hpp) holding these checkpoints, a shared segment written once. Reading
// adds the file's to `store`, in its order; a file of another identity, or incomplete or malformed, adds none.
[[nodiscard]] Status write_checkpoints(const std::string& path, uint64_t identity,
                                       std::span<const std::shared_ptr<const Checkpoint>>);
using CheckpointValid=bool (*)(const Checkpoint&, const void* context);
[[nodiscard]] Status read_checkpoints(const std::string& path, uint64_t identity, CheckpointStore& store,
                                      CheckpointValid valid=nullptr, const void* context=nullptr);
}
