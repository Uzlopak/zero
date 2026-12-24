#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <vector>
using namespace zero;
namespace {
constexpr uint32_t width=2048, streams=4, lows=260, rank=256, wide=width*streams;
constexpr size_t guard=64;
constexpr uint8_t sentinel=0xa5;
void check(ZeContext& ctx,const ZeKernel& norm,const ZeKernel& mix,const ZeKernel& pack,
           const ZeKernel& fused,uint32_t m,uint32_t seed) {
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
  const size_t bytes=size_t(m)*width*2;
  auto products=alloc(size_t(m)*wide*4),norms=alloc(size_t(m)*streams*4),mixed=alloc(size_t(m)*width*4);
  auto a=alloc(bytes+guard),b=alloc(bytes+guard),c=alloc(bytes+guard),d=alloc(bytes+guard);
  std::vector<uint8_t> initial(bytes+guard,sentinel),av(initial.size()),bv(initial.size()),cv(initial.size()),dv(initial.size());
  for (const auto* p:{&a,&b,&c,&d}) test_ok(ctx.copy(p->mapped(),initial.data(),initial.size()));
  const auto u=ZeArg::u32;
  auto baseline=test_value(ZeBatch::create(ctx,3));
  test_ok(baseline.add("norm",norm,{streams*m,1,1},{128,1,1},
      {residual,weight,products,norms,mixed,low,ZeArg::f32(1e-6f),u(0)}));
  test_ok(baseline.add("mix",mix,{m/32,width/64,1},{64,1,1},
      {tiles,up,residual,weight,norms,mixed,u(m),u(width),u(rank)}));
  test_ok(baseline.add("pack",pack,{qwen4_pack_groups(m,width),1,1},{128,1,1},{mixed,a,b,u(m),u(width)}));
  test_ok(baseline.prepare());
  test_ok(baseline.run());
  auto trial=test_value(ZeBatch::create(ctx,1));
  test_ok(trial.add("fused",fused,{m/32,width/64,1},{64,1,1},
      {tiles,up,residual,weight,norms,c,d,u(m),u(width),u(rank)}));
  test_ok(trial.prepare());
  test_ok(trial.run());
  test_ok(ctx.copy(av.data(),a.mapped(),av.size()));
  test_ok(ctx.copy(bv.data(),b.mapped(),bv.size()));
  test_ok(ctx.copy(cv.data(),c.mapped(),cv.size()));
  test_ok(ctx.copy(dv.data(),d.mapped(),dv.size()));
  test_require(av==cv && bv==dv,"packed FP16 values and errors are bit identical");
  test_require(std::all_of(cv.begin()+std::ptrdiff_t(bytes),cv.end(),[](auto v){return v==sentinel;}) &&
               std::all_of(dv.begin()+std::ptrdiff_t(bytes),dv.end(),[](auto v){return v==sentinel;}),"output guards");
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: hc_pack_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create(false));
  const auto load=[&](const char* dir,const char* name){return test_value(Qwen4ZeKernel::load(*ctx,dir,name));};
  auto norm=load(argv[1],"hc_pack"),mix=load(argv[1],"hc_up_mix_batch16"),pack=load(argv[1],"f16_pack_tiled");
  auto fused=load(argv[1],"hc_up_mix_gdn");
  const auto& info=fused.kernel.info();
  test_require(info.argument_count==10 && info.subgroup_size==8 && info.registers==256 && !info.spill_bytes &&
               !info.private_bytes,"fused ABI and resources");
  for (uint32_t m:{32u,64u,96u,512u,1024u}) check(*ctx,norm.kernel,mix.kernel,pack.kernel,fused.kernel,m,17+m);
}
