#pragma once
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <memory>
#include <optional>

namespace zero {
// A layer's address-stable device allocations. Charge the full capacity, including unused rows.
class Nvfp4Rows {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Nvfp4Rows>> create(std::shared_ptr<ZeContext>,
      std::shared_ptr<const void> group,uint32_t heads,uint32_t capacity);
  const ZeBuffer& keys() const { return keys_; }
  const ZeBuffer& values() const { return values_; }
  uint32_t heads() const { return heads_; }
  uint32_t capacity() const { return capacity_; }
  size_t bytes() const { return keys_.size()+values_.size(); }
 private:
  friend class SplitKv;
  friend class Nvfp4Attention;
  Nvfp4Rows()=default;
  std::shared_ptr<ZeContext> ctx_;
  // A group can own recorded batches which in turn pin these rows.
  std::weak_ptr<const void> group_;
  uint32_t heads_{},capacity_{};
  ZeBuffer keys_,values_;
};

class SplitKv {
 public:
  SplitKv(SplitKv&&)=default;
  SplitKv& operator=(SplitKv&&)=default;
  [[nodiscard]] static Result<SplitKv> attach(std::shared_ptr<const Nvfp4Rows> prefix,
                                              uint32_t boundary,std::unique_ptr<Nvfp4Rows> tail);
  const Nvfp4Rows& tail() const { return *tail_; }
  uint32_t boundary() const { return boundary_; }
 private:
  friend class Nvfp4Attention;
  SplitKv()=default;
  std::shared_ptr<const Nvfp4Rows> prefix_,tail_;
  uint32_t boundary_{};
};

// Kernels and non-KV arguments follow the usual ZeBatch borrowing contract.
// Width zero selects dense step records, otherwise index holds QSA cell rows.
class Nvfp4Attention {
 public:
  [[nodiscard]] static Result<Nvfp4Attention> create(ZeContext&,const std::string& directory,
                                                      uint32_t expected_grfs=128,bool group_queries=true);
  [[nodiscard]] Status prepare(ZeBatch&,const SplitKv&,const ZeBuffer& qg,const ZeBuffer& qw,
      const ZeBuffer& kw,const ZeBuffer& q,const ZeBuffer& k,const ZeBuffer& v,const ZeBuffer& step,
      uint32_t tokens,uint32_t rope) const;
  // Both keep their rows alive for as long as the batch.
  [[nodiscard]] Status record(ZeBatch&,std::shared_ptr<const Nvfp4Rows>,const ZeBuffer& q,const ZeBuffer& partials,
      const ZeBuffer& index,uint32_t width,uint32_t tokens,uint32_t runs) const;
  [[nodiscard]] Status record(ZeBatch&,const SplitKv&,const ZeBuffer& q,const ZeBuffer& partials,
      const ZeBuffer& index,uint32_t width,uint32_t tokens,uint32_t runs,uint32_t valid) const;
 private:
  Nvfp4Attention(ZeContext& ctx,Qwen4ZeKernel dense,Qwen4ZeKernel sparse,Qwen4ZeKernel split,
                 Qwen4ZeKernel cells,Qwen4ZeKernel prep,std::optional<Qwen4ZeKernel> grouped)
    :ctx_(&ctx),dense_(std::move(dense)),sparse_(std::move(sparse)),split_(std::move(split)),
     cells_(std::move(cells)),prep_(std::move(prep)),grouped_(std::move(grouped)) {}
  ZeContext* ctx_;
  Qwen4ZeKernel dense_,sparse_,split_,cells_,prep_;
  std::optional<Qwen4ZeKernel> grouped_;
};
}
