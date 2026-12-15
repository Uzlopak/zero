#include "speculation/mtp_prefill.hpp"

namespace zero {
Result<std::unique_ptr<Qwen4ZeMtpCache>> Qwen4ZeMtpCache::create(ZeContext& context,
    const std::string& directory,Qwen4ZeWeights& weights,const Qwen4Config& config,
    const Qwen4ZeAttn& attention,uint32_t positions,uint32_t tile,bool batched_join) {
  if(config.hc_count!=4 || !config.hidden || config.hidden%256 || !config.hc_rank || config.hc_rank%256 ||
      config.hidden>UINT32_MAX/config.hc_count || config.head_dim!=256 || !config.kv_heads ||
      !positions || !config.pool || (tile!=8 && tile!=16) ||
      uint64_t(tile)*2*config.hidden*config.hc_count*4>UINT32_MAX)
    return failure("Qwen4: unsupported MTP prefill geometry");
  auto p=std::unique_ptr<Qwen4ZeMtpCache>(new Qwen4ZeMtpCache(weights,config,attention,positions,tile,batched_join));
  const char* join=tile==16?"mtp_join_m_packed":batched_join?"mtp_join_m":"mtp_join";
  for(const char* name:{"embed_q5k",join,"dense_q5k_m8","dense_q5k_m16",
      "dense_q5k_m16_packed","hc_norm","hc_low","hc_mix"}) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    p->kernels_.emplace(name,std::move(kernel));
  }
  const size_t h=config.hidden,wide=h*config.hc_count,m=tile;
  for(const auto& [name,count]:std::initializer_list<std::pair<const char*,size_t>>{
      {"embedding",m*h},{"joined",2*m*wide},{"residual",m*wide},{"normed",m*wide},
      {"low",m*config.hc_rank},{"gate",m*wide},{"mixed",m*h},
      {"k",m*config.kv_heads*config.head_dim},{"v",m*config.kv_heads*config.head_dim},
      {"index_k",m*qwen4_qsa_width}}) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,count*4,ZeMemory::device));
    p->buffers_.emplace(name,std::move(buffer));
  }
  return p;
}

