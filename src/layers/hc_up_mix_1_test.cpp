// hc_up_mix_1 packed against itself unpacked and then f16_pack_tiled: mixed and row 0 of x16/x16lo, no other byte
// written. Unpacked it writes no byte of the planes it is given.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <random>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kLows=260, kRow=212;
constexpr size_t kResidual=size_t(kWidth)*4*4, kMixed=(size_t(kWidth)+16)*4, kTiles=32768, kLowBytes=1088;
constexpr uint8_t kGuard=0xcd;

struct Outputs { std::vector<uint8_t> mixed, x16, x16lo; };
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: hc_up_mix_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const std::string dir=argv[1];
  const auto up_kernel=test_value(Qwen4ZeKernel::load(c,dir,"hc_up_mix_1"));
  const auto pack_kernel=test_value(Qwen4ZeKernel::load(c,dir,"f16_pack_tiled"));
  std::mt19937 rng(11);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const std::array<uint32_t,3> pack_grid{qwen4_pack_groups(1,kWidth),1,1};
  const size_t up_bytes=size_t(kWidth)*kRow*4;
  const auto low=qwen4_test_device(c,kLowBytes), up=qwen4_test_device(c,up_bytes), residual=qwen4_test_device(c,kResidual),
      norm=qwen4_test_device(c,kResidual), norms=qwen4_test_device(c,64), mixed=qwen4_test_device(c,kMixed),
      x16=qwen4_test_device(c,kTiles), x16lo=qwen4_test_device(c,kTiles),
      unused=qwen4_test_device(c,kTiles), unused_lo=qwen4_test_device(c,kTiles);
  const auto upload=[&](const ZeBuffer& to, const auto& values) {
    test_require(values.size()*sizeof(values[0])==to.size(),"test data does not fill its buffer");
    test_ok(c.copy(to.mapped(),values.data(),to.size()));
  };
  std::vector<uint32_t> blocks(up.size()/4);
  for (auto& x:blocks) x=uint32_t(rng());
  upload(up,blocks);
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,6.1e-5f,-6.0e-5f,65504.0f,65520.0f,-70000.0f,3e38f,
                         std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0x7fc00000u),1.0009766f,-2.0000002f};
  const char* names[]={"ordinary","large","specials","tiny"};
  auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
  test_ok(old.add("up",up_kernel.kernel,{1,kWidth/16,1},{64,1,1},
      {low,up,residual,norm,norms,mixed,u(1),u(kWidth),u(kLows),unused,unused_lo,u(0)}));
  test_ok(old.add("pack",pack_kernel.kernel,pack_grid,{128,1,1},{mixed,x16,x16lo,u(8),u(kWidth)}));
  test_ok(fused.add("fused",up_kernel.kernel,{1,kWidth/16,1},{64,1,1},
      {low,up,residual,norm,norms,mixed,u(1),u(kWidth),u(kLows),x16,x16lo,u(1)}));
  test_ok(old.prepare());
  test_ok(fused.prepare());
  const auto run=[&](ZeBatch& batch) {
    upload(x16,std::vector<uint8_t>(kTiles,kGuard));
    upload(x16lo,std::vector<uint8_t>(kTiles,kGuard));
    upload(mixed,std::vector<uint8_t>(kMixed,0));
    upload(unused,std::vector<uint8_t>(kTiles,kGuard));
    upload(unused_lo,std::vector<uint8_t>(kTiles,kGuard));
    test_ok(batch.run());
    for (const ZeBuffer* plane:{&unused,&unused_lo})
      test_require(qwen4_test_read<uint8_t>(c,*plane)==std::vector<uint8_t>(kTiles,kGuard),"unpacked wrote a plane");
    return Outputs{qwen4_test_read<uint8_t>(c,mixed),qwen4_test_read<uint8_t>(c,x16),qwen4_test_read<uint8_t>(c,x16lo)};
  };
  for (int kind=0;kind<4;++kind)
    for (int seed=0;seed<4;++seed) {
      const float scale=kind==1?3000.f:kind==3?1e-5f:1.f;
      std::vector<float> lows(kLowBytes/4), values(kResidual/4), weights(kResidual/4), rms(16);
      for (auto& v:lows) v=unit()/65.f;
      for (auto& v:weights) v=unit();
      for (auto& v:rms) v=unit();
      for (auto& v:values) v=kind==2 && rng()%5==0 ? special[rng()%std::size(special)] : unit()*scale;
      upload(low,lows);
      upload(residual,values);
      upload(norm,weights);
      upload(norms,rms);
      const auto want=run(old), got=run(fused);
      const std::string at=std::string(names[kind])+" seed "+std::to_string(seed);
      test_require(got.mixed==want.mixed,"mixed differs: "+at);
      for (size_t i=0;i<kTiles;++i) {
        const bool row0=i<size_t(256)*kWidth/16 && i%256<32;
        test_require(got.x16[i]==(row0?want.x16[i]:kGuard),"x16 byte "+std::to_string(i)+": "+at);
        test_require(got.x16lo[i]==(row0?want.x16lo[i]:kGuard),"x16lo byte "+std::to_string(i)+": "+at);
      }
    }
}
