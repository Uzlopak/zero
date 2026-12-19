#pragma once
#include "runner/kv_copy_source.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <unordered_map>

namespace zero {
// A completed publication is independent of the slot that filled it.
class KvPrefix {
 public:
  [[nodiscard]] static Result<std::shared_ptr<const KvPrefix>> capture(std::shared_ptr<ZeContext>,
      std::shared_ptr<const void> group,uint64_t layout,std::span<const KvState>,uint32_t positions,
      uint32_t heads,uint32_t boundary,ZeCopyBatch&);
  bool matches(KvCopyScope) const;
  const ZeBuffer* find(const std::string&) const;
  size_t bytes() const { return storage_.size(); }
  uint32_t boundary() const { return boundary_; }
 private:
  friend struct KvKernels;
  KvPrefix()=default;
  std::shared_ptr<ZeContext> ctx_;
  std::weak_ptr<const void> group_;
  uint64_t layout_{};
  uint32_t boundary_{};
  ZeBuffer storage_;
  std::unordered_map<std::string,ZeBuffer> views_;
};

// Both single-slot graphs and joint segments use the same split kernel ABI.
struct KvBinding {
  const ZeBuffer *keys,*values,*tail_k,*tail_v;
  uint32_t boundary,positions,heads;
  const ZeKernel *prep,*grouped,*dense,*sparse;
  [[nodiscard]] Status append(ZeBatch&,uint32_t count,uint32_t rope,ZeArg qg,ZeArg qw,ZeArg kw,
                              ZeArg q,ZeArg k,ZeArg v,ZeArg step,bool wait) const;
  [[nodiscard]] Status attend(ZeBatch&,uint32_t count,uint32_t runs,ZeArg q,ZeArg partials,
                              ZeArg index,uint32_t width) const;
};
struct KvKernels {
  Qwen4ZeKernel prep,grouped,dense,sparse;
  [[nodiscard]] static Result<KvKernels> create(ZeContext&,const std::string&);
  [[nodiscard]] Result<KvBinding> bind(ZeBatch&,const std::shared_ptr<const KvPrefix>&,
      const std::string& layer,const ZeBuffer& k,const ZeBuffer& v,uint32_t heads,uint32_t boundary) const;
};
}
