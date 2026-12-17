// The verify trunk's m-token kernels against their one-token decode kernels, run once per token: the
// results must be bit-identical, so a verified token equals the one plain decoding would choose.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <functional>
#include <optional>

namespace {
using namespace zero;
// With the argument "8" the test runs the 8-token forks (X_m8) over 1 to 8 tokens instead of X_m over 1 to 4.
bool wide=false;
std::string variant(const std::string& name,uint32_t tile=0) { return tile?name+std::to_string(tile):wide?name+"8":name; }
std::vector<uint32_t> widths() { return wide?std::vector<uint32_t>{1,2,3,4,5,6,7,8}:std::vector<uint32_t>{1,2,3,4}; }
std::vector<uint32_t> few() { return wide?std::vector<uint32_t>{2,4,5,8}:std::vector<uint32_t>{2,4}; }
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

// dense_<format> against dense_<format>_m on random blocks (rows that are not a multiple of 16 included).
// The Q5_K variants send rows from `split` onward to a second buffer.
void dense(ZeContext& context, const std::string& directory, GgufType type, std::mt19937& rng) {
  const std::string name=test_value(qwen4_ze_kernel(type));
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,name.c_str()));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,variant(name+"_m").c_str()));
  test_require(all.kernel.info().spill_bytes==0,name+"_m spills");
  const size_t block=test_value(qwen4_ze_block_bytes(type));
  const size_t scale=type==GgufType::Q6_K?208:0;
  const bool q5k=type==GgufType::Q5_K;
  if (q5k) test_require(all.kernel.info().subgroup_size==8 && all.kernel.info().registers==128,
                         "Q5_K verification requires SIMD8 with 128 GRFs");
  for (const auto& [k,n]:{std::pair{256u,19u},{768u,33u},{2048u,64u}}) {
    if (k==768 && !q5k) continue;
    const size_t raw_row=test_value(qwen4_row_bytes(type,k));
    const auto raw=qwen4_test_blocks(rng,n*(k/256),raw_row/(k/256),{scale},0.001f);
    auto weights=test_value(ZeBuffer::create(context,n*(k/256)*block));
    test_ok(qwen4_ze_pack(type,raw,{weights.data<uint8_t>(),weights.size()}));
    const auto u=[](uint32_t v) { return ZeArg::u32(v); };
    for (const uint32_t m:widths()) {
      same(context,name+" k="+std::to_string(k),k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) { test_ok(qwen4_ze_dense(b,one.kernel,x,weights,y,k,n)); },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            if (q5k) test_ok(b.add(name+"_m",all.kernel,{(n+15)/16,1,1},{128,1,1},{x,weights,y,y,u(k),u(n),u(n),u(m)}));
            else test_ok(b.add(name+"_m",all.kernel,{(n+15)/16,1,1},{128,1,1},{x,weights,y,u(k),u(n),u(m)}));
          });
      if (!q5k) continue;
      // The split: rows below it in y, the rest in z, each m rows; together the unsplit result.
      const uint32_t split=n/2+3;
      // Start one float into the allocation, with no trailing padding for a speculative next row.
      auto x=qwen4_test_upload(context,qwen4_test_noise(rng,1+size_t(m)*k,1.f));
      const ZeArg input(x,sizeof(float));
      auto whole=test_value(ZeBuffer::create(context,size_t(m)*n*4));
      auto y=qwen4_test_upload(context,std::vector<float>(size_t(m)*split+1,-777.f));
      auto z=qwen4_test_upload(context,std::vector<float>(size_t(m)*(n-split)+1,-777.f));
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(qwen4_ze_dense(batch,one.kernel,ZeArg(x,(1+size_t(t)*k)*4),weights,ZeArg(whole,size_t(t)*n*4),k,n));
      test_ok(batch.add(name+"_m",all.kernel,{(n+15)/16,1,1},{128,1,1},{input,weights,y,z,u(k),u(n),u(split),u(m)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      test_require(y.data<float>()[size_t(m)*split]==-777.f && z.data<float>()[size_t(m)*(n-split)]==-777.f,
                   name+"_m wrote past a split output");
      for (uint32_t t=0;t<m;++t)
        for (uint32_t row=0;row<n;++row) {
          const float want=whole.data<float>()[t*n+row];
          const float got=row<split?y.data<float>()[t*split+row]:z.data<float>()[t*(n-split)+row-split];
          test_require(std::memcmp(&want,&got,4)==0,
              name+"_m split: token "+std::to_string(t)+" row "+std::to_string(row));
        }
    }
  }
}
// The EH input has a shared embedding followed by a different residual in each stream.
void shared_embedding(ZeContext& context,const std::string& directory,std::mt19937& rng) {
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k"));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,"dense_q5k_m"));
  const auto u=ZeArg::u32;
  for (const uint32_t h:{256u,2048u}) {
    const uint32_t k=2*h,n=33;
    const auto raw=qwen4_test_blocks(rng,n*(k/256),176,{0,2},0.001f);
    auto weights=test_value(ZeBuffer::create(context,raw.size()));
    test_ok(qwen4_ze_pack(GgufType::Q5_K,raw,{weights.data<uint8_t>(),weights.size()}));
    for (const uint32_t m:widths()) {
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
// ple_bf16 per token against ple_bf16_m (the engram and indexer projections of every verify row at once), 1 to 8 tokens, odd row counts too.
void bf16(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  const auto one=test_value(Qwen4ZeKernel::load(context,directory,"ple_bf16"));
  const auto all=test_value(Qwen4ZeKernel::load(context,directory,"ple_bf16_m"));
  test_require(all.kernel.info().spill_bytes==0,"ple_bf16_m spills");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  for (const auto& [k,n]:{std::pair{64u,33u},{2048u,128u},{2048u,2048u}}) {
    // BF16 weights: the high half of random floats.
    const auto floats=qwen4_test_noise(rng,size_t(n)*k,0.5f);
    std::vector<uint16_t> halves(floats.size());
    for (size_t i=0;i<floats.size();++i) halves[i]=uint16_t(std::bit_cast<uint32_t>(floats[i])>>16);
    const auto weights=qwen4_test_upload(context,halves);
    for (uint32_t m=1;m<=8;++m)
      same(context,"ple_bf16 k="+std::to_string(k)+" n="+std::to_string(n),k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("ple_bf16",one.kernel,{(n+31)/32,1,1},{128,1,1},{x,weights,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("ple_bf16_m",all.kernel,{(n+31)/32,1,1},{128,1,1},{x,weights,y,u(k),u(n),u(m)}));
          });
  }
}
void identical(const std::string& what, const ZeBuffer& apart, const ZeBuffer& together, size_t count) {
  for (size_t i=0;i<count;++i)
    if (std::memcmp(apart.data<float>()+i,together.data<float>()+i,4))
      test_require(false,what+": value "+std::to_string(i)+" "+std::to_string(together.data<float>()[i])+" != "+
          std::to_string(apart.data<float>()[i]));
}

// Odd row counts, inactive subgroups, and widths needing a second pass over the chunks.
void down_edges(ZeContext& context, const Qwen4ZeKernel& one, const Qwen4ZeKernel& many) {
  std::mt19937 rng(31);
  const auto u=ZeArg::u32;
  for (uint32_t width:{128u,384u,2176u,4096u}) {
    constexpr uint32_t rows=3;
    const uint32_t total=4*width;
    std::vector<uint32_t> words(rows*total/4);
    for (auto& v:words) v=uint32_t(rng());
    const auto x=qwen4_test_upload(context,qwen4_test_noise(rng,total,2.f));
    const auto w=qwen4_test_upload(context,qwen4_test_noise(rng,total,1.f));
    const auto q=qwen4_test_upload(context,words);
    const auto s=qwen4_test_upload(context,std::vector<_Float16>(rows*total/32,_Float16(.003f)));
    const auto out=[&] { return qwen4_test_upload(context,std::vector<float>(8,-777.f)); };
    auto a=out(),b=out(),na=out(),nb=out();
    auto batch=test_value(ZeBatch::create(context,2));
    const auto scale=ZeArg::f32(.25f), eps=ZeArg::f32(1e-6f);
    test_ok(batch.add("one",one.kernel,{2,1,1},{128,1,1},{x,w,q,s,a,na,u(width),u(rows),u(1),scale,eps}));
    test_ok(batch.add("many",many.kernel,{2,1,1},{128,1,1},{x,w,q,s,b,nb,u(width),u(rows),u(1),scale,eps,u(1)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    identical("HC norms width="+std::to_string(width),na,nb,8);
    identical("HC rows width="+std::to_string(width),a,b,8);
  }
}

// hc_down_q8 and hc_up_q6k per token against hc_down_q8_m and hc_up_q6k_m, at the model's shape.
void hyper(ZeContext& context, const std::string& directory, std::mt19937& rng, uint32_t tile=0) {
  constexpr uint32_t streams=4, width=2048, total=streams*width, rank=256, n=rank+streams;
  const bool exact=tile!=0;
  const auto down=test_value(Qwen4ZeKernel::load(context,directory,"hc_down_q8"));
  const auto down_m=test_value(Qwen4ZeKernel::load(context,directory,variant("hc_down_q8_m",exact?32:0).c_str()));
  std::optional<Qwen4ZeKernel> pack;
  if (exact) {
    pack.emplace(test_value(Qwen4ZeKernel::load(context,directory,"hc_pack_f32")));
    const auto& info=pack->kernel.info();
    test_require(info.registers==128 && info.subgroup_size==8 && info.local_bytes==64 &&
                 !info.spill_bytes && !info.private_bytes,"unexpected HC pack resources");
  }
  const auto up=test_value(Qwen4ZeKernel::load(context,directory,"hc_up_q6k"));
  const auto up_m=test_value(Qwen4ZeKernel::load(context,directory,variant("hc_up_q6k_m",tile).c_str()));
  if (!exact) down_edges(context,down,down_m);
  for (const auto* k:{&down,&up,&down_m,&up_m}) {
    const auto& info=k->kernel.info();
    const bool large=exact && (k==&down_m || k==&up_m);
    test_require(info.subgroup_size==8 && info.registers==(large?256u:128u) && !info.spill_bytes && !info.private_bytes,
                 "unexpected SIMD8 HC kernel resources");
  }
  constexpr uint32_t columns=8;
  if (exact) test_require(down_m.kernel.info().local_bytes==2*16*32*8*sizeof(float),
                          "unexpected HC down partial sum storage");
  test_require(up_m.kernel.info().local_bytes==(exact?tile:wide?8u:4u)*streams*columns*sizeof(float),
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
  for (const uint32_t m:exact?std::vector<uint32_t>{tile}:widths()) {
    const auto residual=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*total,2.f));
    const auto make=[&](size_t floats) { return test_value(ZeBuffer::create(context,floats*4)); };
    const auto guarded=[&](size_t stride) {
      auto out=make((m+1)*stride);
      std::fill_n(out.data<float>(),(m+1)*stride,-777.f);
      return out;
    };
    auto low=guarded(n), low_m=guarded(n), norms=guarded(streams), norms_m=guarded(streams);
    auto mixed=guarded(width), mixed_m=guarded(width);
    auto packed=pack?guarded(total):ZeBuffer{};
    auto batch=test_value(ZeBatch::create(context,2*m+2+uint32_t(pack.has_value())));
    const auto u=[](uint32_t v) { return ZeArg::u32(v); };
    for (uint32_t t=0;t<m;++t)
      test_ok(batch.add("hc_down_q8",down.kernel,{(n+1)/2,1,1},{128,1,1},
          {ZeArg(residual,size_t(t)*total*4),norm,q8,q8_scales,ZeArg(low,size_t(t)*n*4),ZeArg(norms,size_t(t)*streams*4),
           u(width),u(n),u(rank),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)}));
    if (pack) {
      test_ok(batch.add("hc_pack_f32",pack->kernel,{m*streams,1,1},{128,1,1},
          {residual,norm,packed,norms_m,mixed,low_m,ZeArg::f32(1e-6f),u(0)}));
      test_ok(batch.add("hc_down_q8_m32",down_m.kernel,{(n+7)/8,1,1},{128,1,1},
          {packed,norms_m,q8,q8_scales,low_m,u(m)}));
    } else test_ok(batch.add("hc_down_q8_m",down_m.kernel,{(n+1)/2,1,1},{128,1,1},
        {residual,norm,q8,q8_scales,low_m,norms_m,u(width),u(n),u(rank),ZeArg::f32(0.25f),ZeArg::f32(1e-6f),u(m)}));
    // Both up kernels read the same (per-token) low rows and norms.
    for (uint32_t t=0;t<m;++t)
      test_ok(batch.add("hc_up_q6k",up.kernel,{width/32,1,1},{128,1,1},
          {ZeArg(low,size_t(t)*n*4),q6,ZeArg(residual,size_t(t)*total*4),norm,ZeArg(norms,size_t(t)*streams*4),
           ZeArg(mixed,size_t(t)*width*4),u(width)}));
    test_ok(batch.add("hc_up_q6k_m",up_m.kernel,{width/columns,1,1},{128,1,1},
        {low,q6,residual,norm,norms,mixed_m,u(width),u(n),u(m)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const std::string at=" m="+std::to_string(m);
    identical("hc_down_q8_m"+at,low,low_m,size_t(m)*n);
    identical("hc_down_q8_m norms"+at,norms,norms_m,size_t(m)*streams);
    identical("hc_up_q6k_m"+at,mixed,mixed_m,size_t(m)*width);
    const auto check_tail=[&](const ZeBuffer& out,size_t stride,const char* name) {
      const auto* tail=out.data<float>()+m*stride;
      test_require(std::all_of(tail,tail+stride,[](float x) { return x==-777.f; }),
                   std::string(name)+" wrote an inactive token"+at);
    };
    check_tail(low,n,"single HC down");
    check_tail(norms,streams,"single HC norms");
    check_tail(mixed,width,"single HC up");
    check_tail(low_m,n,"HC down");
    if (pack) {
      check_tail(packed,total,"HC pack");
      for (uint32_t i=0;i<m*total;++i) {
        const uint32_t slot=(i/128)*128+(i%16)*8+(i/16)%8;
        const float weighted=residual.data<float>()[i]*norm.data<float>()[i%total];
        test_require(std::bit_cast<uint32_t>(packed.data<float>()[slot])==std::bit_cast<uint32_t>(weighted),
                     "HC pack changed an FP32 product");
      }
    }
    check_tail(norms_m,streams,"HC norms");
    check_tail(mixed_m,width,"HC up");
  }
}
// The shared router uses one matrix row, with the result in word zero of each 16-word gate row.
void shared_router(ZeContext& context, const std::string& directory) {
  const auto scalar=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_block"));
  const auto router=test_value(Qwen4ZeKernel::load(context,directory,variant("moe_router_m").c_str()));
  const auto u=ZeArg::u32;
  std::mt19937 rng(936);
  for (const uint32_t k:{128u,144u,2048u,4096u}) {
    const auto weights=qwen4_test_upload(context,qwen4_test_noise(rng,k,0.01f));
    for (const uint32_t m:widths()) {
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
// dense_proj_q8_m against dense_proj_q8 (Q8_0), and the prompt path's moe_router_batch and the verify
// trunk's moe_router_m against moe_router_block (FP32), per token.
void batched(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  const auto proj=test_value(Qwen4ZeKernel::load(context,directory,"dense_proj_q8"));
  const auto proj_m=test_value(Qwen4ZeKernel::load(context,directory,variant("dense_proj_q8_m").c_str()));
  test_require(proj_m.kernel.info().spill_bytes==0,"dense_proj_q8_m spills");
  const auto block=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_block"));
  const auto router=test_value(Qwen4ZeKernel::load(context,directory,"moe_router_batch"));
  const auto router_m=test_value(Qwen4ZeKernel::load(context,directory,variant("moe_router_m").c_str()));
  for (const auto* kernel:{&block,&router,&router_m}) {
    const auto& info=kernel->kernel.info();
    test_require(info.subgroup_size==16 && info.registers==128 && !info.spill_bytes,"router register usage");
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
    auto counts=widths();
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
  const auto tile=test_value(Qwen4ZeKernel::load(context,directory,"dense_proj_q8_m16"));
  const auto info=tile.kernel.info();
  test_require(info.registers==256 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
               "unexpected exact Q8 tile resources");
  for (const auto& [k,n]:{std::pair{2048u,72u},{4096u,40u},{320u,17u},{512u,32u},{2048u,8192u},{4096u,2048u}}) {
    if (n>=2048 && !wide) continue;
    std::vector<uint32_t> words(size_t(n)*k/4);
    for (auto& v:words) v=uint32_t(rng());
    std::vector<_Float16> scales(size_t(n)*k/32);
    for (auto& v:scales) v=_Float16(0.0005f*float(1+rng()%5));
    const auto q8=qwen4_test_upload(context,words), q8_scales=qwen4_test_upload(context,scales);
    if (wide && n%16==0 && k%256==0) {
      same(context,"dense_proj_q8_m16 k="+std::to_string(k),k,n,16,rng,
          [&](ZeBatch& b,const ZeArg& x,const ZeArg& y) {
            test_ok(b.add("dense_proj_q8",proj.kernel,{n/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n)}));
          },
          [&](ZeBatch& b,const ZeBuffer& x,const ZeBuffer& y) {
            test_ok(b.add("dense_proj_q8_m16",tile.kernel,{n/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n)}));
          });
    }
    if (n>=2048) continue;
    const auto fp32=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(n)*k,0.05f));
    for (const uint32_t m:widths()) {
      const std::string at=" k="+std::to_string(k)+" m="+std::to_string(m);
      same(context,"dense_proj_q8_m"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("dense_proj_q8",proj.kernel,{(n+15)/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("dense_proj_q8_m",proj_m.kernel,{wide?(n+7)/8:(n+15)/16,1,1},{128,1,1},{x,q8,q8_scales,y,u(k),u(n),u(m)}));
          });
      same(context,"moe_router_batch"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("moe_router_block",block.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("moe_router_batch",router.kernel,{(n+15)/16,(m+7)/8,1},{128,1,1},{x,fp32,y,u(m),u(k),u(n),u(n)}));
          });
      same(context,"moe_router_m"+at,k,n,m,rng,
          [&](ZeBatch& b, const ZeArg& x, const ZeArg& y) {
            test_ok(b.add("moe_router_block",block.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(k),u(n)}));
          },
          [&](ZeBatch& b, const ZeBuffer& x, const ZeBuffer& y) {
            test_ok(b.add("moe_router_m",router_m.kernel,{(n+15)/16,1,1},{128,1,1},{x,fp32,y,u(m),u(k),u(n),u(n)}));
          });
    }
  }
}
// The delta net's recurrences over m tokens with their state writes deferred (conv and gdn flags 2), then
// committed for the first `accepted` tokens (conv_commit, gdn_accept), against one-token decoding: outputs
// for every token and the committed states must be bit-identical.
void recurrent(ZeContext& context, const std::string& directory, std::mt19937& rng,
               uint32_t key_heads, uint32_t vh, const std::vector<uint32_t>& lengths) {
  const uint32_t heads=2*key_heads+vh, channels=heads*128;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(context,directory,name)); };
  const auto conv=load("conv"), gdn=load("gdn"), conv_commit=load("conv_commit"), gdn_accept=load("gdn_accept");
  const auto& info=gdn_accept.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && info.spill_bytes==0,
               "gdn_accept requires SIMD8 with 128 GRFs and no spills");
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
      auto mixed_m=make(size_t(m)*channels), out_m=make(size_t(m)*vh*128), deltas=make(size_t(m)*vh*128);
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
          test_ok(batch.add("gdn",gdn.kernel,{8,vh,1},{128,1,1},{y,dt,rate,o,s,ZeArg(alpha,size_t(t)*vh*4),
              ZeArg(beta,size_t(t)*vh*4),deltas,one,u(vh),u(key_heads),u(0)}));
        }
      test_ok(batch.add("conv",conv.kernel,{heads,1,1},{128,1,1},{qkv,weights,mixed_m,deferred_history,all,u(heads),
          u(2*key_heads),u(2)}));
      test_ok(batch.add("gdn",gdn.kernel,{8,vh,1},{128,1,1},{mixed_m,dt,rate,out_m,deferred_memory,alpha,beta,deltas,all,
          u(vh),u(key_heads),u(2)}));
      test_ok(batch.add("conv_commit",conv_commit.kernel,{(channels+127)/128,1,1},{128,1,1},
          {qkv,deferred_history,commit,u(channels)}));
      test_ok(batch.add("gdn_accept",gdn_accept.kernel,{8,vh,1},{128,1,1},
          {mixed_m,dt,rate,deferred_memory,alpha,deltas,commit,u(vh),u(key_heads)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" key_heads="+std::to_string(key_heads)+" m="+std::to_string(m)+" accepted="+std::to_string(accepted);
      identical("conv deferred"+at,mixed,mixed_m,size_t(m)*channels);
      identical("gdn deferred"+at,out,out_m,size_t(m)*vh*128);
      identical("conv_commit"+at,kept,deferred_history,size_t(channels)*3);
      identical("gdn_accept"+at,kept_memory,deferred_memory,size_t(vh)*128*128);
      const auto* tail=deferred_memory.data<float>()+size_t(vh)*128*128;
      test_require(std::all_of(tail,tail+128,[](float v){return v==-777.f;}),"gdn_accept wrote past state"+at);
    }
}
// The engram convolution over m tokens without history writes (ple_conv_m), then the accepted tokens
// committed (ple_accept), against ple_conv per token: residuals and the history bit-identical.
void engram(ZeContext& context, const std::string& directory, std::mt19937& rng) {
  constexpr uint32_t channels=256, taps=4, dilation=3, rows=(taps-1)*dilation;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(context,directory,name)); };
  const auto one=load("ple_conv"), all=load("ple_conv_m"), accept=load("ple_accept");
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto weights=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(channels)*taps,0.5f));
  const auto history0=qwen4_test_noise(rng,size_t(rows)*channels,1.f);
  for (const uint32_t m:few())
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
        test_ok(batch.add("ple_conv",one.kernel,{channels/128,1,1},{128,1,1},
            {in,g,weights,history,ZeArg(residual,size_t(t)*channels*4),u(channels),u(taps),u(dilation)}));
        if (t<accepted)
          test_ok(batch.add("ple_conv",one.kernel,{channels/128,1,1},{128,1,1},
              {in,g,weights,kept,ZeArg(spare,size_t(t)*channels*4),u(channels),u(taps),u(dilation)}));
      }
      test_ok(batch.add("ple_conv_m",all.kernel,{channels/128,1,1},{128,1,1},
          {normed,gated,weights,history_m,residual_m,u(channels),u(taps),u(dilation),u(m)}));
      test_ok(batch.add("ple_accept",accept.kernel,{channels/128,1,1},{128,1,1},
          {normed,history_m,commit,u(channels),u(taps),u(dilation)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" m="+std::to_string(m)+" accepted="+std::to_string(accepted);
      identical("ple_conv_m"+at,residual,residual_m,size_t(m)*channels);
      identical("ple_accept"+at,kept,history_m,size_t(rows)*channels);
    }
}
// The routed experts' gate, up and SiLU of m tokens in one dispatch, moe_iq4xs_m, against moe_iq4xs per
// token, and their down projections, moe_q4k_m against moe_q4k. An expert several tokens route to is read
// once for all of them; the results must still be bit-identical, wherever the shared expert sits in each
// token's slots.
template<uint32_t used>
void experts(ZeContext& context, const std::string& directory, std::mt19937& rng, uint32_t tile=0) {
  const bool exact=tile!=0;
  constexpr uint32_t hidden=2048, width=512, count=used==8?24:6;
  const auto iq4=test_value(Qwen4ZeKernel::load(context,directory,"moe_iq4xs"));
  const auto& iq_info=iq4.kernel.info();
  test_require(iq_info.subgroup_size==8 && iq_info.registers==128 && !iq_info.spill_bytes && !iq_info.private_bytes,
               "moe_iq4xs requires SIMD8 with 128 GRFs and no spills or scratch");
  const auto iq4_m=test_value(Qwen4ZeKernel::load(context,directory,variant("moe_iq4xs_m",tile).c_str()));
  const uint32_t iq_rows=wide?32:128;
  const auto& batch_info=iq4_m.kernel.info();
  test_require(batch_info.subgroup_size==8 && batch_info.registers==(exact?256u:128u) &&
               !batch_info.spill_bytes && !batch_info.private_bytes,
               "unexpected batched IQ4_XS kernel resources");
  const auto interleaved=[&] {
    const auto raw=qwen4_test_blocks(rng,size_t(count)*width*(hidden/256),136,{0},0.002f);
    std::vector<uint8_t> mixed(raw.size());
    test_ok(qwen4_ze_interleave_iq4xs(raw,size_t(count)*width,hidden,mixed));
    return qwen4_test_upload(context,mixed);
  };
  const auto gate=interleaved(), up=interleaved();
  const auto q4k=test_value(Qwen4ZeKernel::load(context,directory,"moe_q4k"));
  const auto q4k_m=test_value(Qwen4ZeKernel::load(context,directory,variant("moe_q4k_m",tile).c_str()));
  test_require(q4k_m.kernel.info().spill_bytes==0,"moe_q4k_m spills");
  if (wide) test_require(q4k_m.kernel.info().subgroup_size==8 && q4k_m.kernel.info().registers==(exact?256u:128u) &&
                         !q4k_m.kernel.info().private_bytes,"unexpected batched Q4_K kernel resources");
  const auto down=[&] {
    const auto raw=qwen4_test_blocks(rng,size_t(count)*hidden*(width/256),144,{0,2},0.002f);
    std::vector<uint8_t> mixed(raw.size());
    test_ok(qwen4_ze_interleave_q4k(raw,size_t(count)*hidden,width,mixed));
    return qwen4_test_upload(context,mixed);
  }();
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // Rotate all eight experts, mix shared and disjoint rows, then exercise
  // every reuse count in one batch. Only active rows have route storage.
  constexpr uint32_t later[2][7][4]={
    {{3,5,1,4},{5,0,4,2},{2,3,5,1},{0,1,2,3},{1,2,3,4},{4,3,2,5},{5,4,0,1}},
    {{4,5,2,0},{1,3,5,4},{0,1,2,3},{2,0,5,4},{3,2,1,0},{5,1,0,2},{4,0,3,1}}};
  constexpr uint32_t patterns=used==8?3:2;
  for (uint32_t pattern=0;pattern<(exact?6u:patterns+(wide?3u:0u));++pattern)
    for (const uint32_t m:exact?std::vector<uint32_t>{tile}:widths()) {
      const bool edges=!exact && pattern==patterns+1;
      // Three decode groups, with three 32-row strips in the last one.
      // Applying the 512-row permutation here would leave holes in the output.
      const bool short_expert=!exact && pattern==patterns+2;
      if ((edges || short_expert) && m!=8) continue;
      // Only one SIMD8 subgroup has rows in the last group. All four must
      // initialize the codebook when a new expert first appears late.
      const bool partial=!exact && pattern==patterns;
      if (partial && (m<2 || (m>5 && m!=8))) continue;
      const uint32_t rows=partial?104:short_expert?352:width;
      std::vector<uint32_t> routes(m*2*used);
      for (uint32_t t=0;t<m;++t) for (uint32_t s=0;s<used;++s) {
        auto& id=routes[t*2*used+s];
        if (edges || short_expert) id=count-used+s;
        else if (partial) id=(s+t)%used+(t+2>=m?used/2:0);
        else if constexpr (used==8) {
          id=(s+t)%used;
          if (pattern==1) id=(s+7*t)%count;
          if (pattern==2 && id<t) id+=used;
          // Cover every multiplicity, including first owners in the upper half.
          if (exact && pattern==3 && id+8<t) id+=used;
          if (exact && pattern==4) id+=t<m/2?0:t==m-1?16:8;
          if (exact && pattern==5) id+=(t&1)*8;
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
      auto* single_tail=act.template data<float>()+activations;
      auto* act_tail=act_m.template data<float>()+activations;
      std::fill_n(act.template data<float>(),activations,-779.f);
      std::fill_n(single_tail,width,-777.f);
      std::fill_n(act_m.template data<float>(),activations,-778.f);
      std::fill_n(act_tail,width,-777.f);
      auto batch=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(batch.add("moe_iq4xs",iq4.kernel,{used,(rows+127)/128,1},{128,1,1},{ZeArg(x,size_t(t)*hidden*4),gate,up,
            ZeArg(routes_b,size_t(t)*2*used*4),ZeArg(act,size_t(t)*used*rows*4),u(hidden),u(rows)}));
      if (exact) test_ok(batch.add("moe_iq4xs_m",iq4_m.kernel,{rows/iq_rows,m*used,1},{iq_rows,1,1},
          {x,gate,up,routes_b,act_m}));
      else test_ok(batch.add("moe_iq4xs_m",iq4_m.kernel,{(rows+iq_rows-1)/iq_rows,m*used,1},{iq_rows,1,1},
          {x,gate,up,routes_b,act_m,u(hidden),u(rows),u(used),u(m)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const std::string at=" m="+std::to_string(m)+" used="+std::to_string(used)+" set "+std::to_string(pattern);
      identical("moe_iq4xs_m"+at,act,act_m,activations);
      test_require(std::all_of(single_tail,single_tail+width,[](float value){ return value==-777.f; }),
                   "moe_iq4xs wrote past the last expert"+at);
      test_require(std::all_of(act_tail,act_tail+width,[](float value){ return value==-777.f; }),
                   "moe_iq4xs_m wrote an inactive row"+at);
      if (partial || edges || short_expert) continue;
      // The down projections of the same routes: moe_q4k_m against moe_q4k per token, each slot's input its own row.
      const auto e_act=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*used*width,1.f));
      const size_t values=size_t(m)*used*hidden;
      auto out=make(values), out_m=make(values+hidden);
      auto* tail=out_m.template data<float>()+values;
      std::fill_n(tail,hidden,-777.f);
      auto downs=test_value(ZeBatch::create(context,m+1));
      for (uint32_t t=0;t<m;++t)
        test_ok(downs.add("moe_q4k",q4k.kernel,{hidden/128,used,1},{128,1,1},{ZeArg(e_act,size_t(t)*used*width*4),down,
            ZeArg(routes_b,size_t(t)*2*used*4),ZeArg(out,size_t(t)*used*hidden*4),u(width),u(hidden),u(width)}));
      if (exact) test_ok(downs.add("moe_q4k_m",q4k_m.kernel,{hidden/128,m*used,1},{128,1,1},
          {e_act,down,routes_b,out_m}));
      else test_ok(downs.add("moe_q4k_m",q4k_m.kernel,{hidden/128,m*used,1},{128,1,1},
          {e_act,down,routes_b,out_m,u(width),u(hidden),u(width),u(used),u(m)}));
      test_ok(downs.prepare());
      test_ok(downs.run());
      identical("moe_q4k_m"+at,out,out_m,values);
      test_require(std::all_of(tail,tail+hidden,[](float value){ return value==-777.f; }),
                   "moe_q4k_m wrote an inactive row"+at);
    }
}
}

int main(int argc, char** argv) {
  test_require(argc==2 || (argc==3 && std::string_view(argv[2])=="8"),"usage: qwen4_ze_tokens_test KERNEL_DIR [8]");
  wide=argc==3;
  auto context=test_value(ZeContext::create());
  std::mt19937 rng(11);
  for (const auto type:{GgufType::Q5_K,GgufType::Q6_K}) dense(*context,argv[1],type,rng);
  if (!wide) shared_embedding(*context,argv[1],rng);
  hyper(*context,argv[1],rng);
  if (wide) for (uint32_t tile:{16u,32u}) hyper(*context,argv[1],rng,tile);
  shared_router(*context,argv[1]);
  batched(*context,argv[1],rng);
  recurrent(*context,argv[1],rng,2,4,few());
  if (wide) recurrent(*context,argv[1],rng,3,9,{3});
  engram(*context,argv[1],rng);
  experts<4>(*context,argv[1],rng);
  experts<8>(*context,argv[1],rng);
  if (wide) for (uint32_t tile:{16u,32u}) experts<8>(*context,argv[1],rng,tile);
  bf16(*context,argv[1],rng);
}
