#pragma once
#include "ze/buffer.hpp"
#include "ze/copy_batch.hpp"
#include <memory>
#include <mutex>
#include <optional>
#include <vector>

namespace zero {
using KvState=std::pair<std::string,const ZeBuffer*>;
struct KvCopyScope {
  const ZeContext* context;
  const void* group;
  uint64_t layout;
  bool operator==(const KvCopyScope&) const =default;
};

struct KvCopySource;
// Only the owning sequence publishes and retires. Checkpoints borrow one
// generation of append-only rows and do not keep an idle runner alive.
class KvCopyOwner {
 public:
  KvCopyOwner()=default;
  KvCopyOwner(const KvCopyOwner&)=delete;
  KvCopyOwner& operator=(const KvCopyOwner&)=delete;
  ~KvCopyOwner() { retire(); }
  [[nodiscard]] std::weak_ptr<KvCopySource> publish(KvCopyScope,std::span<const KvState>,size_t end);
  void retire();
 private:
  std::shared_ptr<KvCopySource> source_;
};

class KvCopyPin {
 public:
  KvCopyPin(KvCopyPin&&)=default;
  KvCopyPin& operator=(KvCopyPin&&)=delete;
  [[nodiscard]] static std::optional<KvCopyPin> acquire(const std::weak_ptr<KvCopySource>&,KvCopyScope);
  [[nodiscard]] Result<size_t> append(std::span<const KvState> target,size_t positions,
      size_t from,size_t to,std::vector<ZeCopyRegion>& transfers) const;
  static bool attention(std::string_view name) {
    return name.starts_with("blk.") && (name.ends_with(".keys") || name.ends_with(".values"));
  }
 private:
  explicit KvCopyPin(std::shared_ptr<KvCopySource>);
  std::shared_ptr<KvCopySource> source_;
  std::unique_lock<std::mutex> lock_;
};
}
