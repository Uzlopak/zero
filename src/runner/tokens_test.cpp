// The verify trunk's m-token kernels against their one-token decode kernels, run once per token: the
// results must be bit-identical, so a verified token equals the one plain decoding would choose.
#include "layers/dense.hpp"
#include "layers/hc.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <functional>

namespace {
using namespace zero;
constexpr uint32_t widths[]{1,2,3,4,5,6,7,8};
using Record=std::function<void(ZeBatch&, const ZeArg& x, const ZeArg& y)>;

// `one` records a token's decode dispatch, `all` the m-token one; x is m rows of k, y m rows of n.
void same(ZeContext& context, const std::string& what, uint32_t k, uint32_t n, uint32_t m, std::mt19937& rng,
          const Record& one, const std::function<void(ZeBatch&, const ZeBuffer&, const ZeBuffer&)>& all) {
  const auto x=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*k,1.f));
  auto apart=test_value(ZeBuffer::create(context,size_t(m)*n*4));
  auto together=test_value(ZeBuffer::create(context,size_t(m)*n*4+64));
  for (size_t i=0;i<together.size()/4;++i) together.data<float>()[i]=-777.f;
  auto batch=test_value(ZeBatch::create(context,m+1));
  for (uint32_t t=0;t<m;++t) one(batch,ZeArg(x,size_t(t)*k*4),ZeArg(apart,size_t(t)*n*4));
  all(batch,x,together);
  test_ok(batch.prepare());
  test_ok(batch.run());
  for (size_t i=0;i<size_t(m)*n;++i) {
    if (std::memcmp(apart.data<float>()+i,together.data<float>()+i,4))
      test_require(false,what+" m="+std::to_string(m)+": token "+std::to_string(i/n)+" row "+std::to_string(i%n)+
          " "+std::to_string(together.data<float>()[i])+" != "+std::to_string(apart.data<float>()[i]));
  }
  for (size_t i=size_t(m)*n;i<together.size()/4;++i) test_require(together.data<float>()[i]==-777.f,what+" wrote past y");
}

