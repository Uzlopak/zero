// layer ROUNDS NAME=DIR:ROWS:LOCAL[:halves][:mb=X]...: GPU time of text_gemm's six projections of a text layer, each on weights of
// its own (L layers, about 217 MB each), and a bit compare of every output with the first version named.
// ROWS: output rows a group; LOCAL: its size in x; halves: weights and activations in the order of loads-ahead/.
// mb=X: the kernel with a grid of token passes and the extra argument (shipped since 2026-12-25, token-passes/), with X MB of
// activations a pass; without it, a kernel without that argument (loads-ahead/). T="32 128": the token counts. Run from the repository root.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <sstream>
#include <string>
using namespace zero;
namespace {
struct Version { std::string name; Qwen4ZeKernel kernel; uint32_t rows, local; bool halves; double mb; };
struct Projection { const char* name; uint32_t k, n; };
constexpr Projection layer[]={{"query",4096,4096},{"key",4096,1024},{"value",4096,1024},{"output",4096,4096},{"gate+up",4096,24576},{"down",12288,4096}};
size_t weight_bytes(const Projection& p) { return size_t(p.n)/8*(p.k/32)*288; }
// 16 rows and 32 columns: both tiles' scales, then their weights.
std::vector<uint32_t> weight_halves(const std::vector<uint32_t>& w) {
  std::vector<uint32_t> out(w.size()); size_t at=0;
  for (const auto& p:layer) {
    const size_t groups=p.k/32;
    for (size_t r=0;r<p.n/16;++r) for (size_t g=0;g<groups;++g) for (size_t c=0;c<2;++c) {
      const uint32_t* from=w.data()+at+((r*2+c)*groups+g)*72; uint32_t* to=out.data()+at+(r*groups+g)*144;
      std::copy_n(from,8,to+c*8); std::copy_n(from+8,64,to+16+c*64);
    }
    at+=weight_bytes(p)/4;
  }
  return out;
}
// 8 tokens and 32 columns: high and low bytes of tokens 0-3, then of 4-7.
void word_halves(std::vector<uint32_t>& v, size_t scales) {
  uint32_t t[128];
  for (size_t at=scales*2;at<v.size();at+=128) {
    std::copy_n(v.data()+at,128,t);
    for (size_t i=0;i<8;++i) { std::copy_n(t+i*8,8,v.data()+at+i/4*64+i%4*8); std::copy_n(t+64+i*8,8,v.data()+at+i/4*64+32+i%4*8); }
  }
}
double median(std::vector<double> v) { std::ranges::nth_element(v,v.begin()+v.size()/2); return v[v.size()/2]; }
}
int main(int argc,char** argv) {
  test_require(argc>2,"layer ROUNDS NAME=DIR:ROWS:LOCAL...");
  auto context=test_value(ZeContext::create()); auto& c=*context; const int R=atoi(argv[1]);
  std::vector<Version> versions;
  for (int i=2;i<argc;++i) {
    const std::string s=argv[i]; const auto a=s.find('='), b=s.find(':',a), d=s.find(':',b+1);
    test_require(a!=s.npos && b!=s.npos && d!=s.npos,"NAME=DIR:ROWS:LOCAL");
    versions.push_back({s.substr(0,a),test_value(Qwen4ZeKernel::load(c,s.substr(a+1,b-a-1),"text_gemm")),uint32_t(atoi(s.c_str()+b+1)),uint32_t(atoi(s.c_str()+d+1)),s.find(":halves")!=s.npos,
        s.find(":mb=")==s.npos?0.0:atof(s.c_str()+s.find(":mb=")+4)});
  }
  std::vector<uint32_t> Ts; { std::istringstream in(getenv("T")?getenv("T"):"32 128"); uint32_t t; while (in>>t) Ts.push_back(t); }
  const uint32_t L=getenv("L")?atoi(getenv("L")):4, most=*std::ranges::max_element(Ts);
  std::mt19937 rng(5); std::uniform_real_distribution<float> scale(1e-4f,1e-2f), sign(-1,1);
  size_t one=0; for (const auto& p:layer) one+=weight_bytes(p);
  auto w=test_value(ZeBuffer::create(c,one*L,ZeMemory::device));
  auto wh=test_value(ZeBuffer::create(c,one*L,ZeMemory::device));
  { std::vector<uint32_t> v(one/4); for (size_t i=0;i<v.size();++i) v[i]=i%72<8?std::bit_cast<uint32_t>(scale(rng)):uint32_t(rng());
    const auto h=weight_halves(v);
    for (uint32_t l=0;l<L;++l) { test_ok(c.copy(w.data<char>()+l*one,v.data(),one)); test_ok(c.copy(wh.data<char>()+l*one,h.data(),one)); } }
  const size_t guard=256;
  auto words=test_value(ZeBuffer::create(c,(size_t(most)+15)/16*16*384*72,ZeMemory::device));
  auto wordsh=test_value(ZeBuffer::create(c,words.size(),ZeMemory::device));
  auto y=test_value(ZeBuffer::create(c,size_t(most)*24576*4+guard,ZeMemory::device));
  std::printf("%u layers of %.0f MB; us a projection, a layer in ms (speed), GB/s of the weights\n",L,double(one)/1e6);
  for (const uint32_t T:Ts) {
    const size_t m16=(T+15)/16*16;
    // name, one batch per projection and version: all layers of it
    std::vector<std::vector<ZeBatch>> runs(versions.size());
    std::vector<std::vector<std::vector<double>>> ms(versions.size(),std::vector<std::vector<double>>(std::size(layer)));
    const auto fill=[&](const Projection& p) {  // dit_pack's words: a scale and a sum per block and token, then the bytes
      const size_t scales=m16*(p.k/32); std::vector<uint32_t> v(scales*18);
      for (size_t i=0;i<v.size();++i) v[i]=i<scales*2?std::bit_cast<uint32_t>(scale(rng)*(i<scales?1.0f:sign(rng))):uint32_t(rng());
      test_ok(c.copy(words.data<char>(),v.data(),v.size()*4)); word_halves(v,scales); test_ok(c.copy(wordsh.data<char>(),v.data(),v.size()*4));
    };
    for (size_t q=0;q<versions.size();++q) {
      size_t at=0;
      for (const auto& p:layer) {
        runs[q].push_back(test_value(ZeBatch::create(c,L)));
        const Version& v=versions[q];
        const uint32_t blocks=(T+63)/64, pass=v.mb?std::max(1u,std::min(blocks,uint32_t(v.mb*1e6/(128.0*p.k)))):blocks;
        for (uint32_t l=0;l<L;++l) {
          const ZeArg x(v.halves?wordsh:words), weights(v.halves?wh:w,l*one+at);
          if (v.mb) test_ok(runs[q].back().add("k",v.kernel.kernel,{pass,p.n/v.rows,(blocks+pass-1)/pass},{v.local,1,1},
              {x,weights,y,ZeArg::u32(T),ZeArg::u32(p.k),ZeArg::u32(p.n),ZeArg::u32(pass)}));
          else test_ok(runs[q].back().add("k",v.kernel.kernel,{blocks,p.n/v.rows,1},{v.local,1,1},
              {x,weights,y,ZeArg::u32(T),ZeArg::u32(p.k),ZeArg::u32(p.n)}));
        }
        test_ok(runs[q].back().prepare()); at+=weight_bytes(p);
      }
    }
    for (size_t i=0;i<std::size(layer);++i) {
      fill(layer[i]); const size_t used=size_t(T)*layer[i].n; std::vector<uint32_t> first, got(used+guard/4), blank(used+guard/4,0x7fc01234);
      const int checks=getenv("C")?atoi(getenv("C")):2;
      for (int r=0;r<checks;++r) for (size_t q=0;q<versions.size();++q) {
        test_ok(c.copy(y.data<char>(),blank.data(),blank.size()*4)); test_ok(runs[q][i].run(false)); test_ok(c.copy(got.data(),y.data<char>(),got.size()*4));
        if (first.empty()) { first=got; size_t odd=0; for (size_t j=0;j<used;++j) odd+=(got[j]&0x7f800000)==0x7f800000; test_require(!odd,"the first version wrote inf or nan, or left values unwritten"); for (size_t j=used;j<got.size();++j) test_require(got[j]==0x7fc01234,"guard"); }
        else if (got!=first) { size_t bad=0; for (size_t j=0;j<got.size();++j) bad+=got[j]!=first[j]; std::printf("  %s, %s, %u tokens: %zu WRONG values\n",versions[q].name.c_str(),layer[i].name,T,bad); }
      }
      for (int r=0;r<R+2;++r) for (size_t q=0;q<versions.size();++q) { const size_t j=(q+r)%versions.size(); test_ok(runs[j][i].run(true)); if (r>=2) ms[j][i].push_back(test_value(runs[j][i].timings()).total_ms/L); }
    }
    std::printf("%u tokens %*s",T,14-int(std::to_string(T).size()),""); for (const auto& p:layer) std::printf(" %8s",p.name); std::printf("     layer\n");
    double base=0;
    for (size_t q=0;q<versions.size();++q) { double sum=0; std::printf("  %-20s",versions[q].name.c_str()); for (auto& v:ms[q]) { const double t=median(v); sum+=t; std::printf(" %8.0f",t*1000); } if (!q) base=sum; std::printf(" %7.3f ms (%.3f) %5.1f GB/s\n",sum,base/sum,double(one)/1e6/sum); }
    std::fflush(stdout);
  }
}
