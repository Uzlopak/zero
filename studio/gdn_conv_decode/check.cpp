// The fused gdn_conv_decode against the shipped conv followed by gdn_decode: every bit of mixed, history, delta and
// state over several tokens, then the time of 30 layers of each. Not part of the build.
// Usage: check OLD_DIR NEW_DIR [bits]   (conv.bin and gdn_decode.bin; gdn_conv_decode.bin; README.md)
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <limits>
#include <string>
#include <vector>
using namespace zero;
namespace {
constexpr uint32_t H=64, V=32, W=128;
constexpr size_t guard=64;  // floats after every written buffer that must keep their fill
struct Layer { ZeBuffer mixed, history, delta, state; };
struct Sizes { size_t mixed=H*W, history=size_t(H)*W*3, delta=V*W, state=size_t(V)*W*W; };

ZeBuffer device(ZeContext& c,const std::vector<float>& values) {
  auto b=test_value(ZeBuffer::create(c,values.size()*4,ZeMemory::device));
  test_ok(c.copy(b.data<char>(),values.data(),values.size()*4));
  return b;
}
std::vector<float> read(ZeContext& c,const ZeBuffer& b,size_t floats) {
  std::vector<float> out(floats);
  test_ok(c.copy(out.data(),b.data<char>(),floats*4));
  return out;
}
std::vector<float> fill(std::mt19937& rng,size_t n,float scale,int special) {
  auto v=qwen4_test_noise(rng,n+guard,scale);
  if (special==1) std::fill(v.begin(),v.end(),0.f);
  if (special==2)
    for (size_t i=0;i<n;i+=97)
      v[i]=(i/97)%3==0?std::numeric_limits<float>::quiet_NaN():(i/97)%3==1?std::numeric_limits<float>::infinity()
                                                                          :-std::numeric_limits<float>::infinity();
  return v;
}
void same(const char* what,const std::vector<float>& old_bits,const std::vector<float>& new_bits,int token,int special) {
  size_t count=0;
  for (size_t i=0;i<old_bits.size();++i)
    if (std::bit_cast<uint32_t>(old_bits[i])!=std::bit_cast<uint32_t>(new_bits[i])) {
      if (count<6 || (i%4096==0 && count<100000))
        std::printf("DIFF %s special %d token %d at %zu: old %g (%08x) new %g (%08x)\n",what,special,token,i,
                    old_bits[i],std::bit_cast<uint32_t>(old_bits[i]),new_bits[i],std::bit_cast<uint32_t>(new_bits[i]));
      ++count;
    }
  if (count) {
    std::printf("%zu floats of %s differ\n",count,what);
    for (size_t head:{size_t(0),size_t(16)}) {
      double total=0;
      for (size_t i=0;i<128;++i) total+=double(new_bits[head*128+i])*new_bits[head*128+i];
      std::printf("head %zu new norm^2 %.6f; old halves:",head,total);
      for (size_t h=0;h<16;++h) {
        double part=0;
        for (size_t i=0;i<8;++i) part+=double(old_bits[head*128+h*8+i])*old_bits[head*128+h*8+i];
        std::printf(" %.4f",part);
      }
      std::printf("\n");
    }
    // The debug variant leaves its half sums, totals and roots behind mixed.
    if (new_bits.size()==8192+guard) {
      std::printf("behind mixed:");
      for (size_t i=8192;i<new_bits.size();++i) std::printf("%s%g",(i%8)?" ":"\n  ",new_bits[i]);
      std::printf("\n");
    }
    std::exit(1);
  }
}
}
int main(int argc,char** argv) {
  test_require(argc>=3,"usage: check OLD_DIR NEW_DIR [bits]");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto conv=test_value(Qwen4ZeKernel::load(c,argv[1],"conv"));
  const auto gdn=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_decode"));
  const auto fused=test_value(Qwen4ZeKernel::load(c,argv[2],"gdn_conv_decode"));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const Sizes n;
  const auto step1=qwen4_test_upload(c,std::vector<uint32_t>{5,1,std::bit_cast<uint32_t>(1e-6f),0});
  const auto step0=qwen4_test_upload(c,std::vector<uint32_t>{5,0,std::bit_cast<uint32_t>(1e-6f),0});
  const auto record=[&](ZeBatch& old_batch,ZeBatch& new_batch,const ZeBuffer& x,const ZeBuffer& w,const ZeBuffer& dt,
                        const ZeBuffer& a,const ZeBuffer& alpha,const ZeBuffer& beta,const ZeBuffer& step,Layer& o,Layer& f) {
    test_ok(old_batch.add("conv",conv.kernel,{H,1,1},{128,1,1},{x,w,o.mixed,o.history,step,u(H),u(32),u(0)}));
    test_ok(old_batch.add("gdn_decode",gdn.kernel,{2,V,1},{128,1,1},{o.mixed,dt,a,o.delta,o.state,alpha,beta,step}));
    test_ok(new_batch.add("gdn_conv_decode",fused.kernel,{16,1,1},{512,1,1},
                          {x,dt,a,f.delta,f.state,alpha,beta,step,w,f.mixed,f.history}));
  };
  // Bits: 0 noise, 1 zeros, 2 NaN and infinities in the inputs, 3 large values, 4 no token.
  for (int special=0;special<5;++special) {
    std::mt19937 rng(11+special);
    const float scale=special==3?30.f:0.3f;
    const int kind=special>=3?0:special;
    const auto w=device(c,fill(rng,size_t(H)*W*4,1.f,kind==2?0:kind));
    auto rates=fill(rng,V,.5f,0);
    for (auto& r:rates) r=-std::abs(r)-.01f;
    const auto a=device(c,rates);
    const auto dt=device(c,fill(rng,V,1.f,0));
    const auto history=fill(rng,n.history,scale,kind), state=fill(rng,n.state,scale,kind);
    const auto mixed=fill(rng,n.mixed,scale,0), delta=fill(rng,n.delta,scale,0);
    Layer o{device(c,mixed),device(c,history),device(c,delta),device(c,state)};
    Layer f{device(c,mixed),device(c,history),device(c,delta),device(c,state)};
    for (int token=0;token<4;++token) {
      const auto x=device(c,fill(rng,size_t(H)*W,scale,kind));
      const auto alpha=device(c,fill(rng,V,special==3?200.f:4.f,0)), beta=device(c,fill(rng,V,special==3?100.f:4.f,0));
      auto old_batch=test_value(ZeBatch::create(c,2)), new_batch=test_value(ZeBatch::create(c,1));
      record(old_batch,new_batch,x,w,dt,a,alpha,beta,special==4?step0:step1,o,f);
      test_ok(old_batch.prepare());
      test_ok(new_batch.prepare());
      test_ok(old_batch.run());
      test_ok(new_batch.run());
      same("mixed",read(c,o.mixed,n.mixed+guard),read(c,f.mixed,n.mixed+guard),token,special);
      same("history",read(c,o.history,n.history+guard),read(c,f.history,n.history+guard),token,special);
      same("delta",read(c,o.delta,n.delta+guard),read(c,f.delta,n.delta+guard),token,special);
      same("state",read(c,o.state,n.state+guard),read(c,f.state,n.state+guard),token,special);
    }
    std::printf("case %d: 4 tokens, mixed history delta state bit identical\n",special);
    std::fflush(stdout);
  }
  if (argc>3 && std::string(argv[3])=="bits") return 0;
  // Time: 30 layers as the engine chains them.
  constexpr uint32_t layers=30;
  std::mt19937 rng(3);
  const auto dt=device(c,fill(rng,V,1.f,0));
  auto rates=fill(rng,V,.5f,0);
  for (auto& r:rates) r=-std::abs(r)-.01f;
  const auto a=device(c,rates), alpha=device(c,fill(rng,V,4.f,0)), beta=device(c,fill(rng,V,4.f,0));
  std::vector<ZeBuffer> xs, ws;
  std::vector<Layer> olds, news;
  for (uint32_t i=0;i<layers;++i) {
    xs.push_back(device(c,fill(rng,size_t(H)*W,.3f,0)));
    ws.push_back(device(c,fill(rng,size_t(H)*W*4,1.f,0)));
    for (auto* set:{&olds,&news})
      set->push_back({device(c,fill(rng,n.mixed,.3f,0)),device(c,fill(rng,n.history,.3f,0)),
                      device(c,fill(rng,n.delta,.3f,0)),device(c,fill(rng,n.state,.1f,0))});
  }
  auto old_batch=test_value(ZeBatch::create(c,2*layers)), new_batch=test_value(ZeBatch::create(c,layers));
  for (uint32_t i=0;i<layers;++i) record(old_batch,new_batch,xs[i],ws[i],dt,a,alpha,beta,step1,olds[i],news[i]);
  test_ok(old_batch.prepare());
  test_ok(new_batch.prepare());
  std::vector<double> wall[2], gpu[2];
  ZeBatch* both[2]{&old_batch,&new_batch};
  for (int r=0;r<60;++r)
    for (int j=0;j<2;++j) {
      const int k=r&1?1-j:j;
      const auto from=std::chrono::steady_clock::now();
      test_ok(both[k]->run());
      wall[k].push_back(std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-from).count());
    }
  for (int r=0;r<30;++r)
    for (int j=0;j<2;++j) {
      test_ok(both[j]->run(true));
      gpu[j].push_back(test_value(both[j]->timings()).total_ms);
    }
  for (int k=0;k<2;++k) {
    std::ranges::sort(wall[k]);
    std::ranges::sort(gpu[k]);
    std::printf("%s 30 layers: wall median %.3f ms (quartiles %.3f %.3f), profiled GPU median %.3f ms\n",
                k?"gdn_conv_decode ":"conv + gdn_decode",wall[k][wall[k].size()/2],wall[k][wall[k].size()/4],
                wall[k][3*wall[k].size()/4],gpu[k][gpu[k].size()/2]);
  }
}