// dense_<format> against dense_<format>_m8 on random blocks (rows that are not a multiple of 16 included).
// Q5_K sends rows from `split` onward to a second buffer.
void dense(ZeContext& context, const std::string& directory, GgufType type, std::mt19937& rng) {
  const std::string name=test_value(qwen4_ze_kernel(type));
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,name.c_str()));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,(name+"_m8").c_str()));
  const auto& info=all.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
               name+"_m8 requires spill-free SIMD8 with 128 GRFs");
  const size_t block=test_value(qwen4_ze_block_bytes(type));
  const size_t scale=type==GgufType::Q6_K?208:0;
  const bool q5k=type==GgufType::Q5_K;
  for (const auto& [k,n]:{std::pair{256u,19u},{768u,33u},{2048u,64u}}) {
    const size_t raw_row=test_value(gguf_row_bytes(type,k));
    const auto raw=qwen4_test_blocks(rng,n*(k/256),raw_row/(k/256),{scale},0.001f);
    // Exercise a dword-aligned weight view whose byte offset crosses a page.
    const size_t prefix=q5k && n==33?4100:0;
    const size_t bytes=n*(k/256)*block;
    auto storage=test_value(ZeBuffer::create(context,prefix+bytes));
    test_ok(qwen4_ze_pack(type,raw,{storage.data<uint8_t>()+prefix,bytes}));
    const ZeArg weights(storage,prefix);
    const auto best=test_value(ZeBuffer::create(context,8*8));   // Q6_K: each token's best score, tested with the heads
    const auto u=[](uint32_t v) { return ZeArg::u32(v); };
    for (const uint32_t m:widths) {
      same(context,name+" k="+std::to_string(k),k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) { test_ok(qwen4_ze_dense(b,one.kernel,x,weights,y,k,n)); },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            if (q5k) test_ok(b.add(name+"_m8",all.kernel,{(n+15)/16,1,1},{128,1,1},{x,weights,y,y,u(k),u(n),u(n),u(m)}));
            else test_ok(b.add(name+"_m8",all.kernel,{(n+15)/16,1,1},{128,1,1},{x,weights,y,u(k),u(n),u(m),best}));
          });
      if (!q5k) continue;
      // The split: rows below it in y, the rest in z, each m rows; together the unsplit result.
      const uint32_t split=n/2+3;
      // Exercise unaligned and page-crossing activation views ending at the last live token.
      const size_t offset=m%2?1:1027;
      auto x=qwen4_test_upload(context,qwen4_test_noise(rng,offset+size_t(m)*k,1.f));
      const ZeArg input(x,offset*sizeof(float));
      auto whole=test_value(ZeBuffer::create(context,size_t(m)*n*4));
      auto y=qwen4_test_upload(context,std::vector<float>(size_t(m)*split+1,-777.f));
      auto z=qwen4_test_upload(context,std::vector<float>(size_t(m)*(n-split)+1,-777.f));
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(qwen4_ze_dense(batch,one.kernel,ZeArg(x,(offset+size_t(t)*k)*4),weights,ZeArg(whole,size_t(t)*n*4),k,n));
      test_ok(batch.add(name+"_m8",all.kernel,{(n+15)/16,1,1},{128,1,1},{input,weights,y,z,u(k),u(n),u(split),u(m)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_require(y.data<float>()[size_t(m)*split]==-777.f && z.data<float>()[size_t(m)*(n-split)]==-777.f,
                   name+"_m8 wrote past a split output");
      for (uint32_t t=0;t<m;++t)
        for (uint32_t row=0;row<n;++row) {
          const float want=whole.data<float>()[t*n+row];
          const float got=row<split?y.data<float>()[t*split+row]:z.data<float>()[t*(n-split)+row-split];
          test_require(std::memcmp(&want,&got,4)==0,
              name+"_m8 split: token "+std::to_string(t)+" row "+std::to_string(row));
        }
    }
  }
}
// The delta net's projection on interleaved weights, each token against dense_q5k on the same rows as stored.
void gdn_projection(ZeContext& context,const std::string& directory,std::mt19937& rng) {
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k"));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k_gdn_verify"));
  const auto& info=all.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
               "dense_q5k_gdn_verify requires spill-free SIMD8 with 128 GRFs");
  const auto u=ZeArg::u32;
  for (const auto& [k,n]:{std::pair{256u,24u},{768u,40u},{2048u,192u}}) {
    const auto raw=qwen4_test_blocks(rng,n*(k/256),176,{0,2},0.001f);
    const size_t prefix=n==40?4100:0;  // a dword-aligned weight view across a page
    auto rows=test_value(ZeBuffer::create(context,raw.size()));
    auto mixed=test_value(ZeBuffer::create(context,prefix+raw.size()));
    test_ok(qwen4_ze_pack(GgufType::Q5_K,raw,{rows.data<uint8_t>(),raw.size()}));
    test_ok(qwen4_ze_interleave_q5k(raw,n,k,{mixed.data<uint8_t>()+prefix,raw.size()}));
    const uint32_t split=n/2+3;
    for (const uint32_t m:widths) {
      const size_t offset=m%2?1:1027;
      const auto x=qwen4_test_upload(context,qwen4_test_noise(rng,offset+size_t(m)*k,1.f));
      auto want=test_value(ZeBuffer::create(context,size_t(m)*n*4));
      auto y=qwen4_test_upload(context,std::vector<float>(size_t(m)*split+1,-777.f));
      auto z=qwen4_test_upload(context,std::vector<float>(size_t(m)*(n-split)+1,-777.f));
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(qwen4_ze_dense(batch,one.kernel,ZeArg(x,(offset+size_t(t)*k)*4),rows,ZeArg(want,size_t(t)*n*4),k,n));
      test_ok(batch.add("projection",all.kernel,{(n+15)/16,1,1},{128,1,1},
          {ZeArg(x,offset*4),ZeArg(mixed,prefix),y,z,u(k),u(n),u(split),u(m)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_require(y.data<float>()[size_t(m)*split]==-777.f && z.data<float>()[size_t(m)*(n-split)]==-777.f,
                   "dense_q5k_gdn_verify wrote past an output");
      for (uint32_t t=0;t<m;++t) {
        const float* whole=want.data<float>()+size_t(t)*n;
        test_require(!std::memcmp(whole,y.data<float>()+size_t(t)*split,split*4) &&
                     !std::memcmp(whole+split,z.data<float>()+size_t(t)*(n-split),(n-split)*4),
                     "dense_q5k_gdn_verify differs at token "+std::to_string(t)+" of "+std::to_string(m));
      }
    }
  }
}
// The EH input has a shared embedding followed by a different residual in each stream.
void shared_embedding(ZeContext& context,const std::string& directory,std::mt19937& rng) {
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k"));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k_m8"));
  const auto u=ZeArg::u32;
  for (const uint32_t h:{256u,2048u}) {
    const uint32_t k=2*h,n=33;
    const auto raw=qwen4_test_blocks(rng,n*(k/256),176,{0,2},0.001f);
    auto weights=test_value(ZeBuffer::create(context,raw.size()));
    test_ok(qwen4_ze_pack(GgufType::Q5_K,raw,{weights.data<uint8_t>(),weights.size()}));
    for (const uint32_t m:widths) {
      auto joined=qwen4_test_noise(rng,m*k,1.f);
      for (uint32_t t=1;t<m;++t) std::copy_n(joined.begin(),h,joined.begin()+t*k);
      const auto original=qwen4_test_upload(context,joined);
      // Poison the redundant copies so reading them independently cannot pass.
      for (uint32_t t=1;t<m;++t) std::fill_n(joined.begin()+t*k,h,123.f);
      const auto input=qwen4_test_upload(context,joined);
      auto want=test_value(ZeBuffer::create(context,m*n*4));
      auto got=qwen4_test_upload(context,std::vector<float>(m*n+1,-777.f));
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(qwen4_ze_dense(batch,one.kernel,ZeArg(original,t*k*4),weights,ZeArg(want,t*n*4),k,n));
      test_ok(batch.add("eh_proj",all.kernel,{(n+15)/16,1,1},{128,1,1},
          {input,weights,got,got,u(k),u(n),u(n),u(m|qwen4_shared_embedding)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_require(std::memcmp(want.mapped(),got.mapped(),want.size())==0,"EH differs from scalar projections");
      test_require(got.data<float>()[m*n]==-777.f,"EH wrote past the final stream");
    }
  }
}
// dense_bf16_decode per token against dense_bf16_verify (the engram and indexer projections of every verify row at once), 1 to 8 tokens, odd row counts too.
void bf16(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,"dense_bf16_decode"));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,"dense_bf16_verify"));
  test_require(all.kernel.info().spill_bytes==0,"dense_bf16_verify spills");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  for (const auto& [k,n]:{std::pair{64u,33u},{2048u,128u},{2048u,2048u}}) {
    // BF16 weights: the high half of random floats.
    const auto floats=qwen4_test_noise(rng,size_t(n)*k,0.5f);
    std::vector<uint16_t> halves(floats.size());
    for (size_t i=0;i<floats.size();++i) halves[i]=uint16_t(std::bit_cast<uint32_t>(floats[i])>>16);
    const auto weights=qwen4_test_upload(context,halves);
    for (uint32_t m=1;m<=8;++m)
      same(context,"dense_bf16_decode k="+std::to_string(k)+" n="+std::to_string(n),k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("dense_bf16_decode",one.kernel,{(n+31)/32,1,1},{128,1,1},{x,weights,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("dense_bf16_verify",all.kernel,{(n+31)/32,1,1},{128,1,1},{x,weights,y,u(k),u(n),u(m)}));
          });
  }
}
void identical(const std::string& what, const ZeBuffer& apart, const ZeBuffer& together, size_t count) {
  for (size_t i=0;i<count;++i)
    if (std::memcmp(apart.data<float>()+i,together.data<float>()+i,4))
      test_require(false,what+": value "+std::to_string(i)+" "+std::to_string(together.data<float>()[i])+" != "+
          std::to_string(apart.data<float>()[i]));
}

