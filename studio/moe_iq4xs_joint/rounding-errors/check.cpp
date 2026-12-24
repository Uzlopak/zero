// check ROUNDS SHIPPED_DIR CORRECTED_DIR: moe_iq4xs_joint against its version with rounding errors: bits with either half of the input zero, the
// distance of both from an exact calculation, then the time. T: tokens (8 routes each). Run from the repository root: routes.txt holds the expert
// lists of a real 528-token prompt, scaled to T. BOTH: the first kernel has the corrected tiles too, for comparing two versions of it.
// INPUT=zero or numbers: time with errors that are all zero, or as large as the values, in place of the real ones.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <sstream>
#include <string>
using namespace zero;
namespace {
constexpr uint32_t N=256,K=2048,W=512,S=8;
constexpr int kCodebook[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};
// Half-word of entry i, channel ch in the shipped tiles, and in the pairs' tiles: entries 0..3 before 4..7, each half values before errors.
size_t whole(size_t i,size_t ch,size_t width) { return (i/8*8*width+ch/32*256+ch/16%2*128+i%8*16)+ch%16; }
size_t paired(size_t i,size_t ch,size_t width,size_t error) { return i/8*16*width+ch/32*512+i%8/4*256+error*128+ch/16%2*64+i%4*16+ch%16; }
// One weight row as numbers, from the interleaved tensor (layout: ../reference/reference.cpp).
std::vector<double> weights(const std::vector<uint32_t>& words,size_t row) {
  const auto* w=reinterpret_cast<const uint8_t*>(words.data()); std::vector<double> o(K);
  for (size_t c=0;c<K;++c) { const size_t unit=((row/32)*(K/256)+c/256)*4352, h=(row/8)%4, lane=row%8, j=c%256/32, p=16*j+c%16, even=p&~size_t(1);
    const size_t at=unit+256+256*h+1024*(p/32)+32*((p%32)/4)+4*lane; const uint8_t a=w[at+even%4], b=w[at+even%4+1];
    const uint8_t raw=(p&1)?uint8_t((a>>4)|(b&0xf0)):uint8_t((a&0xf)|((b&0xf)<<4)); _Float16 d; uint16_t high; std::memcpy(&d,w+unit+64*h+2*lane,2); std::memcpy(&high,w+unit+64*h+16+2*lane,2);
    const int ls=((w[unit+64*h+32+4*lane+j/2]>>(4*(j%2)))&15)|(((high>>(2*j))&3)<<4);
    o[c]=double(d)*(ls-32)*kCodebook[c%32<16?raw&15:raw>>4]; }
  return o;
}
}
int main(int argc,char** argv) {
  test_require(argc==4,"check ROUNDS SHIPPED CORRECTED"); auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]);
  std::vector<Qwen4ZeKernel> k; for (int i=2;i<4;++i) k.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"moe_iq4xs_joint")));
  const uint32_t L=getenv("L")?atoi(getenv("L")):3; const bool same=getenv("BOTH"); const std::string input=getenv("INPUT")?getenv("INPUT"):"real"; std::mt19937 rng(5); const auto u=[](uint32_t v){return ZeArg::u32(v);};
  std::vector<std::vector<uint32_t>> lists; { std::ifstream f("studio/moe_q4k_f16/timing/routes.txt"); std::string line; while (std::getline(f,line)) { std::istringstream i(line); std::vector<uint32_t> v; uint32_t z; while (i>>z) v.push_back(z); if (v.size()==N) lists.push_back(v); } }
  test_require(!lists.empty(),"no route lists");
  std::vector<uint32_t> Ts{1024,512,256,128,32,8,2048}; if (getenv("T")) Ts={uint32_t(atoi(getenv("T")))};
  auto arena=test_value(ZeArena::create(c)); const auto device=[&](size_t bytes) { return test_value(arena.take((bytes+63)/64*64)); };
  const auto put=[&](const auto& v) { auto b=device(v.size()*sizeof(v[0])); test_ok(c.copy(b.template data<char>(),v.data(),v.size()*sizeof(v[0]))); return b; };
  const size_t wb=size_t(N)*W*K/256*136; std::vector<uint32_t> raw[2]; auto gate=device(wb*L), up=device(wb*L);
  for (int q=0;q<2;++q) { auto& v=raw[q]; v.resize(wb/4); for (auto& z:v) z=rng();
    for (size_t b=0;b<v.size();b+=1088) for (int h=0;h<4;++h) for (int i=0;i<4;++i) { const _Float16 d[2]={_Float16(1.5e-5*(1+rng()%8)),_Float16(1.5e-5*(1+rng()%8))}; std::memcpy(&v[b+h*16+i],d,4); }
    for (uint32_t l=0;l<L;++l) test_ok(c.copy((q?up:gate).data<char>()+l*wb,v.data(),wb)); }
  for (uint32_t T:Ts) {
    std::vector<uint32_t> cnt(N*L),st(N*L); uint32_t top=0;
    for (uint32_t l=0;l<L;++l) { const auto& real=lists[(l*7+3)%lists.size()]; uint32_t left=T*S;
      for (uint32_t e=0;e<N;++e) { auto& n=cnt[l*N+e]; n=std::min({uint32_t(double(real[e])*T/528+(rng()%1000)/1000.0),T,left}); left-=n; }
      for (uint32_t e=0;left;e=(e+1)%N) if (real[e]&&cnt[l*N+e]<T) { ++cnt[l*N+e]; --left; }
      uint32_t at=0; for (uint32_t e=0;e<N;++e) { st[l*N+e]=at; at+=(cnt[l*N+e]+7)/8*8; } top=std::max(top,at); }
    auto cb=put(cnt), sb=put(st); const size_t cells=size_t(top)*K, out=size_t(top)*W;
    // Activations as the model has them, around 1: FP16 value and rounding error.
    std::vector<float> x(cells); { std::normal_distribution<float> g; for (auto& v:x) v=g(rng); }
    std::vector<_Float16> hi(cells), both(cells*2), plain(cells*2), swapped(cells*2), large(cells*2);
    for (size_t i=0;i<top;++i) for (size_t ch=0;ch<K;++ch) { const float v=x[i*K+ch]; const auto h=_Float16(v); hi[whole(i,ch,K)]=h; both[paired(i,ch,K,0)]=plain[paired(i,ch,K,0)]=swapped[paired(i,ch,K,1)]=large[paired(i,ch,K,0)]=large[paired(i,ch,K,1)]=h; both[paired(i,ch,K,1)]=_Float16(v-float(h)); }
    auto values=put(hi), pairs=put(both), noerrors=put(plain), novalues=put(swapped), numbers=put(large); const auto& timed=input=="zero"?noerrors:input=="numbers"?numbers:pairs; auto y=device(out*2), ye=device(out*4);
    const auto batch=[&](size_t q,const ZeBuffer& a,uint32_t layers) { auto z=test_value(ZeBatch::create(c,layers));
      for (uint32_t l=0;l<layers;++l) test_ok(z.add("q",k[q].kernel,{(T+63)/64,W/32,N},{32,1,1},{a,ZeArg(gate,l*wb),ZeArg(cb,l*N*4),ZeArg(up,l*wb),ZeArg(sb,l*N*4),q||same?ye:y,u(K),u(W),u(T)},true));
      test_ok(z.prepare()); return z; };
    using Out=std::vector<_Float16>; const auto mark=std::bit_cast<_Float16>(uint16_t(0x7d12)); const auto bits=[](_Float16 v) { return std::bit_cast<uint16_t>(v); };
    const auto run=[&](size_t q,const ZeBuffer& a) { Out o(out*(q||same?2:1),mark); auto& b=q||same?ye:y; test_ok(c.copy(b.data<char>(),o.data(),o.size()*2)); auto z=batch(q,a,1); test_ok(z.run()); test_ok(c.copy(o.data(),b.data<char>(),o.size()*2)); return o; };
    if (same) { const auto a=run(0,pairs), b=run(1,pairs); size_t d=0; for (size_t i=0;i<a.size();++i) d+=bits(a[i])!=bits(b[i]); std::printf("%u tokens: %zu of %zu values and errors differ\n",T,d,a.size()); }
    else {
    const auto old=run(0,values), one=run(1,noerrors), two=run(1,novalues), full=run(1,pairs); size_t d1=0,d2=0,d3=0,left[3]{};
    for (size_t i=0;i<top;++i) for (size_t ch=0;ch<W;++ch) { const auto o=bits(old[whole(i,ch,W)]); const size_t v=paired(i,ch,W,0), e=paired(i,ch,W,1); d1+=o!=bits(one[v]); d2+=o!=bits(two[v]); d3+=o!=bits(full[v]); left[0]+=o==bits(mark); left[1]+=bits(full[v])==bits(mark); left[2]+=bits(full[e])==bits(mark); }
    std::printf("%u tokens: errors zero %zu values differ, values zero %zu, both %zu of %zu; unwritten: shipped %zu, new %zu, its errors %zu\n",T,d1,d2,d3,out,left[0],left[1],left[2]);
    // Distance from the exact result, for some live entries and all 512 channels.
    double sum=0,s0=0,s1=0,s2=0,s3=0;
    for (int n=0;n<6;++n) { uint32_t e; do e=rng()%N; while (!cnt[e]); std::vector<uint32_t> list; for (int j=0;j<4;++j) list.push_back(st[e]+rng()%cnt[e]);
      for (size_t ch=0;ch<W;++ch) { const auto a=weights(raw[0],e*W+ch), b=weights(raw[1],e*W+ch);
        for (auto i:list) { double p=0,q=0; for (size_t z=0;z<K;++z) { p+=a[z]*x[i*K+z]; q+=b[z]*x[i*K+z]; } const double v=p/(1+std::exp(-p))*q; const size_t h=paired(i,ch,W,0), l=paired(i,ch,W,1);
          const auto add=[&](double& s,double g) { s+=(g-v)*(g-v); }; sum+=v*v; add(s0,double(old[whole(i,ch,W)])); add(s1,double(one[h])+double(one[l])); add(s2,double(full[h])); add(s3,double(full[h])+double(full[l])); } } }
    std::printf("  size %.3f; relative error: shipped %.2e, only the output's error kept %.2e, corrected %.2e, corrected with the output's error %.2e\n",std::sqrt(sum/(6*4*W)),std::sqrt(s0/sum),std::sqrt(s1/sum),std::sqrt(s2/sum),std::sqrt(s3/sum));
    }
    if (!R) continue;
    std::vector<ZeBatch> b; for (size_t q:{0,1,0,1}) b.push_back(batch(q,q||same?timed:values,L)); std::vector<std::vector<double>> ms(4);
    for (int r=0;r<R+2;++r) for (size_t q=0;q<4;++q) { const size_t j=(q+r)%4; test_ok(b[j].run(true)); if (r>=2) ms[j].push_back(test_value(b[j].timings()).total_ms*1000/L); }
    double t0=0; size_t used=0; for (uint32_t l=0;l<L;++l) for (uint32_t e=0;e<N;++e) used+=cnt[l*N+e]>0;
    std::printf("  us a layer (shipped, new, shipped, new):"); for (auto& v:ms) { std::ranges::nth_element(v,v.begin()+v.size()/2); const double t=v[v.size()/2]; if (t0==0) t0=t; std::printf(" %.0f (%.3f)",t,t0/t); }
    std::printf("; weights %.1f GB/s\n",double(used)/L*W*K*2*136/256/t0/1000); std::fflush(stdout);
  }
}
