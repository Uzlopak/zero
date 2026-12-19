#include "runner/kv_prefix.hpp"
#include "layers/attn.hpp"

namespace zero {
Result<std::shared_ptr<const KvPrefix>> KvPrefix::capture(std::shared_ptr<ZeContext> ctx,
    std::shared_ptr<const void> group,uint64_t layout,std::span<const KvState> states,uint32_t positions,
    uint32_t heads,uint32_t boundary,ZeCopyBatch& copies) {
  if (!ctx || !group || !heads || !boundary || boundary>positions ||
      heads>UINT32_MAX/qwen4_kv_row_bytes(true)/positions) return failure("invalid NVFP4 prefix dimensions");
  const auto stride=heads*qwen4_kv_row_bytes(true), bytes=stride*boundary;
  size_t total=0;
  for (const auto& [name,buffer]:states) if (KvCopyPin::attention(name)) {
    if (!buffer || buffer->size()!=stride*positions || bytes>UINT32_MAX-total)
      return failure("unsupported NVFP4 prefix layout",ErrorCode::unsupported);
    total+=bytes;
  }
  if (!total) return failure("missing NVFP4 prefix rows");
  auto prefix=std::shared_ptr<KvPrefix>(new KvPrefix);
  prefix->ctx_=ctx;
  prefix->group_=group;
  prefix->layout_=layout;
  prefix->boundary_=boundary;
  ZERO_ASSIGN(storage,ZeBuffer::create(*ctx,total,ZeMemory::device_unfilled));
  prefix->storage_=std::move(storage);
  std::vector<ZeCopyRegion> transfers;
  for (const auto& [name,buffer]:states) if (KvCopyPin::attention(name)) {
    ZERO_ASSIGN(view,ZeBuffer::view(prefix->storage_,transfers.size()*bytes,bytes));
    transfers.push_back({{view.data<uint8_t>(),bytes},{buffer->data<uint8_t>(),bytes},bytes});
    if (!prefix->views_.emplace(name,std::move(view)).second) return failure("duplicate prefix buffer");
  }
  for (const auto& [name,view]:prefix->views_) {
    const auto layer=name.substr(0,name.rfind('.')+1);
    if (!prefix->find(layer+"keys") || !prefix->find(layer+"values")) return failure("missing NVFP4 pair");
  }
  ZERO_CHECK(copies.run(*ctx,transfers));
  return prefix;
}

bool KvPrefix::matches(KvCopyScope scope) const {
  return scope.group && ctx_.get()==scope.context && group_.lock().get()==scope.group && layout_==scope.layout;
}

const ZeBuffer* KvPrefix::find(const std::string& name) const {
  auto it=views_.find(name);
  return it==views_.end()?nullptr:&it->second;
}

Result<KvKernels> KvKernels::create(ZeContext& ctx,const std::string& directory) {
  ZERO_ASSIGN(prep,Qwen4ZeKernel::load(ctx,directory,"attn_prep_split_nvfp4"));
  ZERO_ASSIGN(grouped,Qwen4ZeKernel::load(ctx,directory,"attn_prep_split8_nvfp4"));
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(ctx,directory,"attn_g8_dual_nvfp4"));
  ZERO_ASSIGN(sparse,Qwen4ZeKernel::load(ctx,directory,"attn_qsa_dual_nvfp4"));
  return KvKernels{std::move(prep),std::move(grouped),std::move(dense),std::move(sparse)};
}

Result<KvBinding> KvKernels::bind(ZeBatch& batch,const std::shared_ptr<const KvPrefix>& prefix,
    const std::string& layer,const ZeBuffer& k,const ZeBuffer& v,uint32_t heads,uint32_t boundary) const {
  const auto *keys=prefix->find(layer+"keys"), *values=prefix->find(layer+"values");
  const auto stride=heads*qwen4_kv_row_bytes(true);
  if (!boundary || boundary>prefix->boundary() || !stride || !keys || !values ||
      k.size()!=v.size() || k.size()>UINT32_MAX || k.size()%stride ||
      keys->size()!=stride*prefix->boundary() || values->size()!=keys->size() || keys->size()>=k.size())
    return failure("incompatible NVFP4 split binding");
  ZERO_CHECK(batch.retain(*prefix->ctx_,prefix));
  return KvBinding{keys,values,&k,&v,boundary,uint32_t(k.size()/stride),heads,
                   &prep.kernel,&grouped.kernel,&dense.kernel,&sparse.kernel};
}

Status KvBinding::append(ZeBatch& batch,uint32_t count,uint32_t rope,ZeArg qg,ZeArg qw,ZeArg kw,
                         ZeArg q,ZeArg k,ZeArg v,ZeArg step,bool wait) const {
  const auto u=ZeArg::u32;
  const auto tile=qwen4_split_query_tile(count);
  return batch.add("attn_prep",tile==8?*grouped:*prep,{heads*8/tile+heads,count,1},{128,1,1},
      {qg,qw,kw,q,k,v,*tail_k,*tail_v,step,u(heads*8),u(heads),u(256),u(rope),u(boundary),u(positions-boundary)},wait);
}

Status KvBinding::attend(ZeBatch& batch,uint32_t count,uint32_t runs,ZeArg q,ZeArg partials,
                         ZeArg index,uint32_t width) const {
  // The graph captures capacity. The current causal step or QSA list bounds every replay.
  const auto u=ZeArg::u32;
  if (width) return batch.add("attn_qsa",*sparse,{heads,count,runs},{128,1,1},
      {q,partials,*keys,*values,*tail_k,*tail_v,u(boundary),u(positions),index,u(width),u(heads)});
  return batch.add("attn_g8",*dense,{heads,count,runs},{128,1,1},
      {q,partials,*keys,*values,*tail_k,*tail_v,u(boundary),u(positions),index,u(heads)});
}
}
