// Eight consecutive token positions exercise every remainder of the eight-row value loop.
// Compare merged results with CPU attention over decoded KV and vision partials
// with FP32 attention over the same rounded rows, including empty runs.
#include "reference/base/ops.hpp"
#include "reference/kv_nvfp4.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <random>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t kv=2, heads=16, d=256, positions=152, tokens=8, runs=8, row=1+positions;
constexpr size_t partial=size_t(heads)*runs*(d+2), row_bytes=qwen4_nvfp4_bytes(d);

template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
ZeBuffer zeros(ZeContext& context, size_t bytes) {
  auto buffer=test_value(ZeBuffer::create(context,bytes));
  std::memset(buffer.mapped(),0,bytes);
  return buffer;
}
void close(const std::string& what, std::span<const float> got, std::span<const float> want, double tolerance) {
  double largest=0, scale=1;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(largest<=tolerance*scale,what+": differs by "+std::to_string(largest));
}
// One token's attention output from its runs' partials, joined as attn_merge does (without its gate).
std::vector<float> merged(const float* partials) {
  std::vector<float> out(size_t(heads)*d);
  for (uint32_t h=0;h<heads;++h) {
    const float* at=partials+size_t(h)*runs*(d+2);
    double peak=-INFINITY, total=0;
    for (uint32_t s=0;s<runs;++s) peak=std::max(peak,double(at[s*(d+2)+d]));
    std::vector<double> sums(d);
    for (uint32_t s=0;s<runs;++s) {
      const float* run=at+s*(d+2);
      if (run[d]==-INFINITY) continue;
      const double scale=std::exp(double(run[d])-peak);
      total+=scale*run[d+1];
      for (uint32_t c=0;c<d;++c) sums[c]+=scale*run[c];
    }
    for (uint32_t c=0;c<d;++c) out[h*d+c]=float(sums[c]/total);
  }
  return out;
}
// Every E2M1 code under every scale byte, against the CPU decode, bit for bit. One visible key has weight 1, so a
// token's output is that position's value row: 8 key heads hold the 128 scale bytes 0x00..0x7F (NaN), each over a
// group with all 16 codes. The dual kernels read the row from the private tail (boundary 0) and from the prefix (1).
void exhaustive_decode(ZeContext& context, const char* directory) {
  constexpr uint32_t kvs=8, all=8*kvs;
  std::vector<uint8_t> value_rows(kvs*row_bytes), key_rows(kvs*row_bytes,0), unused(kvs*row_bytes,0x7F);
  std::vector<float> want(size_t(kvs)*d);
  for (uint32_t h=0;h<kvs;++h) {
    uint8_t* bytes=value_rows.data()+h*row_bytes;
    for (uint32_t i=0;i<d/2;++i) bytes[i]=uint8_t((2*i%16)|((2*i+1)%16)<<4);
    for (uint32_t g=0;g<d/16;++g) bytes[d/2+g]=uint8_t(h*(d/16)+g);
    std::fill_n(key_rows.data()+h*row_bytes+d/2,d/16,uint8_t(0x38));
    test_ok(qwen4_nvfp4_load(std::span<const uint8_t>(bytes,row_bytes),std::span(want).subspan(h*d,d)));
  }
  const auto q=zeros(context,size_t(all)*d*4), step=zeros(context,16);
  const auto k=upload(context,key_rows), v=upload(context,value_rows), poison=upload(context,unused);
  const auto cells=upload(context,std::vector<uint32_t>{1,0});
  const auto u=[](uint32_t x) { return ZeArg::u32(x); };
  const auto check=[&](const std::string& name, uint32_t boundary, bool dual, bool listed) {
    auto kernel=test_value(Qwen4ZeKernel::load(context,directory,name.c_str()));
    auto partials=zeros(context,size_t(all)*runs*(d+2)*4);
    const auto& pk=dual && !boundary?poison:k;
    const auto& pv=dual && !boundary?poison:v;
    const auto& tk=boundary?poison:k;
    const auto& tv=boundary?poison:v;
    auto batch=test_value(ZeBatch::create(context,1));
    const std::array<uint32_t,3> grid{kvs,1,runs}, group{128,1,1};
    if (dual && listed)
      test_ok(batch.add("dual",kernel.kernel,grid,group,{q,partials,pk,pv,tk,tv,u(boundary),u(1),cells,u(2),u(kvs)}));
    else if (dual)
      test_ok(batch.add("dual",kernel.kernel,grid,group,{q,partials,pk,pv,tk,tv,u(boundary),u(1),step,u(kvs)}));
    else if (listed) test_ok(batch.add("single",kernel.kernel,grid,group,{q,partials,k,v,cells,u(2),u(kvs)}));
    else test_ok(batch.add("single",kernel.kernel,grid,group,{q,partials,k,v,step,u(kvs)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (uint32_t h=0;h<all;++h) {
      const float* at=partials.data<float>()+size_t(h)*runs*(d+2);
      test_require(at[d]==0.f && at[d+1]==1.f,name+": one key has peak 0 and total 1");
      for (uint32_t c=0;c<d;++c) {
        // -0 sums to +0; NaN payloads do not matter.
        const float expected=want[size_t(h/8)*d+c];
        test_require(std::isnan(expected)?std::isnan(at[c]):at[c]==expected,
            name+" decodes scale byte "+std::to_string(h/8*(d/16)+c/16)+" code "+std::to_string(c%16)+
            " as "+std::to_string(at[c])+", the CPU as "+std::to_string(expected));
      }
    }
  };
  for (const char* name:{"attn_g8_nvfp4","vision_attn_g8_rows8_nvfp4"}) check(name,0,false,false);
  for (const char* name:{"attn_qsa_nvfp4","vision_attn_qsa_rows8_nvfp4"}) check(name,0,false,true);
  for (const uint32_t boundary:{0u,1u}) {
    check("attn_g8_dual_nvfp4",boundary,true,false);
    check("attn_qsa_dual_nvfp4",boundary,true,true);
  }
}
}  // namespace

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_kv_attn_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  exhaustive_decode(*context,argv[1]);
  auto dense=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_g8_nvfp4"));
  auto listed=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_qsa_nvfp4"));
  test_require(dense.kernel.info().spill_bytes==0 && listed.kernel.info().spill_bytes==0,"the NVFP4 attention spills");
  std::mt19937 rng(11);
  std::uniform_real_distribution<float> unit(-1.f,1.f), exponent(-12.f,1.f);
  // Every row of keys and values ([position][kv head][d]) stored on the CPU, and the values it loads back.
  std::vector<uint8_t> packed_keys(size_t(positions)*kv*row_bytes), packed_values(packed_keys.size());
  std::vector<float> keys(size_t(positions)*kv*d), values(keys.size());
  for (auto [packed,loaded]:{std::pair{&packed_keys,&keys},std::pair{&packed_values,&values}})
    for (size_t r=0;r<size_t(positions)*kv;++r) {
      std::vector<float> x(d);
      for (size_t g=0;g<d/16;++g) {
        const float scale=std::exp2(std::floor(exponent(rng)));
        for (size_t i=0;i<16;++i) x[g*16+i]=qwen4_bf16(scale*unit(rng));
      }
      const std::span<uint8_t> out(packed->data()+r*row_bytes,row_bytes);
      test_ok(qwen4_nvfp4_store(x,out));
      test_ok(qwen4_nvfp4_load(out,std::span(*loaded).subspan(r*d,d)));
    }
  std::vector<float> query(size_t(tokens)*heads*d);
  for (float& x:query) x=4*unit(rng);
  const auto q=upload(*context,query), k=upload(*context,packed_keys), v=upload(*context,packed_values);
  std::vector<uint32_t> steps;
  for (uint32_t t=0;t<tokens;++t) steps.insert(steps.end(),{positions-tokens+t,1,0,0});
  const auto step=upload(*context,steps);
  // Cell rows: first every position up to the token, then every third position and a growing contiguous tail.
  std::vector<uint32_t> every(size_t(tokens)*row), sparse(size_t(tokens)*row);
  std::vector<std::vector<uint32_t>> picked(tokens);
  for (uint32_t t=0;t<tokens;++t) {
    const uint32_t p=positions-tokens+t;
    every[t*row]=p+1;
    for (uint32_t c=0;c<=p;++c) every[t*row+1+c]=c;
    for (uint32_t c=0;c<=p;++c) if (c%3==0 || c>=positions-tokens) picked[t].push_back(c);
    sparse[t*row]=uint32_t(picked[t].size());
    std::copy(picked[t].begin(),picked[t].end(),sparse.begin()+t*row+1);
  }
  const auto all_cells=upload(*context,every), some_cells=upload(*context,sparse);
  auto plain=zeros(*context,tokens*partial*4), over_all=zeros(*context,tokens*partial*4),
       over_some=zeros(*context,tokens*partial*4);
  const auto u=[](uint32_t x) { return ZeArg::u32(x); };
  auto batch=test_value(ZeBatch::create(*context,3));
  test_ok(batch.add("attn_g8_nvfp4",dense.kernel,{kv,tokens,runs},{128,1,1},{q,plain,k,v,step,u(kv)}));
  test_ok(batch.add("attn_qsa_nvfp4",listed.kernel,{kv,tokens,runs},{128,1,1},{q,over_all,k,v,all_cells,u(row),u(kv)}));
  test_ok(batch.add("attn_qsa_nvfp4",listed.kernel,{kv,tokens,runs},{128,1,1},
      {q,over_some,k,v,some_cells,u(row),u(kv)}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  test_require(std::memcmp(plain.mapped(),over_all.mapped(),tokens*partial*4)==0,
      "attn_qsa_nvfp4 over every cell equals attn_g8_nvfp4");
  for (uint32_t live : {1u,3u,7u}) {
    std::vector<float> guarded(tokens*partial,-777.f);
    std::fill_n(guarded.data(),size_t(live)*partial,0.f);
    auto shorter=upload(*context,guarded);
    auto check=test_value(ZeBatch::create(*context,1));
    test_ok(check.add("attn_g8_nvfp4",dense.kernel,{kv,live,runs},{128,1,1},{q,shorter,k,v,step,u(kv)}));
    test_ok(check.prepare());
    test_ok(check.run());
    test_require(!std::memcmp(plain.mapped(),shorter.mapped(),size_t(live)*partial*4),"dense partial prefix changed");
    auto* tail=shorter.data<float>()+size_t(live)*partial;
    test_require(std::all_of(tail,shorter.data<float>()+guarded.size(),[](float x){return x==-777.f;}),
                 "dense partial prefix overran output");
  }
  // The vision decoder preserves the FP32 dot-product order after KV rounding.
  // Compare all partials, including the empty runs and the last short chunk.
  const auto full_k=upload(*context,keys), full_v=upload(*context,values);
  for (bool sparse_mode:{false,true}) {
    auto fp=test_value(Qwen4ZeKernel::load(*context,argv[1],sparse_mode?"attn_qsa":"attn_g8"));
    auto vision=test_value(Qwen4ZeKernel::load(*context,argv[1],
        sparse_mode?"vision_attn_qsa_rows8_nvfp4":"vision_attn_g8_rows8_nvfp4"));
    const auto& info=vision.kernel.info();
    test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
                 "packed vision attention needs SIMD8 and no scratch");
    auto expected=zeros(*context,tokens*partial*4), actual=zeros(*context,tokens*partial*4);
    auto compare=test_value(ZeBatch::create(*context,2));
    for (bool packed:{false,true}) {
      auto& kernel=packed?vision.kernel:fp.kernel;
      auto& result=packed?actual:expected;
      const auto& key=packed?k:full_k;
      const auto& value=packed?v:full_v;
      if (sparse_mode)
        test_ok(compare.add("sparse",kernel,{kv,tokens,runs},{128,1,1},{q,result,key,value,some_cells,u(row),u(kv)}));
      else
        test_ok(compare.add("dense",kernel,{kv,tokens,runs},{128,1,1},{q,result,key,value,step,u(kv)}));
    }
    test_ok(compare.prepare());
    test_ok(compare.run());
    test_require(!std::memcmp(expected.mapped(),actual.mapped(),actual.size()),
                 sparse_mode?"vision sparse order changed":"vision dense order changed");
  }
  const size_t width=size_t(kv)*d;
  for (uint32_t t=0;t<tokens;++t) {
    const uint32_t p=positions-tokens+t;
    const std::span<const float> token_query(query.data()+size_t(t)*heads*d,size_t(heads)*d);
    std::vector<float> out(size_t(heads)*d);
    test_ok(ref_attend(token_query,std::span<const float>(keys).first((p+1)*width),
        std::span<const float>(values).first((p+1)*width),heads,kv,d,out));
    close("dense attention at position "+std::to_string(p),merged(plain.data<float>()+t*partial),out,2e-4);
    std::vector<float> chosen_keys, chosen_values;
    for (const uint32_t c:picked[t]) {
      chosen_keys.insert(chosen_keys.end(),keys.begin()+ptrdiff_t(c*width),keys.begin()+ptrdiff_t((c+1)*width));
      chosen_values.insert(chosen_values.end(),values.begin()+ptrdiff_t(c*width),values.begin()+ptrdiff_t((c+1)*width));
    }
    test_ok(ref_attend(token_query,chosen_keys,chosen_values,heads,kv,d,out));
    close("sparse attention at position "+std::to_string(p),merged(over_some.data<float>()+t*partial),out,2e-4);
  }
}