// The head's down matrix has the 256 rank rows and no gate rows: one group less than the layers' 260.
void head_rows(ZeContext& context, const Qwen4ZeKernel& one, const Qwen4ZeKernel& many) {
  std::mt19937 rng(31);
  const auto u=ZeArg::u32;
  constexpr uint32_t rows=256, width=2048, total=4*width;
  std::vector<uint32_t> words(size_t(rows)*total/4);
  for (auto& v:words) v=uint32_t(rng());
  std::vector<_Float16> scales(size_t(rows)*total/32);
  for (auto& v:scales) v=_Float16(0.0005f*float(1+rng()%5));
  const auto q=qwen4_test_upload(context,words), s=qwen4_test_upload(context,scales);
  const auto w=qwen4_test_upload(context,qwen4_test_noise(rng,total,1.f));
  const auto scale=ZeArg::f32(.25f), eps=ZeArg::f32(1e-6f);
  for (const uint32_t m:widths) {
    const auto x=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*total,2.f));
    const auto out=[&](size_t stride) { return qwen4_test_upload(context,std::vector<float>((m+1)*stride,-777.f)); };
    auto a=out(rows),b=out(rows),na=out(4),nb=out(4);
    auto batch=test_value(ZeBatch::create(context,m+1));
    for (uint32_t t=0;t<m;++t)
      test_ok(batch.add("one",one.kernel,{rows/8,1,1},{64,1,1},
          {ZeArg(x,size_t(t)*total*4),w,q,s,ZeArg(a,size_t(t)*rows*4),ZeArg(na,size_t(t)*16),
           u(width),u(rows),u(rows),scale,eps}));
    test_ok(batch.add("many",many.kernel,{rows/16,1,1},{128,1,1},{x,w,q,s,b,nb,u(width),u(rows),u(rows),scale,eps,u(m)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    identical("head HC norms m="+std::to_string(m),na,nb,size_t(m+1)*4);
    identical("head HC rows m="+std::to_string(m),a,b,size_t(m+1)*rows);
  }
}

// hc_down_decode and hc_up_q6k per token against hc_down_verify and hc_up_q6k_m8, at the model's shape.
void hyper(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  constexpr uint32_t streams=4, width=2048, total=streams*width, rank=256, n=rank+streams;
  const auto down=test_value(Qwen4ZeKernel::load(context,directory,"hc_down_decode"));
  const auto down_m=test_value(Qwen4ZeKernel::load(context,directory,"hc_down_verify"));
  const auto up=test_value(Qwen4ZeKernel::load(context,directory,"hc_up_q6k"));
  const auto up_m=test_value(Qwen4ZeKernel::load(context,directory,"hc_up_q6k_m8"));
  head_rows(context,down,down_m);
  for (const auto* k:{&down,&up,&down_m,&up_m}) {
    const auto& info=k->kernel.info();
    // The down kernels run on the matrix unit with 256 GRFs.
    const uint32_t registers=k==&down || k==&down_m?256:128;
    test_require(info.subgroup_size==8 && info.registers==registers && !info.spill_bytes && !info.private_bytes,
                 "expected spill-free SIMD8 HC kernels: down with 256 GRFs, up with 128");
  }
  constexpr uint32_t columns=8;
  test_require(up_m.kernel.info().local_bytes==8u*streams*columns*sizeof(float),
               "HC up SLM must hold one eight-column gate tile per stream and token");
  std::vector<uint32_t> words(size_t(n)*total/4);
  for (auto& v:words) v=uint32_t(rng());
  std::vector<_Float16> scales(size_t(n)*total/32);
  for (auto& v:scales) v=_Float16(0.0005f*float(1+rng()%5));
  const auto q8=qwen4_test_upload(context,words), q8_scales=qwen4_test_upload(context,scales);
  const auto norm=qwen4_test_upload(context,qwen4_test_noise(rng,total,1.f));
  const auto raw=qwen4_test_blocks(rng,total,210,{208},0.002f);
  auto q6=test_value(ZeBuffer::create(context,size_t(total)*212));
  test_ok(qwen4_ze_pack(GgufType::Q6_K,raw,{q6.data<uint8_t>(),q6.size()}));
  for (const uint32_t m:widths) {
    const auto residual=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*total,2.f));
    const auto make=[&](size_t floats) { return test_value(ZeBuffer::create(context,floats*4)); };
    const auto guarded=[&](size_t stride) {
      auto out=make((m+1)*stride);
      std::fill_n(out.data<float>(),(m+1)*stride,-777.f);
      return out;
    };
    auto low=guarded(n), low_m=guarded(n), norms=guarded(streams), norms_m=guarded(streams);
    auto mixed=guarded(width), mixed_m=guarded(width);
    auto batch=test_value(ZeBatch::create(context,2*m+2));
    const auto u=[](uint32_t v) { return ZeArg::u32(v); };
    for (uint32_t t=0;t<m;++t)
      test_ok(batch.add("hc_down_decode",down.kernel,{qwen4_ze_hc_down_groups(n,8),1,1},{64,1,1},
          {ZeArg(residual,size_t(t)*total*4),norm,q8,q8_scales,ZeArg(low,size_t(t)*n*4),ZeArg(norms,size_t(t)*streams*4),
           u(width),u(n),u(rank),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)}));
    test_ok(batch.add("hc_down_verify",down_m.kernel,{qwen4_ze_hc_down_groups(n,16),1,1},{128,1,1},
        {residual,norm,q8,q8_scales,low_m,norms_m,u(width),u(n),u(rank),ZeArg::f32(0.25f),ZeArg::f32(1e-6f),u(m)}));
    // Both up kernels read the same (per-token) low rows and norms.
    for (uint32_t t=0;t<m;++t)
      test_ok(batch.add("hc_up_q6k",up.kernel,{width/32,1,1},{128,1,1},
          {ZeArg(low,size_t(t)*n*4),q6,ZeArg(residual,size_t(t)*total*4),norm,ZeArg(norms,size_t(t)*streams*4),
           ZeArg(mixed,size_t(t)*width*4),u(width)}));
    test_ok(batch.add("hc_up_q6k_m8",up_m.kernel,{width/columns,1,1},{128,1,1},
        {low,q6,residual,norm,norms,mixed_m,u(width),u(n),u(m)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const std::string at=" m="+std::to_string(m);
    identical("hc_down_verify"+at,low,low_m,size_t(m)*n);
    identical("hc_down_verify norms"+at,norms,norms_m,size_t(m)*streams);
    identical("hc_up_q6k_m8"+at,mixed,mixed_m,size_t(m)*width);
    const auto check_tail=[&](const ZeBuffer& out,size_t stride,const char* name) {
      const auto* tail=out.data<float>()+m*stride;
      test_require(std::all_of(tail,tail+stride,[](float x) { return x==-777.f; }),
                   std::string(name)+" wrote an inactive token"+at);
    };
    check_tail(low,n,"single HC down");
    check_tail(norms,streams,"single HC norms");
    check_tail(mixed,width,"single HC up");
    check_tail(low_m,n,"HC down");
    check_tail(norms_m,streams,"HC norms");
    check_tail(mixed_m,width,"HC up");
  }
}
// The shared router uses one matrix row, with the result in word zero of each 16-word gate row.
void shared_router(ZeContext& context, const std::string& directory) {
  const auto scalar=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_block"));
  const auto router=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_m8"));
  const auto u=ZeArg::u32;
  std::mt19937 rng(936);
  for (const uint32_t k:{128u,144u,2048u,4096u}) {
    const auto weights=qwen4_test_upload(context,qwen4_test_noise(rng,k,0.01f));
    for (const uint32_t m:widths) {
      const auto x=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(k)*m,1.f));
      for (const uint32_t stride:{1u,16u}) {
        const std::vector<float> guard(size_t(m+1)*stride,-777.f);
        auto want=qwen4_test_upload(context,guard), got=qwen4_test_upload(context,guard);
        auto batch=test_value(ZeBatch::create(context,m+1));
        for (uint32_t t=0;t<m;++t)
          test_ok(batch.add("shared_gate",scalar.kernel,{1,1,1},{128,1,1},
              {ZeArg(x,size_t(t)*k*4),weights,ZeArg(want,size_t(t)*stride*4),u(k),u(1)}));
        test_ok(batch.add("shared_router_m",router.kernel,{1,1,1},{128,1,1},{x,weights,got,u(m),u(k),u(1),u(stride)}));
        test_ok(batch.prepare());
        test_ok(batch.run());
        identical("shared router k="+std::to_string(k)+" m="+std::to_string(m),want,got,guard.size());
      }
    }
  }
}
// dense_proj_q8_m8 against dense_proj_q8 (Q8_0), and the prompt path's moe_router_batch and the verify
// trunk's moe_router_m8 against moe_router_block (FP32), per token.
void batched(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  const auto proj=test_value(Qwen4ZeKernel::load(context,directory,"dense_proj_q8"));
  const auto proj_m=test_value(Qwen4ZeKernel::load(context,directory,"dense_proj_q8_m8"));
  const auto& projection=proj_m.kernel.info();
  test_require(projection.subgroup_size==16 && projection.registers==128 && !projection.spill_bytes &&
               !projection.private_bytes,"Q8 verification register usage");
  // The verify trunk's projection of the shared expert's down matrix (512 channels): 32 rows a group of 64.
  const auto proj_down=test_value(Qwen4ZeKernel::load(context,directory,"shared_down_verify"));
  const auto& down=proj_down.kernel.info();
  test_require(down.subgroup_size==8 && down.registers==256 && !down.spill_bytes && !down.private_bytes,
               "shared down register usage");
  const auto block=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_block"));
  const auto router=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_batch"));
  const auto router_m=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_m8"));
  for (const auto* kernel:{&block,&router,&router_m}) {
    const auto& info=kernel->kernel.info();
    test_require(info.subgroup_size==16 && info.registers==128 && !info.spill_bytes && !info.private_bytes,"router register usage");
  }
  const auto u=ZeArg::u32;
  for (const auto& [k,n]:{std::pair{128u,1u},{384u,17u},{2048u,256u}}) {
    std::vector<uint16_t> high;
    std::vector<uint32_t> words;
    for (float value:qwen4_test_noise(rng,size_t(k)*n,0.05f)) {
      words.push_back(std::bit_cast<uint32_t>(value)&0xffff0000u);
      high.push_back(uint16_t(words.back()>>16));
    }
    const auto full=qwen4_test_upload(context,words), compact=qwen4_test_upload(context,high);
    const uint32_t stride=n==1?16:n, encoded=n|0x80000000u;
    std::vector<uint32_t> counts(std::begin(widths),std::end(widths));
    counts.push_back(13);  // A second, partial prefill tile.
    for (uint32_t m:counts) {
      auto x=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*k,1.f));
      const auto output=[&] { return qwen4_test_upload(context,std::vector<float>(size_t(m+1)*stride,-777.f)); };
      auto expected=output(),prompt=output(),verify=output(),decode=output();
      auto batch=test_value(ZeBatch::create(context,2*m+2));
      for (uint32_t t=0;t<m;++t) {
        const ZeArg input(x,size_t(t)*k*4);
        const size_t at=size_t(t)*stride*4;
        test_ok(batch.add("full",block.kernel,{(n+15)/16,1,1},{128,1,1},
                          {input,full,ZeArg(expected,at),u(k),u(n)}));
        test_ok(batch.add("compact",block.kernel,{(n+15)/16,1,1},{128,1,1},
                          {input,compact,ZeArg(decode,at),u(k),u(encoded)}));
      }
      test_ok(batch.add("prompt",router.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},
                        {x,compact,prompt,u(m),u(k),u(encoded),u(stride)}));
      if (m<=8) test_ok(batch.add("verify",router_m.kernel,{(n+15)/16,1,1},{128,1,1},
                                  {x,compact,verify,u(m),u(k),u(encoded),u(stride)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string shape=" k="+std::to_string(k)+" m="+std::to_string(m);
      identical("compact decode"+shape,expected,decode,expected.size()/4);
      identical("compact prefill"+shape,expected,prompt,expected.size()/4);
      if (m<=8) identical("compact verify"+shape,expected,verify,expected.size()/4);
    }
  }
  for (const auto& [k,n]:{std::pair{2048u,72u},{4096u,40u},{320u,17u},{512u,32u},{256u,24u}}) {
    std::vector<uint32_t> words(size_t(n)*k/4);
    for (auto& v:words) v=uint32_t(rng());
    std::vector<_Float16> scales(size_t(n)*k/32);
    for (auto& v:scales) v=_Float16(0.0005f*float(1+rng()%5));
    const auto q8=qwen4_test_upload(context,words), q8_scales=qwen4_test_upload(context,scales);
    const auto fp32=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(n)*k,0.05f));
    for (const uint32_t m:widths) {
      const std::string at=" k="+std::to_string(k)+" m="+std::to_string(m);
      // Q8_0 tiles hold whole pieces of 256 values and eight rows.
      if (k%256==0 && n%8==0) same(context,"dense_proj_q8_m8"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("dense_proj_q8",proj.kernel,{(n+15)/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("dense_proj_q8_m8",proj_m.kernel,{(n+7)/8,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n),u(m)}));
          });
      if (k==512 && n%32==0) same(context,"shared_down_verify"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("dense_proj_q8",proj.kernel,{(n+15)/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("shared_down_verify",proj_down.kernel,{n/32,1,1},{64,1,1},{x,q8,q8_scales,y,u(k),u(n),u(m)}));
          });
      same(context,"moe_router_batch"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("moe_router_block",block.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("moe_router_batch",router.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},{x,fp32,y,u(m),u(k),u(n),u(n)}));
          });
      same(context,"moe_router_m8"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("moe_router_block",block.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("moe_router_m8",router_m.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(m),u(k),u(n),u(n)}));
          });
    }
  }
}
// The delta net's recurrences over m tokens with their state writes deferred (conv flags 2, gdn_replay), then
// committed for the first `accepted` tokens (conv_commit, gdn_replay without new tokens), against one-token decoding: outputs
// for every token and the committed states must be bit-identical.
void recurrent(ZeContext& context, const std::string& directory, std::mt19937& rng,
               uint32_t key_heads, uint32_t vh, const std::vector<uint32_t>& lengths) {
  const uint32_t heads=2*key_heads+vh, channels=heads*128;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(context,directory,name)); };
  const auto conv=load("conv"), gdn=load("gdn"), conv_commit=load("conv_commit"), replay=load("gdn_replay");
  const auto& info=replay.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && info.spill_bytes==0,
               "gdn_replay requires SIMD8 with 128 GRFs and no spills");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto step=[&](uint32_t tokens) {
    return qwen4_test_upload(context,std::vector<uint32_t>{0,tokens,std::bit_cast<uint32_t>(1e-6f),0});
  };
  const auto weights=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(channels)*4,0.5f));
  auto bias=qwen4_test_noise(rng,vh,1.f);
  test_require(bias.size()>=2,"softplus fixture needs two value heads");
  bias[0]=bias[1]=0.5f;
  const auto dt=qwen4_test_upload(context,bias);
  auto a=qwen4_test_noise(rng,vh,1.f);
  for (float& v:a) v=-std::abs(v)-0.1f;
  const auto rate=qwen4_test_upload(context,a);
  const auto history0=qwen4_test_noise(rng,size_t(channels)*3,1.f);
  auto memory0=qwen4_test_noise(rng,size_t(vh)*128*128,0.05f);
  memory0.resize(memory0.size()+128,-777.f);
  for (const uint32_t m:lengths)
    for (uint32_t accepted=0;accepted<=m;++accepted) {
      const auto qkv=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*channels,1.f));
      auto logits=qwen4_test_noise(rng,size_t(m)*vh,2.f);
      // Exercise both softplus branches, including the strict threshold.
      test_require(logits.size()>=2,"softplus fixture needs two logits");
      logits[0]=21.f-bias[0];
      logits[1]=20.f-bias[1];
      const auto alpha=qwen4_test_upload(context,logits);
      const auto beta=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*vh,2.f));
      const auto make=[&](size_t floats) { return test_value(ZeBuffer::create(context,floats*4)); };
      // Decoding: every token for the outputs (history, memory), the accepted ones alone for the states.
      auto history=qwen4_test_upload(context,history0), kept=qwen4_test_upload(context,history0);
      auto memory=qwen4_test_upload(context,memory0), kept_memory=qwen4_test_upload(context,memory0);
      auto mixed=make(size_t(m)*channels), out=make(size_t(m)*vh*128), scratch=make(size_t(m)*channels+size_t(m)*vh*128);
      auto deferred_history=qwen4_test_upload(context,history0), deferred_memory=qwen4_test_upload(context,memory0);
      auto mixed_m=make(size_t(m)*channels), out_m=make(size_t(m)*vh*128);
      auto log=make(size_t(2)*8*vh*272);  // two halves of 8 tokens (gdn_pending.cpp)
      const auto one=step(1), all=step(m), commit=step(accepted);
      auto batch=test_value(ZeBatch::create(context,4*m+8));
      for (uint32_t t=0;t<m;++t)
        for (const bool full:{true,false}) {
          if (!full && t>=accepted) continue;
          auto& h=full?history:kept;
          auto& s=full?memory:kept_memory;
          const ZeArg x(qkv,size_t(t)*channels*4);
          const ZeArg y=full?ZeArg(mixed,size_t(t)*channels*4):ZeArg(scratch,0);
          const ZeArg o=full?ZeArg(out,size_t(t)*vh*128*4):ZeArg(scratch,size_t(m)*channels*4);
          test_ok(batch.add("conv",conv.kernel,{heads,1,1},{128,1,1},{x,weights,y,h,one,u(heads),u(2*key_heads),u(0)}));
          test_ok(batch.add("gdn",gdn.kernel,{2,vh,1},{128,1,1},{y,dt,rate,o,s,ZeArg(alpha,size_t(t)*vh*4),
              ZeArg(beta,size_t(t)*vh*4),one,u(vh),u(key_heads)}));
        }
      test_ok(batch.add("conv",conv.kernel,{heads,1,1},{128,1,1},{qkv,weights,mixed_m,deferred_history,all,u(heads),
          u(2*key_heads),u(2)}));
      const auto none=qwen4_test_upload(context,std::vector<uint32_t>{0,0}), owed=qwen4_test_upload(context,std::vector<uint32_t>{accepted,1});
      const auto idle=step(0);
      test_ok(batch.add("gdn_replay",replay.kernel,{2,vh,1},{128,1,1},{mixed_m,dt,rate,out_m,deferred_memory,alpha,beta,log,all,
          none,u(vh),u(key_heads)}));
      test_ok(batch.add("conv_commit",conv_commit.kernel,{(channels+127)/128,1,1},{128,1,1},
          {qkv,deferred_history,commit,u(channels)}));
      test_ok(batch.add("gdn_replay",replay.kernel,{2,vh,1},{128,1,1},{mixed_m,dt,rate,out_m,deferred_memory,alpha,beta,log,idle,
          owed,u(vh),u(key_heads)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" key_heads="+std::to_string(key_heads)+" m="+std::to_string(m)+" accepted="+std::to_string(accepted);
      identical("conv deferred"+at,mixed,mixed_m,size_t(m)*channels);
      identical("gdn_replay"+at,out,out_m,size_t(m)*vh*128);
      identical("conv_commit"+at,kept,deferred_history,size_t(channels)*3);
      identical("gdn_replay settled"+at,kept_memory,deferred_memory,size_t(vh)*128*128);
      const auto* tail=deferred_memory.data<float>()+size_t(vh)*128*128;
      test_require(std::all_of(tail,tail+128,[](float v){return v==-777.f;}),"gdn_replay wrote past state"+at);
    }
}
// The engram convolution over m tokens without history writes (ple_conv_batch), then the accepted tokens
// committed (ple_accept), against ple_conv_decode per token: residuals and the history bit-identical.
void engram(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  constexpr uint32_t channels=256, taps=4, dilation=3, rows=(taps-1)*dilation;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(context,directory,name)); };
  const auto one=load("ple_conv_decode"), all=load("ple_conv_batch"), accept=load("ple_accept");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto weights=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(channels)*taps,0.5f));
  const auto history0=qwen4_test_noise(rng,size_t(rows)*channels,1.f);
  for (const uint32_t m:{2u,4u,5u,8u})
    for (uint32_t accepted=1;accepted<=m;++accepted) {
      const auto normed=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*channels,1.f));
      const auto gated=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*channels,1.f));
      const auto residual0=qwen4_test_noise(rng,size_t(m)*channels,1.f);
      auto residual=qwen4_test_upload(context,residual0), residual_m=qwen4_test_upload(context,residual0);
      auto history=qwen4_test_upload(context,history0), kept=qwen4_test_upload(context,history0);
      auto history_m=qwen4_test_upload(context,history0);
      auto spare=qwen4_test_upload(context,residual0);
      const auto commit=qwen4_test_upload(context,std::vector<uint32_t>{0,accepted,0,0});
      auto batch=test_value(ZeBatch::create(context,2*m+4));
      for (uint32_t t=0;t<m;++t) {
        const ZeArg in(normed,size_t(t)*channels*4), g(gated,size_t(t)*channels*4);
        test_ok(batch.add("ple_conv_decode",one.kernel,{channels/128,1,1},{128,1,1},
            {in,g,weights,history,ZeArg(residual,size_t(t)*channels*4),u(channels),u(taps),u(dilation)}));
        if (t<accepted)
          test_ok(batch.add("ple_conv_decode",one.kernel,{channels/128,1,1},{128,1,1},
              {in,g,weights,kept,ZeArg(spare,size_t(t)*channels*4),u(channels),u(taps),u(dilation)}));
      }
      test_ok(batch.add("ple_conv_batch",all.kernel,{channels/256,m,1},{128,1,1},
          {normed,gated,weights,history_m,residual_m,u(channels),u(taps),u(dilation),u(m)}));
      test_ok(batch.add("ple_accept",accept.kernel,{channels/128,1,1},{128,1,1},
          {normed,history_m,commit,u(channels),u(taps),u(dilation)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" m="+std::to_string(m)+" accepted="+std::to_string(accepted);
      identical("ple_conv_batch"+at,residual,residual_m,size_t(m)*channels);
      identical("ple_accept"+at,kept,history_m,size_t(rows)*channels);
    }
}
// The routed experts' gate, up and SiLU of m tokens in one dispatch, moe_iq4xs_m8, against moe_iq4xs per
// token, and their down projections, moe_q4k_m8 against moe_q4k. An expert several tokens route to is read
// once for all of them; the results must still be bit-identical, wherever the shared expert sits in each
// token's slots.
void experts(ZeContext& context, const std::string& directory, std::mt19937& rng, uint32_t used) {
  constexpr uint32_t hidden=2048, width=512, iq_rows=32;
  const uint32_t count=used==4?6:std::max(24u,2*used);
  const auto iq4=test_value(Qwen4ZeKernel::load(context,directory,"moe_iq4xs"));
  const auto& iq_info=iq4.kernel.info();
  test_require(iq_info.subgroup_size==8 && iq_info.registers==128 && !iq_info.spill_bytes && !iq_info.private_bytes,
               "moe_iq4xs requires SIMD8 with 128 GRFs and no spills or scratch");
  const auto iq4_m=test_value(Qwen4ZeKernel::load(context,directory,"moe_iq4xs_m8"));
  const auto& batch_info=iq4_m.kernel.info();
  test_require(batch_info.subgroup_size==8 && batch_info.registers==128 &&
               !batch_info.spill_bytes && !batch_info.private_bytes,
               "batched IQ4_XS requires SIMD8 and 128 GRFs without spills or scratch");
  const auto interleaved=[&] {
    const auto raw=qwen4_test_blocks(rng,size_t(count)*width*(hidden/256),136,{0},0.002f);
    std::vector<uint8_t> mixed(raw.size());
    test_ok(qwen4_ze_interleave_iq4xs(raw,size_t(count)*width,hidden,mixed));
    return qwen4_test_upload(context,mixed);
  };
  const auto gate=interleaved(), up=interleaved();
  const auto q4k=test_value(Qwen4ZeKernel::load(context,directory,"moe_q4k"));
  const auto q4k_m=test_value(Qwen4ZeKernel::load(context,directory,"moe_q4k_m8"));
  const auto& down_info=q4k_m.kernel.info();
  test_require(down_info.subgroup_size==8 && down_info.registers==128 && !down_info.spill_bytes && !down_info.private_bytes,
               "batched Q4_K requires SIMD8 and 128 GRFs without spills or scratch");
  const auto down=[&] {
    const auto raw=qwen4_test_blocks(rng,size_t(count)*hidden*(width/256),144,{0,2},0.002f);
    std::vector<uint8_t> mixed(raw.size());
    test_ok(qwen4_ze_interleave_q4k(raw,size_t(count)*hidden,width,mixed));
    return qwen4_test_upload(context,mixed);
  }();
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // Rotate the experts, mix shared and disjoint rows, then exercise
  // every reuse count in one batch. Only active rows have route storage.
  constexpr uint32_t later[2][7][4]={
    {{3,5,1,4},{5,0,4,2},{2,3,5,1},{0,1,2,3},{1,2,3,4},{4,3,2,5},{5,4,0,1}},
    {{4,5,2,0},{1,3,5,4},{0,1,2,3},{2,0,5,4},{3,2,1,0},{5,1,0,2},{4,0,3,1}}};
  const uint32_t patterns=used==4?2:3;
  for (uint32_t pattern=0;pattern<patterns+3;++pattern)
    for (const uint32_t m:widths) {
      const bool edges=pattern==patterns+1;
      // Three decode groups, with three 32-row strips in the last one.
      // Applying the 512-row permutation here would leave holes in the output.
      const bool short_expert=pattern==patterns+2;
      if ((edges || short_expert) && m!=8) continue;
      // Only one SIMD8 subgroup has rows in the last group. All four must
      // initialize the codebook when a new expert first appears late.
      const bool partial=pattern==patterns;
      if (partial && (m<2 || (m>5 && m!=8))) continue;
      const uint32_t rows=partial?104:short_expert?352:width;
      std::vector<uint32_t> routes(m*2*used);
      for (uint32_t t=0;t<m;++t) for (uint32_t s=0;s<used;++s) {
        auto& id=routes[t*2*used+s];
        if (edges || short_expert) id=count-used+s;
        else if (partial) id=(s+t)%used+(t+2>=m?used/2:0);
        else if (used!=4) {
          id=(s+t)%used;
          if (pattern==1) id=(s+7*t)%count;
          if (pattern==2 && id<t) id+=used;
        } else id=t?later[pattern][t-1][s]:s;
      }
      const auto routes_b=qwen4_test_upload(context,routes);
      // Isolate each 32-value scale group in a separate token. Check both ends of
      // each half of the load, including the final panel of the last expert.
      auto input=edges?std::vector<float>(size_t(m)*hidden):qwen4_test_noise(rng,size_t(m)*hidden,1.f);
      if (edges) {
        for (uint32_t t=0;t<m;++t) {
          const size_t start=size_t(t)*hidden+hidden-256+32*t;
          input[start]=1.f;
          input[start+31]=-0.5f;
        }
      }
      const auto x=qwen4_test_upload(context,input);
      const auto make=[&](size_t floats) { return test_value(ZeBuffer::create(context,floats*4)); };
      const size_t activations=size_t(m)*used*rows;
      auto act=make(activations+width), act_m=make(activations+width);
      auto* single_tail=act.data<float>()+activations;
      auto* act_tail=act_m.data<float>()+activations;
      std::fill_n(act.data<float>(),activations,-779.f);
      std::fill_n(single_tail,width,-777.f);
      std::fill_n(act_m.data<float>(),activations,-778.f);
      std::fill_n(act_tail,width,-777.f);
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(batch.add("moe_iq4xs",iq4.kernel,{used,(rows+127)/128,1},{128,1,1},{ZeArg(x,size_t(t)*hidden*4),gate,up,
            ZeArg(routes_b,size_t(t)*2*used*4),ZeArg(act,size_t(t)*used*rows*4),u(hidden),u(rows)}));
      test_ok(batch.add("moe_iq4xs_m8",iq4_m.kernel,{(rows+iq_rows-1)/iq_rows,m*used,1},{iq_rows,1,1},
          {x,gate,up,routes_b,act_m,u(hidden),u(rows),u(used),u(m)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" m="+std::to_string(m)+" used="+std::to_string(used)+" set "+std::to_string(pattern);
      identical("moe_iq4xs_m8"+at,act,act_m,activations);
      test_require(std::all_of(single_tail,single_tail+width,[](float value){ return value==-777.f; }),
                   "moe_iq4xs wrote past the last expert"+at);
      test_require(std::all_of(act_tail,act_tail+width,[](float value){ return value==-777.f; }),
                   "moe_iq4xs_m8 wrote an inactive row"+at);
      if (partial || edges || short_expert) continue;
      // The down projections of the same routes: moe_q4k_m8 against moe_q4k per token, each slot's input its own row.
      const auto e_act=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*used*width,1.f));
      const size_t values=size_t(m)*used*hidden;
      auto out=make(values), out_m=make(values+hidden);
      auto* tail=out_m.data<float>()+values;
      std::fill_n(tail,hidden,-777.f);
      auto downs=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(downs.add("moe_q4k",q4k.kernel,{hidden/128,used,1},{128,1,1},{ZeArg(e_act,size_t(t)*used*width*4),down,
            ZeArg(routes_b,size_t(t)*2*used*4),ZeArg(out,size_t(t)*used*hidden*4),u(width),u(hidden),u(width)}));
      test_ok(downs.add("moe_q4k_m8",q4k_m.kernel,{hidden/128,m*used,1},{128,1,1},
          {e_act,down,routes_b,out_m,u(width),u(hidden),u(width),u(used),u(m)}));
      test_ok(downs.prepare());
      test_ok(downs.run());
      identical("moe_q4k_m8"+at,out,out_m,values);
      test_require(std::all_of(tail,tail+hidden,[](float value){ return value==-777.f; }),
                   "moe_q4k_m8 wrote an inactive row"+at);
    }
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_tokens_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  std::mt19937 rng(11);
  for (const auto type:{GgufType::Q5_K,GgufType::Q6_K}) dense(*context,argv[1],type,rng);
  gdn_projection(*context,argv[1],rng);
  shared_embedding(*context,argv[1],rng);
  hyper(*context,argv[1],rng);
  shared_router(*context,argv[1]);
  batched(*context,argv[1],rng);
  recurrent(*context,argv[1],rng,2,4,{2u,4u,5u,8u});
  recurrent(*context,argv[1],rng,3,9,{3});
  recurrent(*context,argv[1],rng,16,32,{2,4});
  engram(*context,argv[1],rng);
  // The shared expert kernels handle short batches too. Exercise both sides of the eight-slot gather.
  for (uint32_t used:{1u,4u,8u,9u,16u}) experts(*context,argv[1],rng,used);
  bf16(*context,argv[1],rng);
}