Status Qwen4ZeMtpCache::record(ZeBatch& batch,const ZeBuffer& ids,const ZeBuffer& step,
                              const ZeBuffer& residuals,uint32_t m) {
  const uint32_t h=c_.hidden,streams=c_.hc_count,wide=h*streams,rank=c_.hc_rank;
  if(!m || m>tile_ || ids.size()<size_t(m)*4 || step.size()<16 || residuals.size()<size_t(m)*wide*4)
    return failure("Qwen4: invalid MTP cache tile");
  const auto u=ZeArg::u32;
  const auto f=ZeArg::f32;
  const auto b=[&](const char* name)->const ZeBuffer& { return buffers_.at(name); };
  const auto add=[&](const char* name,std::array<uint32_t,3> grid,std::initializer_list<ZeArg> args) {
    return batch.add(name,kernels_.at(name).kernel,grid,{128,1,1},args);
  };
  const auto dense=[&](ZeArg in,ZeArg weights,ZeArg out,uint32_t k,uint32_t n,uint32_t rows,bool packed=false) {
    const char* kernel=packed?"dense_q5k_m16_packed":
        rows>8?"dense_q5k_m16":"dense_q5k_m8";
    return add(kernel,{(n+15)/16,1,1},
        {in,weights,out,out,u(k),u(n),u(n),u(rows)});
  };
  const auto q5=[&](const std::string& name,uint32_t rows,uint32_t k) {
    return w_.packed(name,GgufType::Q5_K,rows,k);
  };
  const auto p="blk."+std::to_string(c_.layers)+".";
  ZERO_ASSIGN(table,q5("token_embd.weight",c_.vocab,h));
  ZERO_ASSIGN(enorm,w_.plain(p+"nextn.enorm.weight",GgufType::F32,1,h));
  ZERO_ASSIGN(hnorm,w_.plain(p+"nextn.hnorm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(eh,q5(p+"nextn.eh_proj.weight",h,2*h));
  ZERO_CHECK(add("embed_q5k",{h/128,m,1},{ids,ZeArg(*table).reads(table->size()/c_.vocab*m),
      b("embedding"),u(h),u(1),u(c_.vocab)}));
  // Attribute the norm vectors per token, as in the scalar join's profile accounting.
  if(tile_==16 || batched_join_)
    ZERO_CHECK(add(tile_==8?"mtp_join_m":"mtp_join_m_packed",{streams,m,1},{b("embedding"),residuals,
        ZeArg(*enorm).traffic(enorm->size()*m),ZeArg(*hnorm).traffic(hnorm->size()*m),b("joined"),u(h),f(c_.epsilon)}));
  else for(uint32_t t=0;t<m;++t)
    ZERO_CHECK(add("mtp_join",{streams*4,1,1},{ZeArg(b("embedding"),size_t(t)*h*4),
        ZeArg(residuals,size_t(t)*wide*4),*enorm,*hnorm,ZeArg(b("joined"),size_t(t)*2*wide*4),u(h),f(c_.epsilon)}));
  // Streams share EH. Eight-token tiles retain row-major operands; sixteen-token tiles
  // use the lossless [component][lane] layout, including partial EH row tiles.
  for(uint32_t row=0;row<m*streams;row+=tile_)
    ZERO_CHECK(dense(ZeArg(b("joined"),size_t(row)*2*h*4),*eh,ZeArg(b("residual"),size_t(row)*h*4),
        2*h,h,std::min(tile_,m*streams-row),tile_==16));
  ZERO_ASSIGN(norm,w_.plain(p+"hc_attn_norm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(down,q5(p+"hc_attn_down_inject.weight",rank+streams,wide));
  ZERO_ASSIGN(up,q5(p+"hc_attn_up.weight",wide,rank));
  ZERO_CHECK(add("hc_norm",{streams*m,1,1},{b("residual"),*norm,b("normed"),u(h),f(c_.epsilon),u(streams)}));
  // Injection rows are only used by the discarded attention output. The first rank rows keep their
  // original dot order; packed low rows then apply the same scale and SiLU independently.
  ZERO_CHECK(dense(b("normed"),ZeArg(*down).reads(down->size()/(rank+streams)*rank),b("low"),wide,rank,m));
  ZERO_CHECK(add("hc_low",{(m*rank+127)/128,1,1},{b("low"),u(m*rank),u(m*rank),f(1.f/float(streams))}));
  ZERO_CHECK(dense(b("low"),*up,b("gate"),rank,wide,m));
  ZERO_CHECK(add("hc_mix",{h*m/128,1,1},{b("normed"),b("gate"),b("mixed"),u(h),u(streams)}));
  ZERO_ASSIGN(key,q5(p+"attn_k.weight",c_.head_dim*c_.kv_heads,h));
  ZERO_ASSIGN(value,q5(p+"attn_v.weight",c_.head_dim*c_.kv_heads,h));
  ZERO_ASSIGN(kn,w_.plain(p+"attn_k_norm.weight",GgufType::F32,1,c_.head_dim));
  ZERO_ASSIGN(keys,w_.cache(p+"keys")); ZERO_ASSIGN(values,w_.cache(p+"values"));
  ZERO_ASSIGN(index_k,w_.plain(p+"indexer.k_proj.weight",GgufType::BF16,qwen4_qsa_width,h));
  ZERO_ASSIGN(index_kn,w_.plain(p+"indexer.k_norm.weight",GgufType::F32,1,qwen4_qsa_width));
  ZERO_ASSIGN(raw,w_.cache(p+"index_keys")); ZERO_ASSIGN(pooled,w_.cache(p+"index_pooled"));
  // Query-only bindings are valid buffers but unused by record_cache (zero query heads).
  const Qwen4ZeAttn::Matrix k{*key,*key,true},v{*value,*value,true};
  const auto& ignored=b("embedding");
  return attn_.record_cache(batch,{h,c_.heads,c_.kv_heads,c_.rope_dims},b("mixed"),{k,k,v,k,*kn,*kn},
      {*keys,*values},{ignored,b("k"),b("v"),ignored,ignored,ignored},
      {*index_k,*index_k,*index_kn,*index_kn,*raw,*pooled,b("index_k"),b("index_k"),ignored,ignored,
       c_.indexer_top_k/c_.pool,std::max(1u,positions_/c_.pool)},step,m);
}
}
