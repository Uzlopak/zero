#include "layers/split_kv.hpp"
#include "layers/attn.hpp"

namespace zero {
namespace {
constexpr uint32_t row_bytes=qwen4_kv_row_bytes(true);
constexpr std::array<uint32_t,3> group_size{128,1,1};
// A run's partial sums for a head: 256 values, then the peak and the total.
constexpr uint32_t partial_floats=256+2;
auto u(uint32_t n) { return ZeArg::u32(n); }

[[nodiscard]] Status validate(uint32_t heads,const ZeBuffer& q,const ZeBuffer& partials,
                              const ZeBuffer& index,uint32_t width,uint32_t tokens,uint32_t runs) {
  const uint64_t rows=uint64_t(tokens)*heads;
  // A QSA cell row is its count and then at least one cell, so one dword is no row; zero selects step records.
  if (!tokens || !runs || width==1 || rows>UINT32_MAX/(8*partial_floats*4) ||
      runs>UINT32_MAX/(rows*8*partial_floats*4) || q.size()<rows*8*256*4 ||
      partials.size()<rows*8*runs*partial_floats*4 || (width?width:4)>UINT32_MAX/4/tokens ||
      index.size()<size_t(tokens)*(width?width:4)*4)
    return failure("invalid NVFP4 attention dimensions or buffers");
  return {};
}
}

Result<std::unique_ptr<Nvfp4Rows>> Nvfp4Rows::create(std::shared_ptr<ZeContext> ctx,
    std::shared_ptr<const void> group,uint32_t heads,uint32_t capacity) {
  if (!ctx || !group || !heads || !capacity || heads>UINT32_MAX/row_bytes/capacity)
    return failure("invalid NVFP4 storage size or owner");
  const size_t bytes=size_t(capacity)*heads*row_bytes;
  ZERO_ASSIGN(keys,ZeBuffer::create(*ctx,bytes,ZeMemory::device_unfilled));
  ZERO_ASSIGN(values,ZeBuffer::create(*ctx,bytes,ZeMemory::device_unfilled));
  auto rows=std::unique_ptr<Nvfp4Rows>(new Nvfp4Rows);
  rows->ctx_=std::move(ctx);
  rows->group_=group;
  rows->heads_=heads;
  rows->capacity_=capacity;
  rows->keys_=std::move(keys);
  rows->values_=std::move(values);
  return rows;
}

Result<SplitKv> SplitKv::attach(std::shared_ptr<const Nvfp4Rows> prefix,uint32_t boundary,
                                std::unique_ptr<Nvfp4Rows> tail) {
  if (!prefix || !tail || boundary>prefix->capacity_ || prefix->ctx_!=tail->ctx_ ||
      prefix->heads_!=tail->heads_ || prefix.get()==tail.get())
    return failure("invalid NVFP4 prefix length or incompatible private tail");
  auto group=prefix->group_.lock();
  if (!group || group!=tail->group_.lock()) return failure("expired or foreign NVFP4 sequence group");
  SplitKv fork;
  fork.prefix_=std::move(prefix);
  fork.tail_=std::move(tail);
  fork.boundary_=boundary;
  return fork;
}

Result<Nvfp4Attention> Nvfp4Attention::create(ZeContext& ctx,const std::string& directory,uint32_t expected_grfs,
                                            bool group_queries) {
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(ctx,directory,"attn_g8_nvfp4"));
  ZERO_ASSIGN(sparse,Qwen4ZeKernel::load(ctx,directory,"attn_qsa_nvfp4"));
  ZERO_ASSIGN(split,Qwen4ZeKernel::load(ctx,directory,"attn_g8_dual_nvfp4"));
  ZERO_ASSIGN(cells,Qwen4ZeKernel::load(ctx,directory,"attn_qsa_dual_nvfp4"));
  ZERO_ASSIGN(prep,Qwen4ZeKernel::load(ctx,directory,"attn_prep_split_nvfp4"));
  std::optional<Qwen4ZeKernel> grouped;
  if (group_queries) {
    ZERO_ASSIGN(tile,Qwen4ZeKernel::load(ctx,directory,"attn_prep_split8_nvfp4"));
    grouped.emplace(std::move(tile));
  }
  for (const auto* module:{&split,&cells,&prep,grouped?&*grouped:nullptr}) {
    if (!module) continue;
    const auto& info=module->kernel.info();
    if (info.spill_bytes || info.private_bytes || info.registers!=expected_grfs ||
        info.subgroup_size!=(module==&split || module==&cells?8u:16u))
      return failure("unexpected register or subgroup configuration for "+info.name);
  }
  return Nvfp4Attention(ctx,std::move(dense),std::move(sparse),std::move(split),std::move(cells),std::move(prep),
                        std::move(grouped));
}

