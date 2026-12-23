// The gate and the norm of hc_pack over many inputs. With x = 0 and block = w = 1 every channel of a stream becomes its gate,
// so x shows the gate itself and the norm's input is known. gate KERNEL.bin DISPATCHES
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cmath>
#include <cstdio>
#include <cstring>
using namespace zero;
struct Worst { double shipped=0,gpu=0,ref=0; size_t n=0,other=0; };
static void note(Worst& w, float got, float want, double exact) {
  ++w.n;
  if (want==0.f || !std::isfinite(want)) { w.other+=got!=want; return; }
  w.shipped=std::max(w.shipped,std::abs(double(got)-want)/std::abs(double(want)));
  w.gpu=std::max(w.gpu,std::abs(got-exact)/exact); w.ref=std::max(w.ref,std::abs(want-exact)/exact);
}
int main(int argc, char** argv) {
  if (argc!=3) return 1;
  auto context=test_value(ZeContext::create()); auto& c=*context;
  constexpr uint32_t tokens=1024, streams=tokens*4, hidden=2048;
  std::mt19937 rng(11);
  const auto device=[&](const std::vector<float>& v) {
    auto b=test_value(ZeBuffer::create(c,v.size()*4,ZeMemory::device)); test_ok(c.copy(b.data<char>(),v.data(),v.size()*4)); return b; };
  const std::vector<float> zero(size_t(streams)*hidden,0.f);
  std::vector<float> low(size_t(tokens)*260,0.f), x(zero.size()), norms(streams);
  const auto bx=device(zero), bp=device(zero), bw=device(std::vector<float>(4*hidden,1.f)), bb=device(std::vector<float>(size_t(tokens)*hidden,1.f)),
      bl=device(low), bn=device(norms);
  auto module=test_value(ZeModule::load(c,argv[1])); auto kernel=test_value(module.kernel("hc_pack")); auto batch=test_value(ZeBatch::create(c,1));
  test_ok(batch.add("p",kernel,{streams,1,1},{128,1,1},{bx,bw,bp,bn,bb,bl,ZeArg::f32(1e-6f),ZeArg::u32(1)})); test_ok(batch.prepare());
  constexpr float edge[]={-INFINITY,-105.f,-88.7f,-87.f,-60.f,-20.f,-1.f,0.f,1.f,20.f,60.f,105.f,INFINITY}; constexpr int ranges=12;
  Worst gates[ranges], roots;
  for (int d=0;d<std::atoi(argv[2]);++d) {
    for (uint32_t t=0;t<tokens;++t) for (int g=0;g<4;++g) {
      const float u=float(rng())/4294967296.f*2-1; const uint32_t mode=rng()%8; float v=u*(mode<2?120.f:mode<6?20.f:1.f);
      if (mode==7) { const uint32_t q=rng(); std::memcpy(&v,&q,4); if (std::isnan(v)) v=0.f; }
      low[t*260+256+g]=v;
    }
    test_ok(c.copy(bl.data<char>(),low.data(),low.size()*4)); test_ok(c.copy(bx.data<char>(),zero.data(),zero.size()*4)); test_ok(batch.run());
    test_ok(c.copy(x.data(),bx.data<char>(),x.size()*4)); test_ok(c.copy(norms.data(),bn.data<char>(),norms.size()*4));
    for (uint32_t s=0;s<streams;++s) {
      const float v=low[size_t(s/4)*260+256+s%4], got=x[size_t(s)*hidden];
      int i=0; while (i<ranges-1 && v>=edge[i+1]) ++i;
      note(gates[i],got,2.f/(1.f+std::exp(-v)),2.0/(1.0+std::exp(-double(v))));
      float dot=got*got; for (int j=0;j<3;++j) dot=std::fma(got,got,dot);
      const float part=(((dot+dot)+dot)+dot)*8.f; float sum=0.f; for (int p=0;p<16;++p) sum+=part;
      const float in=sum*(1.f/2048.f)+1e-6f; note(roots,norms[s],float(1.0/std::sqrt(double(in))),1.0/std::sqrt(double(in)));
    }
  }
  std::printf("relative, worst                kernel-reference  kernel-exact  reference-exact  values  other zero or infinity\n");
  for (int i=0;i<ranges;++i) std::printf("gate  %8.4g to %8.4g   %.2e  %.2e  %.2e  %zu  %zu\n",edge[i],edge[i+1],gates[i].shipped,gates[i].gpu,gates[i].ref,gates[i].n,gates[i].other);
  std::printf("norm                           %.2e  %.2e  %.2e  %zu  %zu\n",roots.shipped,roots.gpu,roots.ref,roots.n,roots.other);
}
