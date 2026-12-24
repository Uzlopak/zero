// The whole attention layer past the point of selection, against the CPU reference: a budget of four blocks, so
// tokens select from position 19 on and attn_qsa reads the listed cells. Then what record() refuses and leaves behind.
#include "format/q8_codec.hpp"
#include "format/qwen4_decode.hpp"
#include "layers/attn.hpp"
#include "reference/base/ops.hpp"
#include "reference/qsa.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
constexpr uint32_t d=256, iw=qwen4_qsa_width, ih=qwen4_qsa_heads, P=qwen4_qsa_block, budget=4, positions=64, rope=64;
constexpr float epsilon=1e-6f, base=1e7f;
const Qwen4ZeAttnShape s{2048,16,2,rope};
const Qwen4QsaShape shape{ih,iw,P,budget,rope,base,epsilon};

void close(const std::string& what, std::span<const float> got, std::span<const float> want, double tolerance) {
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(scale>0 && largest<=tolerance*scale,
      what+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
// y = W x over n rows of GGUF Q8_0 blocks, or of BF16 values.
std::vector<float> mul(std::span<const uint8_t> w, std::span<const float> x, size_t n) {
  const size_t bytes=test_value(qwen4_row_bytes(GgufType::Q8_0,x.size()));
  std::vector<float> row(x.size()), y(n);
  for (size_t r=0;r<n;++r) {
    test_ok(qwen4_decode_row(GgufType::Q8_0,w.subspan(r*bytes,bytes),row));
    double sum=0;
    for (size_t i=0;i<x.size();++i) sum+=double(row[i])*x[i];
    y[r]=float(sum);
  }
  return y;
}
std::vector<float> mul_bf16(std::span<const uint16_t> w, std::span<const float> x, size_t n) {
  std::vector<float> y(n);
  for (size_t r=0;r<n;++r) {
    double sum=0;
    for (size_t i=0;i<x.size();++i) sum+=double(std::bit_cast<float>(uint32_t(w[r*x.size()+i])<<16))*x[i];
    y[r]=float(sum);
  }
  return y;
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_attn_sparse_test KERNEL_DIR");
  // Selection starts once more than `blocks` blocks are complete, up to the last position there is.
  test_require(!qwen4_qsa_selects_at(2050,512) && qwen4_qsa_selects_at(2051,512),"first selecting position");
  test_require(qwen4_qsa_selects_at(UINT32_MAX,512),"the last position selects");
  auto context=test_value(ZeContext::create());
  auto attention=test_value(Qwen4ZeAttn::create(*context,argv[1]));
  std::mt19937 rng(23);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  const auto matrix=[&](size_t n, size_t k, float scale) {
    std::vector<uint8_t> raw(n*(k/32)*34);
    for (auto& b:raw) b=uint8_t(rng());
    for (size_t at=0;at<raw.size();at+=34) {
      const _Float16 f=_Float16(scale*float(1+rng()%3));
      std::memcpy(raw.data()+at,&f,2);
    }
    return raw;
  };
  const auto bf16=[&](size_t n) {
    std::vector<uint16_t> v(n);
    for (auto& x:v) x=uint16_t(std::bit_cast<uint32_t>(float(int(rng()%2001)-1000)/1000.f*0.05f)>>16);
    return v;
  };
  const auto wq=matrix(2*d*s.heads,s.hidden,2e-4f), wk=matrix(d*s.kv_heads,s.hidden,2e-4f),
      wv=matrix(d*s.kv_heads,s.hidden,2e-4f), wo=matrix(s.hidden,d*s.heads,1e-4f);
  const auto iq_w=bf16(size_t(ih)*iw*s.hidden), ik_w=bf16(size_t(iw)*s.hidden);
  auto q_norm=noise(d,.5f), k_norm=noise(d,.5f), iq_norm=noise(iw,.5f), ik_norm=noise(iw,.5f);
  for (auto* norm:{&q_norm,&k_norm,&iq_norm,&ik_norm}) for (float& x:*norm) x+=1.f;
  const auto words=[&](const std::vector<uint8_t>& raw, size_t width) {
    return upload(*context,test_value(pack_q8_tiles(raw,width)).payload); };
  const auto scales=[&](const std::vector<uint8_t>& raw, size_t width) {
    return upload(*context,test_value(pack_q8_tiles(raw,width)).scales); };
  const auto qw=words(wq,s.hidden), qs=scales(wq,s.hidden), kw=words(wk,s.hidden), ks=scales(wk,s.hidden),
      vw=words(wv,s.hidden), vs=scales(wv,s.hidden), ow=words(wo,d*s.heads), os=scales(wo,d*s.heads);
  const auto qn=upload(*context,q_norm), kn=upload(*context,k_norm), iqn=upload(*context,iq_norm),
      ikn=upload(*context,ik_norm);
  const auto index_q=upload(*context,iq_w), index_k=upload(*context,ik_w);
  const auto zeros=[&](size_t n) { return upload(*context,std::vector<float>(n)); };
  const auto keys=zeros(size_t(positions)*s.kv_heads*d), values=zeros(size_t(positions)*s.kv_heads*d);
  const auto qg=zeros(2*d*s.heads), k=zeros(d*s.kv_heads), v=zeros(d*s.kv_heads), q=zeros(d*s.heads),
      partials=zeros(size_t(s.heads)*qwen4_attn_segments*(d+2)), out=zeros(d*s.heads);
  const auto x_b=zeros(s.hidden), y_b=zeros(s.hidden), raw=zeros(size_t(positions)*iw),
      pooled=zeros(size_t(positions)/P*iw), iq=zeros(ih*iw), ik=zeros(iw), scores=zeros(positions/P),
      cells=zeros(qwen4_qsa_row(budget));
  const auto step=upload(*context,std::vector<uint32_t>{0,1,std::bit_cast<uint32_t>(epsilon),std::bit_cast<uint32_t>(base)});
  auto dense_gate=test_value(ZeGate::create(*context)),
       sparse_gate=test_value(ZeGate::create(*context,false,qwen4_qsa_gate_slots));
  const auto record=[&](ZeBatch& batch, const Qwen4ZeAttnShape& shaped, uint32_t stride, ZeGate& sparse) {
    return attention.record(batch,shaped,x_b,y_b,{{qw,qs},{kw,ks},{vw,vs},{ow,os},qn,kn},{keys,values},
        {qg,k,v,q,partials,out},{index_q,index_k,iqn,ikn,raw,pooled,iq,ik,scores,cells,budget,stride,&dense_gate,&sparse},
        step);
  };
  {
    auto batch=test_value(ZeBatch::create(*context,16));
    test_require(!record(batch,s,0,sparse_gate),"accepted a zero stride");
    for (const uint32_t dims:{0u,63u})
      test_require(!record(batch,{s.hidden,s.heads,s.kv_heads,dims},positions/P,sparse_gate),
          "accepted rope dimensions "+std::to_string(dims));
    // A record that fails behind a gate must not leave the batch gated: the next dispatch needs no slot.
    auto full=test_value(ZeGate::create(*context,false,1));
    test_require(!record(batch,s,positions/P,full),"recorded past the gate's slots");
    const auto dense=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_bf16_decode"));
    test_ok(batch.add("dense_bf16_decode",dense.kernel,{iw/32,1,1},{128,1,1},
        {x_b,index_k,ik,ZeArg::u32(s.hidden),ZeArg::u32(iw)}));
    dense_gate.used=sparse_gate.used=0;
  }
  auto batch=test_value(ZeBatch::create(*context,16));
  test_ok(record(batch,s,positions/P,sparse_gate));
  test_ok(batch.prepare());

  std::vector<float> key_cache, value_cache, raw_keys, pooled_keys;
  uint32_t left_out=0;
  for (uint32_t p=0;p<48;++p) {
    const auto x=noise(s.hidden,1.f);
    std::memcpy(x_b.mapped(),x.data(),x.size()*sizeof(float));
    *step.data<uint32_t>()=p;
    test_ok(qwen4_qsa_open(dense_gate,sparse_gate,p,budget));
    test_ok(batch.run());
    const auto queries=mul(wq,x,2*d*s.heads);
    auto new_keys=mul(wk,x,d*s.kv_heads);
    const auto new_values=mul(wv,x,d*s.kv_heads);
    std::vector<float> normed(d*s.heads);
    for (uint32_t h=0;h<s.heads;++h) {
      const auto head=std::span(normed).subspan(h*d,d);
      std::copy_n(queries.begin()+ptrdiff_t(2*h*d),d,head.begin());
      test_ok(ref_rms_norm(head,q_norm,epsilon));
      test_ok(ref_rope(head,p,rope,base));
    }
    for (uint32_t h=0;h<s.kv_heads;++h) {
      const auto head=std::span(new_keys).subspan(h*d,d);
      test_ok(ref_rms_norm(head,k_norm,epsilon));
      test_ok(ref_rope(head,p,rope,base));
    }
    key_cache.insert(key_cache.end(),new_keys.begin(),new_keys.end());
    value_cache.insert(value_cache.end(),new_values.begin(),new_values.end());
    const auto index_key=mul_bf16(ik_w,x,iw);
    raw_keys.insert(raw_keys.end(),index_key.begin(),index_key.end());
    if ((p+1)%P==0) {
      std::vector<float> block(iw);
      test_ok(qwen4_qsa_pool(std::span<const float>(raw_keys).subspan(size_t(p+1-P)*iw,P*iw),ik_norm,p+1-P,shape,block));
      pooled_keys.insert(pooled_keys.end(),block.begin(),block.end());
    }
    const std::string at=" at position "+std::to_string(p);
    std::vector<uint32_t> list;
    if (qwen4_qsa_selects(p,shape)) {
      auto query=mul_bf16(iq_w,x,ih*iw);
      test_ok(qwen4_qsa_query(query,iq_norm,p,shape));
      std::vector<float> want((p+1)/P);
      test_ok(qwen4_qsa_scores(query,std::span<const float>(pooled_keys).first(want.size()*iw),shape,want));
      const std::span<const float> got(scores.data<float>(),want.size());
      close("scores"+at,got,want,1e-3);
      list=test_value(qwen4_qsa_cells(got,p,shape));
      const uint32_t* cell=cells.data<uint32_t>();
      test_require(cell[0]==list.size() && std::equal(list.begin(),list.end(),cell+1),"cells"+at);
      left_out+=list.size()<p+1;
    } else {
      list=test_value(qwen4_qsa_cells({},p,shape));
    }
    std::vector<float> gathered_keys, gathered_values, attended(normed.size());
    const size_t row=size_t(s.kv_heads)*d;
    for (const uint32_t c:list) {
      gathered_keys.insert(gathered_keys.end(),key_cache.begin()+ptrdiff_t(c*row),key_cache.begin()+ptrdiff_t((c+1)*row));
      gathered_values.insert(gathered_values.end(),value_cache.begin()+ptrdiff_t(c*row),
          value_cache.begin()+ptrdiff_t((c+1)*row));
    }
    test_ok(ref_attend(normed,gathered_keys,gathered_values,s.heads,s.kv_heads,d,attended));
    for (size_t i=0;i<attended.size();++i) attended[i]/=1.f+std::exp(-queries[2*(i/d)*d+d+i%d]);
    close("attended"+at,{out.data<float>(),attended.size()},attended,2e-4);
    const auto y=mul(wo,attended,s.hidden);
    close("output"+at,{y_b.data<float>(),y.size()},y,2e-4);
  }
  test_require(left_out>20,"the selecting tokens leave cells out");
}