Status Nvfp4Attention::prepare(ZeBatch& batch,const SplitKv& fork,const ZeBuffer& qg,const ZeBuffer& qw,
    const ZeBuffer& kw,const ZeBuffer& q,const ZeBuffer& k,const ZeBuffer& v,const ZeBuffer& step,
    uint32_t tokens,uint32_t rope) const {
  if (!fork.tail_ || ctx_!=fork.tail_->ctx_.get() || !tokens || tokens>fork.tail().capacity() ||
      !rope || rope%2 || rope>256) return failure("invalid NVFP4 private append");
  const auto& tail=fork.tail();
  const uint32_t kv=tail.heads(), heads=8*kv;
  const uint64_t bytes=uint64_t(kv)*tokens*256*4;
  if (bytes>UINT32_MAX/16 || qg.size()<bytes*16 || q.size()<bytes*8 || k.size()<bytes || v.size()<bytes ||
      qw.size()<256*4 || kw.size()<256*4 || step.size()<16) return failure("invalid NVFP4 append buffers");
  ZERO_CHECK(batch.retain(*ctx_,fork.tail_));
  const auto tile=grouped_?qwen4_split_query_tile(tokens):1u;
  const auto& kernel=tile==8?grouped_->kernel:prep_.kernel;
  return batch.add(kernel.info().name,kernel,{heads/tile+kv,tokens,1},group_size,
      {qg,qw,kw,q,k,v,tail.keys(),tail.values(),step,u(heads),u(kv),u(256),u(rope),u(fork.boundary_),u(tail.capacity())});
}

Status Nvfp4Attention::record(ZeBatch& batch,std::shared_ptr<const Nvfp4Rows> full,const ZeBuffer& q,
    const ZeBuffer& partials,
    const ZeBuffer& index,uint32_t width,uint32_t tokens,uint32_t runs) const {
  if (!full || ctx_!=full->ctx_.get()) return failure("foreign NVFP4 storage");
  const uint32_t kv=full->heads();
  ZERO_CHECK(validate(kv,q,partials,index,width,tokens,runs));
  ZERO_CHECK(batch.retain(*ctx_,full));
  if (width) return batch.add("attention",sparse_.kernel,{kv,tokens,runs},group_size,
      {q,partials,full->keys(),full->values(),index,u(width),u(kv)});
  return batch.add("attention",dense_.kernel,{kv,tokens,runs},group_size,
      {q,partials,full->keys(),full->values(),index,u(kv)});
}

Status Nvfp4Attention::record(ZeBatch& batch,const SplitKv& fork,const ZeBuffer& q,const ZeBuffer& partials,
    const ZeBuffer& index,uint32_t width,uint32_t tokens,uint32_t runs,uint32_t valid) const {
  if (!fork.prefix_ || !fork.tail_ || ctx_!=fork.tail_->ctx_.get() || !valid ||
      valid<fork.boundary_ || valid-fork.boundary_>fork.tail().capacity())
    return failure("invalid NVFP4 split extent or context");
  const auto& prefix=*fork.prefix_;
  const auto& tail=fork.tail();
  const uint32_t kv=tail.heads();
  ZERO_CHECK(validate(kv,q,partials,index,width,tokens,runs));
  ZERO_CHECK(batch.retain(*ctx_,fork.prefix_));
  ZERO_CHECK(batch.retain(*ctx_,fork.tail_));
  if (width) return batch.add("attention_split",cells_.kernel,{kv,tokens,runs},group_size,
      {q,partials,prefix.keys(),prefix.values(),tail.keys(),tail.values(),u(fork.boundary_),u(valid),index,u(width),u(kv)});
  return batch.add("attention_split",split_.kernel,{kv,tokens,runs},group_size,
      {q,partials,prefix.keys(),prefix.values(),tail.keys(),tail.values(),u(fork.boundary_),u(valid),index,u(kv)});
}
}
