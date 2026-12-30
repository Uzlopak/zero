// check OLD NEW ROUNDS [KERNEL]: KERNEL (default hc_up_mix_row) of two build/ze folders as one-token decoding runs
// it: 2048 channels, 260 low values. Bit for bit over `mixed` on several kinds of input, then both timed over 40
// layers that each have their own weights and norm, as a token's layers do.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kLows=260, kRow=212, L=40;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); }
std::vector<uint8_t> read(ZeContext& c,ZeBuffer& b) {
  auto stage=test_value(ZeBuffer::create(c,b.size())); test_ok(c.copy(stage.mapped(),b.data<char>(),b.size()));
  std::vector<uint8_t> v(b.size()); std::memcpy(v.data(),stage.data<char>(),v.size()); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==4 || argc==5,"check OLD NEW ROUNDS [KERNEL]");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const int rounds=atoi(argv[3]);
  const char* name=argc==5?argv[4]:"hc_up_mix_row";
  auto old_kernel=test_value(Qwen4ZeKernel::load(c,argv[1],name));
  auto new_kernel=test_value(Qwen4ZeKernel::load(c,argv[2],name));
  std::mt19937 rng(11);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const size_t up_bytes=size_t(kWidth)*kRow*4;
  auto low=device(c,1088), up=device(c,L*up_bytes), residual=device(c,32768), norm=device(c,L*32768), norms=device(c,64),
       mixed=device(c,L*8256);
  { std::vector<uint32_t> v(up.size()/4); for (auto& x:v) x=uint32_t(rng()); upload(c,up,v.data(),up.size()); }
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,6.1e-5f,-6.0e-5f,65504.0f,65520.0f,-70000.0f,3e38f,
                         std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0x7fc00000u),1.0009766f,-2.0000002f};
  const char* kinds[]={"ordinary","large","specials","tiny"};
  auto a_batch=test_value(ZeBatch::create(c,L)), b_batch=test_value(ZeBatch::create(c,L));
  const auto add=[&](ZeBatch& b,const Qwen4ZeKernel& k,uint32_t l) {
    test_ok(b.add("up",k.kernel,{1,kWidth/16,1},{64,1,1},
        {low,ZeArg(up,l*up_bytes),residual,ZeArg(norm,size_t(l)*32768),norms,ZeArg(mixed,size_t(l)*8256),u(1),u(kWidth),u(kLows)}));
  };
  for (uint32_t l=0;l<L;++l) { add(a_batch,old_kernel,l); add(b_batch,new_kernel,l); }
  test_ok(a_batch.prepare()); test_ok(b_batch.prepare());
  size_t checked=0;
  for (int kind=0;kind<4;++kind) for (int seed=0;seed<8;++seed) {
    const float scale=kind==1?3000.f:kind==3?1e-5f:1.f;
    std::vector<float> lv(1088/4), r(32768/4), w(norm.size()/4), n(16);
    for (auto& v:lv) v=unit()/65.f; for (auto& v:w) v=unit(); for (auto& v:n) v=unit();
    for (auto& v:r) v=kind==2 && rng()%5==0 ? special[rng()%std::size(special)] : unit()*scale;
    upload(c,low,lv.data(),1088); upload(c,residual,r.data(),32768); upload(c,norm,w.data(),norm.size()); upload(c,norms,n.data(),64);
    const std::vector<uint8_t> guard(mixed.size(),0xcd);
    upload(c,mixed,guard.data(),mixed.size()); test_ok(a_batch.run());
    const auto want=read(c,mixed);
    upload(c,mixed,guard.data(),mixed.size()); test_ok(b_batch.run());
    const auto got=read(c,mixed);
    size_t wrong=0,written=0;
    for (size_t i=0;i<want.size();++i) { wrong+=got[i]!=want[i]; written+=want[i]!=0xcd; }
    if (wrong || !written) { std::printf("%s seed %d WRONG (%zu bytes differ, %zu written)\n",kinds[kind],seed,wrong,written); return 1; }
    ++checked;
  }
  std::printf("same bits: %zu inputs x %u layers\n",checked,L);
  if (!rounds) return 0;
  std::vector<double> a,b;
  for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
    const int j=(q+r)&1; ZeBatch& batch=j?b_batch:a_batch;
    test_ok(batch.run(true));
    const auto t=test_value(batch.timings());
    if (r>=3) (j?b:a).push_back(t.total_ms*1000/L);
  }
  const auto spread=[](std::vector<double>& v){ std::ranges::sort(v); return std::array<double,3>{v[v.size()/10],v[v.size()/2],v[v.size()*9/10]}; };
  const auto x=spread(a), y=spread(b);
  std::printf("us a layer, %d rounds: old %.3f (%.3f-%.3f), new %.3f (%.3f-%.3f), speed %.3f\n",
              rounds,x[1],x[0],x[2],y[1],y[0],y[2],x[1]/y[1]);
  return 0;
}
