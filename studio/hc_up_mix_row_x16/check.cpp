// check OLD NEW ROUNDS: hc_up_mix_row + f16_pack_tiled (from OLD, a build/ze folder) against hc_up_mix_row_x16 (from
// NEW), as one-token decode runs them (2048 channels, 8 packed rows of which row 0 is read). Bit for bit over `mixed`
// and row 0 of x16 and x16lo; every other byte of x16 and x16lo must stay as it was. Then both timed, a layer each.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t kWidth=2048, kLows=260, kRow=212;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,ZeBuffer& b,const void* data,size_t bytes,size_t at=0) { test_ok(c.copy(b.data<char>()+at,data,bytes)); }
std::vector<uint8_t> read(ZeContext& c,ZeBuffer& b) {
  auto stage=test_value(ZeBuffer::create(c,b.size())); test_ok(c.copy(stage.mapped(),b.data<char>(),b.size()));
  std::vector<uint8_t> v(b.size()); std::memcpy(v.data(),stage.data<char>(),v.size()); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==4,"check OLD NEW ROUNDS");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const std::string old_dir=argv[1], new_dir=argv[2]; const int rounds=atoi(argv[3]);
  auto up_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"hc_up_mix_row"));
  auto pack_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"f16_pack_tiled"));
  auto fused_kernel=test_value(Qwen4ZeKernel::load(c,new_dir,"hc_up_mix_row_x16"));
  std::mt19937 rng(11);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const std::array<uint32_t,3> pack_grid{qwen4_pack_groups(1,kWidth),1,1};
  constexpr uint32_t L=40;
  const size_t up_bytes=size_t(kWidth)*kRow*4;
  auto low=device(c,1088), up=device(c,L*up_bytes), residual=device(c,32768), norm=device(c,L*32768), norms=device(c,64),
       mixed=device(c,L*8256), x16=device(c,L*32768), x16lo=device(c,L*32768);
  { std::vector<uint32_t> v(up.size()/4); for (auto& x:v) x=uint32_t(rng()); upload(c,up,v.data(),up.size()); }
  const float special[]={0.0f,-0.0f,1e-40f,-1e-40f,6.1e-5f,-6.0e-5f,65504.0f,65520.0f,-70000.0f,3e38f,
                         std::bit_cast<float>(0x7f800000u),std::bit_cast<float>(0x7fc00000u),1.0009766f,-2.0000002f};
  const char* names[]={"ordinary","large","specials","tiny"};
  auto old=test_value(ZeBatch::create(c,2)), fused=test_value(ZeBatch::create(c,1));
  const auto add_up=[&](ZeBatch& b,uint32_t l) {
    test_ok(b.add("up",up_kernel.kernel,{1,kWidth/16,1},{64,1,1},
        {low,ZeArg(up,l*up_bytes),residual,ZeArg(norm,size_t(l)*32768),norms,ZeArg(mixed,size_t(l)*8256),u(1),u(kWidth),u(kLows)}));
  };
  const auto add_pack=[&](ZeBatch& b,uint32_t l) {
    test_ok(b.add("pack",pack_kernel.kernel,pack_grid,{128,1,1},
        {ZeArg(mixed,size_t(l)*8256),ZeArg(x16,size_t(l)*32768),ZeArg(x16lo,size_t(l)*32768),u(8),u(kWidth)}));
  };
  const auto add_fused=[&](ZeBatch& b,uint32_t l) {
    test_ok(b.add("fused",fused_kernel.kernel,{1,kWidth/16,1},{64,1,1},
        {low,ZeArg(up,l*up_bytes),residual,ZeArg(norm,size_t(l)*32768),norms,ZeArg(mixed,size_t(l)*8256),u(1),u(kWidth),u(kLows),
         ZeArg(x16,size_t(l)*32768),ZeArg(x16lo,size_t(l)*32768)}));
  };
  add_up(old,0); add_pack(old,0); add_fused(fused,0); test_ok(old.prepare()); test_ok(fused.prepare());
  for (int kind=0;kind<4;++kind) for (int seed=0;seed<4;++seed) {
    const float scale=kind==1?3000.f:kind==3?1e-5f:1.f;
    std::vector<float> lv(1088/4), r(32768/4), w(32768/4), n(16);
    for (auto& v:lv) v=unit()/65.f; for (auto& v:w) v=unit(); for (auto& v:n) v=unit();
    for (auto& v:r) v=kind==2 && rng()%5==0 ? special[rng()%std::size(special)] : unit()*scale;
    upload(c,low,lv.data(),1088); upload(c,residual,r.data(),32768); upload(c,norm,w.data(),32768); upload(c,norms,n.data(),64);
    const auto clear=[&]{
      std::vector<uint8_t> guard(32768,0xcd), zero(8256,0);
      upload(c,x16,guard.data(),32768); upload(c,x16lo,guard.data(),32768); upload(c,mixed,zero.data(),8256);
    };
    clear(); test_ok(old.run());
    const auto want_mixed=read(c,mixed), want=read(c,x16), want_lo=read(c,x16lo);
    clear(); test_ok(fused.run());
    const auto got_mixed=read(c,mixed), got=read(c,x16), got_lo=read(c,x16lo);
    size_t wrong_mixed=0,wrong=0,wrong_lo=0,stray=0;
    for (size_t i=0;i<8256;++i) wrong_mixed+=got_mixed[i]!=want_mixed[i];
    for (size_t i=0;i<32768;++i) {
      const bool row0=i<size_t(256)*kWidth/16 && i%256<32;
      if (row0) { wrong+=got[i]!=want[i]; wrong_lo+=got_lo[i]!=want_lo[i]; }
      else stray+=(got[i]!=0xcd)+(got_lo[i]!=0xcd);
    }
    const bool same=!wrong_mixed && !wrong && !wrong_lo && !stray;
    std::printf("%-9s seed %d %s (mixed %zu, x16 %zu, x16lo %zu bytes differ, %zu stray)\n",
                names[kind],seed,same?"same bits":"WRONG",wrong_mixed,wrong,wrong_lo,stray);
    if (!same && getenv("DUMP")) for (size_t at:{size_t(0),size_t(16),size_t(256),size_t(512)}) {
      uint16_t a[4],b[4],m[4]; std::memcpy(a,want.data()+at,8); std::memcpy(b,got.data()+at,8); std::memcpy(m,got_lo.data()+at,8);
      std::printf("  byte %zu want %04x %04x %04x %04x got %04x %04x %04x %04x lo %04x %04x\n",at,a[0],a[1],a[2],a[3],b[0],b[1],b[2],b[3],m[0],m[1]);
    }
    if (!same) return 1;
  }
  if (!rounds) return 0;
  auto a_batch=test_value(ZeBatch::create(c,2*L)), b_batch=test_value(ZeBatch::create(c,L));
  for (uint32_t l=0;l<L;++l) { add_up(a_batch,l); add_pack(a_batch,l); add_fused(b_batch,l); }
  test_ok(a_batch.prepare()); test_ok(b_batch.prepare());
  std::vector<double> a,b,up_us,pack_us,fused_us;
  for (int r=0;r<rounds+3;++r) for (int q=0;q<2;++q) {
    const int j=(q+r)&1; ZeBatch& batch=j?b_batch:a_batch;
    test_ok(batch.run(true));
    const auto t=test_value(batch.timings());
    if (r<3) continue;
    (j?b:a).push_back(t.total_ms*1000/L);
    double first=0,second=0; for (size_t i=0;i<t.dispatch_ms.size();++i) (j||!(i&1)?first:second)+=t.dispatch_ms[i];
    if (j) fused_us.push_back(first*1000/L); else { up_us.push_back(first*1000/L); pack_us.push_back(second*1000/L); }
  }
  const auto median=[](std::vector<double>& v){ std::ranges::sort(v); return v[v.size()/2]; };
  const double old_span=median(a), new_span=median(b);
  std::printf("us a layer, %d rounds: up %.2f + pack %.2f, span %.2f; fused %.2f, span %.2f; %.2f us a layer saved\n",
              rounds,median(up_us),median(pack_us),old_span,median(fused_us),new_span,old_span-new_span);
  return 0;
}
