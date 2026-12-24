// The Level Zero attention layer against the CPU reference operations, token by
// token past several 64-key chunks, then at a position near the end of a long cache.
#include "format/q8_codec.hpp"
#include "reference/base/ops.hpp"
#include "format/qwen4_decode.hpp"
#include "layers/attn.hpp"
#include "layers/dense.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
void close(const std::string& what, std::span<const float> got, std::span<const float> want) {
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(scale>0 && largest<=2e-4*scale,
      what+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
std::vector<float> mul(GgufType type, std::span<const uint8_t> w, std::span<const float> x, size_t n) {
  const size_t bytes=test_value(qwen4_row_bytes(type,x.size()));
  std::vector<float> row(x.size()), y(n);
  for (size_t r=0;r<n;++r) {
    test_ok(qwen4_decode_row(type,w.subspan(r*bytes,bytes),row));
    double sum=0;
    for (size_t i=0;i<x.size();++i) sum+=double(row[i])*x[i];
    y[r]=float(sum);
  }
  return y;
}
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_attn_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto attention=test_value(Qwen4ZeAttn::create(*context,argv[1]));
  std::mt19937 rng(17);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  const Qwen4ZeAttnShape s{2048,16,2,128};
  const uint32_t d=256, positions=2048;
  const float epsilon=1e-6f, base=10000000.f;
  // Q8_0 projections as in the trunk, then Q5_K ones as in the MTP block (a few positions: only the
  // projections differ).
  for (const bool q5k:{false,true}) {
  const GgufType type=q5k?GgufType::Q5_K:GgufType::Q8_0;
  const size_t block_bytes=q5k?176:34, block_values=q5k?256:32;
  // Random bytes with small positive f16 scales (Q5_K: d and dmin).
  const auto matrix=[&](size_t k, size_t n, float scale) {
    std::vector<uint8_t> raw(n*(k/block_values)*block_bytes);
    for (auto& b:raw) b=uint8_t(rng());
    for (size_t at=0;at<raw.size();at+=block_bytes) {
      const _Float16 f=_Float16(scale*float(1+rng()%3)/(q5k?16.f:1.f)), m=_Float16(scale/32.f);
      std::memcpy(raw.data()+at,&f,2);
      if (q5k) std::memcpy(raw.data()+at+2,&m,2);
    }
    return raw;
  };
  const auto wq=matrix(s.hidden,2*d*s.heads,2e-4f), wk=matrix(s.hidden,d*s.kv_heads,2e-4f),
      wv=matrix(s.hidden,d*s.kv_heads,2e-4f), wo=matrix(d*s.heads,s.hidden,1e-4f);
  // Q8_0 matrices split into words and scales; Q5_K ones are packed whole into the words.
  const auto words=[&](const std::vector<uint8_t>& raw, size_t width) {
    if (!q5k) return upload(*context,test_value(pack_q8_tiles(raw,width)).payload);
    std::vector<uint8_t> packed(raw.size());
    test_ok(qwen4_ze_pack(type,raw,packed));
    return upload(*context,packed);
  };
  const auto scales=[&](const std::vector<uint8_t>& raw, size_t width) {
    return upload(*context,test_value(q5k?pack_q8_rows(std::vector<uint8_t>(34)):pack_q8_tiles(raw,width)).scales);
  };
  const auto q_norm=noise(d,1.5f), k_norm=noise(d,1.5f);
  const auto qw=words(wq,s.hidden), qs=scales(wq,s.hidden), kw=words(wk,s.hidden), ks=scales(wk,s.hidden),
      vw=words(wv,s.hidden), vs=scales(wv,s.hidden), ow=words(wo,d*s.heads), os=scales(wo,d*s.heads);
  const auto qn=upload(*context,q_norm), kn=upload(*context,k_norm);
  const auto zeros=[&](size_t n) { return upload(*context,std::vector<float>(n)); };
  const auto keys=zeros(size_t(positions)*s.kv_heads*d), values=zeros(size_t(positions)*s.kv_heads*d);
  const auto qg=zeros(2*d*s.heads), k=zeros(d*s.kv_heads), v=zeros(d*s.kv_heads), q=zeros(d*s.heads),
      partials=zeros(size_t(s.heads)*qwen4_attn_segments*(d+2)), out=zeros(d*s.heads);
  const auto x_b=zeros(s.hidden), y_b=zeros(s.hidden);
  // The indexer never selects below position 2051: the trunk (Q8_0) takes attn_g8 behind its gate, the MTP block
  // (Q5_K, ungated) attn_qsa over every position.
  constexpr uint32_t blocks=512, iw=qwen4_qsa_width;
  const auto index_q=upload(*context,std::vector<uint16_t>(size_t(qwen4_qsa_heads)*iw*s.hidden)),
      index_k=upload(*context,std::vector<uint16_t>(size_t(iw)*s.hidden)),
      index_norm=upload(*context,std::vector<float>(iw,1.f)), raw=zeros(size_t(positions)*iw),
      pooled=zeros(size_t(positions)/4*iw), iq=zeros(qwen4_qsa_heads*iw), ik=zeros(iw), scores=zeros(positions/4),
      cells=zeros(qwen4_qsa_row(blocks));
  auto dense_gate=test_value(ZeGate::create(*context)),
       sparse_gate=test_value(ZeGate::create(*context,false,qwen4_qsa_gate_slots));
  const auto step=upload(*context,std::vector<uint32_t>{0,1,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)});
  auto batch=test_value(ZeBatch::create(*context,16));
  test_ok(attention.record(batch,s,x_b,y_b,{{qw,qs,q5k},{kw,ks,q5k},{vw,vs,q5k},{ow,os,q5k},qn,kn},{keys,values},
      {qg,k,v,q,partials,out},{index_q,index_k,index_norm,index_norm,raw,pooled,iq,ik,scores,cells,blocks,positions/4,
       q5k?nullptr:&dense_gate,q5k?nullptr:&sparse_gate},step));
  test_ok(batch.prepare());
  test_ok(qwen4_qsa_open(dense_gate,sparse_gate,0,blocks));

  std::vector<float> key_cache, value_cache;
  const auto token=[&](uint32_t position, bool check) {
    const auto x=noise(s.hidden,1.f);
    std::memcpy(x_b.mapped(),x.data(),x.size()*sizeof(float));
    *step.data<uint32_t>()=position;
    test_ok(batch.run());
    auto queries=mul(type,wq,x,2*d*s.heads), new_keys=mul(type,wk,x,d*s.kv_heads);
    const auto new_values=mul(type,wv,x,d*s.kv_heads);
    std::vector<float> normed(d*s.heads);
    for (uint32_t h=0;h<s.heads;++h) {
      const auto head=std::span(normed).subspan(h*d,d);
      std::copy_n(queries.begin()+ptrdiff_t(2*h*d),d,head.begin());
      test_ok(ref_rms_norm(head,q_norm,epsilon));
      test_ok(ref_rope(head,position,s.rope_dims,base));
    }
    for (uint32_t h=0;h<s.kv_heads;++h) {
      const auto head=std::span(new_keys).subspan(h*d,d);
      test_ok(ref_rms_norm(head,k_norm,epsilon));
      test_ok(ref_rope(head,position,s.rope_dims,base));
    }
    key_cache.insert(key_cache.end(),new_keys.begin(),new_keys.end());
    value_cache.insert(value_cache.end(),new_values.begin(),new_values.end());
    if (!check) return;
    std::vector<float> attended(normed.size());
    test_ok(ref_attend(normed,key_cache,value_cache,s.heads,s.kv_heads,d,attended));
    for (size_t i=0;i<attended.size();++i) attended[i]/=1.f+std::exp(-queries[2*(i/d)*d+d+i%d]);
    const auto y=mul(type,wo,attended,s.hidden);
    const std::string at=" at position "+std::to_string(position)+(q5k?" (Q5_K)":"");
    close("query"+at,{q.data<float>(),normed.size()},normed);
    close("keys"+at,{keys.data<float>()+size_t(position)*s.kv_heads*d,new_keys.size()},new_keys);
    close("attended"+at,{out.data<float>(),attended.size()},attended);
    close("output"+at,{y_b.data<float>(),y.size()},y);
  };
  if (q5k) {
    for (uint32_t position=0;position<4;++position) token(position,position!=2);
    continue;
  }
  for (uint32_t position=0;position<200;++position)
    token(position,position<2 || position==63 || position==64 || position==199);
  // Fill the cache up to a late position directly, then check every chunk run.
  const uint32_t late=2046;
  const auto filler_k=noise((late-200)*size_t(s.kv_heads)*d,0.5f), filler_v=noise(filler_k.size(),1.f);
  std::memcpy(keys.data<float>()+key_cache.size(),filler_k.data(),filler_k.size()*sizeof(float));
  std::memcpy(values.data<float>()+value_cache.size(),filler_v.data(),filler_v.size()*sizeof(float));
  key_cache.insert(key_cache.end(),filler_k.begin(),filler_k.end());
  value_cache.insert(value_cache.end(),filler_v.begin(),filler_v.end());
  token(late,true);

  // A chunk's tokens in one dispatch (grid z = token): each token's query, partials and step entry
  // follow the previous token's. The same bits as one dispatch per token.
  const auto attend=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_g8"));
  constexpr uint32_t tokens=3;
  const uint32_t at[tokens]{5,1000,late};
  const size_t query_floats=size_t(d)*s.heads, partial_floats=size_t(s.heads)*qwen4_attn_segments*(d+2);
  const auto queries=upload(*context,noise(tokens*query_floats,1.f));
  const auto together=zeros(tokens*partial_floats), alone=zeros(tokens*partial_floats);
  std::vector<uint32_t> steps(tokens*4,0);
  for (uint32_t t=0;t<tokens;++t) steps[t*4]=at[t];
  const auto steps_b=upload(*context,steps);
  auto chunk=test_value(ZeBatch::create(*context,tokens+1));
  test_ok(chunk.add("attn_g8",attend.kernel,{s.kv_heads,tokens,qwen4_attn_segments},{128,1,1},
      {queries,together,keys,values,steps_b,ZeArg::u32(s.kv_heads)}));
  for (uint32_t t=0;t<tokens;++t)
    test_ok(chunk.add("attn_g8",attend.kernel,{s.kv_heads,1,qwen4_attn_segments},{128,1,1},
        {ZeArg(queries,t*query_floats*4),ZeArg(alone,t*partial_floats*4),keys,values,ZeArg(steps_b,t*16),
         ZeArg::u32(s.kv_heads)}));
  test_ok(chunk.prepare());
  test_ok(chunk.run());
  test_require(std::memcmp(together.mapped(),alone.mapped(),tokens*partial_floats*4)==0,
      "attention over a token grid differs from one dispatch per token");
  }
}
