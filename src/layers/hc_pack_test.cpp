#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstring>
#include <vector>
using namespace zero;
namespace {
constexpr uint32_t width=2048, streams=4, lows=260, rank=256, wide=width*streams;
constexpr size_t guard=64;
constexpr uint8_t sentinel=0xa5;
// `live` rows of a recording made for `m`, as a reused prompt graph runs it: the group counts follow `live`, the
// arguments still say `m`, and the mix takes the count from the step header's second word.
void check(ZeContext& ctx,const ZeKernel& norm,const ZeKernel& mix,const ZeKernel& pack,
           const ZeKernel& fused,uint32_t m,uint32_t live,uint32_t seed) {
  std::mt19937 rng(seed);
  auto residual=qwen4_test_upload(ctx,qwen4_test_noise(rng,size_t(m)*wide,2.f));
  auto weight=qwen4_test_upload(ctx,qwen4_test_noise(rng,wide,1.5f));
  const auto rows=qwen4_test_noise(rng,size_t(m)*lows,1.f);
  auto low=qwen4_test_upload(ctx,rows);
  // Both up projections read tiles: value r of eight tokens side by side.
  std::vector<float> tiled(size_t(m)*rank);
  for (size_t t=0;t<m;++t)
    for (size_t r=0;r<rank;++r) tiled[t/8*8*rank+r*8+t%8]=rows[t*lows+r];
  auto tiles=qwen4_test_upload(ctx,tiled);
  auto up=qwen4_test_upload(ctx,qwen4_test_blocks(rng,wide,212,{208},0.001f));
  const auto alloc=[&](size_t n) { return test_value(ZeBuffer::create(ctx,n,ZeMemory::device_unfilled)); };
  const auto header=[&](uint32_t count) {
    auto buffer=test_value(ZeBuffer::create(ctx,16));
    const uint32_t words[4]{0,count,0,0};
    std::memcpy(buffer.mapped(),words,sizeof words);
    return buffer;
  };
  const auto every=header(m), few=header(live);
  const size_t bytes=size_t(m)*width*2;
  auto products=alloc(size_t(m)*wide*4),norms=alloc(size_t(m)*streams*4),mixed=alloc(size_t(m)*width*4);
  auto a=alloc(bytes+guard),b=alloc(bytes+guard),c=alloc(bytes+guard),d=alloc(bytes+guard);
  std::vector<uint8_t> initial(bytes+guard,sentinel),av(initial.size()),bv(initial.size()),cv(initial.size()),dv(initial.size());
  for (const auto* p:{&a,&b,&c,&d}) test_ok(ctx.copy(p->mapped(),initial.data(),initial.size()));
  const auto u=ZeArg::u32;
  auto baseline=test_value(ZeBatch::create(ctx,3));
  test_ok(baseline.add("norm",norm,{streams*m,1,1},{128,1,1},
      {residual,weight,products,norms,mixed,low,ZeArg::f32(1e-6f),u(0)}));
  test_ok(baseline.add("mix",mix,{(m+31)/32,width/64,1},{64,1,1},
      {tiles,up,residual,weight,norms,mixed,mixed,u(m),u(width),u(rank),u(0),ZeArg(every,4)}));
  test_ok(baseline.add("pack",pack,{qwen4_pack_groups(m,width),1,1},{128,1,1},{mixed,a,b,u(m),u(width)}));
  test_ok(baseline.prepare());
  test_ok(baseline.run());
  auto trial=test_value(ZeBatch::create(ctx,1));
  test_ok(trial.add("fused",fused,{(live+31)/32,width/64,1},{64,1,1},
      {tiles,up,residual,weight,norms,c,d,u(m),u(width),u(rank),u(1),ZeArg(few,4)}));
  test_ok(trial.prepare());
  test_ok(trial.run());
  test_ok(ctx.copy(av.data(),a.mapped(),av.size()));
  test_ok(ctx.copy(bv.data(),b.mapped(),bv.size()));
  test_ok(ctx.copy(cv.data(),c.mapped(),cv.size()));
  test_ok(ctx.copy(dv.data(),d.mapped(),dv.size()));
  // Rows up to the live ones rounded to eight count; the rest of the last group of 32 is scratch.
  const auto due=std::ptrdiff_t(size_t((live+7)/8*8)*width*2), written=std::ptrdiff_t(size_t((live+31)/32*32)*width*2);
  test_require(std::equal(av.begin(),av.begin()+due,cv.begin()) && std::equal(bv.begin(),bv.begin()+due,dv.begin()),
               "packed FP16 values and errors are bit identical");
  const auto kept=[](auto v){return v==sentinel;};
  test_require(std::all_of(cv.begin()+written,cv.end(),kept) && std::all_of(dv.begin()+written,dv.end(),kept),
               "output guards");
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: hc_pack_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create(false));
  const auto load=[&](const char* dir,const char* name){return test_value(Qwen4ZeKernel::load(*ctx,dir,name));};
  auto norm=load(argv[1],"hc_pack"),mix=load(argv[1],"hc_up_mix_32"),pack=load(argv[1],"f16_pack_tiled");
  const auto& info=mix.kernel.info();
  test_require(info.argument_count==12 && info.subgroup_size==8 && info.registers==256 && !info.spill_bytes &&
               !info.private_bytes,"fused ABI and resources");
  for (uint32_t m:{32u,64u,96u,512u,1024u}) check(*ctx,norm.kernel,mix.kernel,pack.kernel,mix.kernel,m,m,17+m);
  // Fewer live rows than recorded: groups with up to 16 live tokens skip the other sums, except at 65-80 rows.
  for (uint32_t live:{1u,8u,13u,16u,17u,32u,40u,49u,64u,65u,80u,81u,112u,120u})
    check(*ctx,norm.kernel,mix.kernel,pack.kernel,mix.kernel,128,live,200+live);
}
