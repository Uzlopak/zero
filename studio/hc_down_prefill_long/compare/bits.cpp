// Runs a copy of hc_down_prefill_long that stores the rank rows before SiLU on the inputs precision.cpp dumps and compares
// the bits with its arithmetic: `bits DIR KERNEL.bin TOKENS`. The copy differs from the kernel in one line, the last
// `sel` into r68: `(W) mov (8|M0) r68.0<1>:f r60.0<1;1,0>:f {A@1}`. It is no variant, as the studio cases expect SiLU.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc==4,"bits DIR KERNEL.bin TOKENS");
  const std::string dir=argv[1];
  const auto m=uint32_t(std::stoul(argv[3]));
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto module=test_value(ZeModule::load(c,argv[2]));
  auto kernel=test_value(module.kernel("hc_down_prefill_long"));
  auto read=[&](const std::string& name) {
    std::ifstream in(dir+"/"+name,std::ios::binary);
    std::vector<char> bytes((std::istreambuf_iterator<char>(in)),std::istreambuf_iterator<char>());
    test_require(!bytes.empty(),name.c_str());
    return bytes;
  };
  auto put=[&](const std::vector<char>& bytes) {
    auto b=test_value(ZeBuffer::create(c,bytes.size(),ZeMemory::device));
    test_ok(c.copy(b.data<char>(),bytes.data(),bytes.size()));
    return b;
  };
  const auto x=put(read("x.bin")),w=put(read("w.bin")),norms=put(read("norms.bin")),q=put(read("q.bin")),s=put(read("s.bin"));
  const auto want_bytes=read("want.bin");
  test_require(want_bytes.size()==size_t(m)*260*4,"want.bin holds another token count");
  const size_t guard=1024;
  std::vector<float> fill(size_t(m)*260+guard,7.f), got(fill.size());
  const auto y=test_value(ZeBuffer::create(c,fill.size()*4,ZeMemory::device));
  auto batch=test_value(ZeBatch::create(c,1));
  test_ok(batch.add("down",kernel,{1,(m+31)/32,1},{256,1,1},{x,norms,q,s,y,ZeArg::u32(m),y,ZeArg::u32(0),w}));
  test_ok(batch.prepare());
  size_t differ[2]={}, runs=20, past=0;
  for (size_t run=0;run<runs;++run) {
    test_ok(c.copy(y.data<char>(),fill.data(),fill.size()*4));
    test_ok(batch.run());
    test_ok(c.copy(got.data(),y.data<char>(),got.size()*4));
    for (size_t i=0;i<size_t(m)*260;++i) differ[i%260>=256]+=std::memcmp(&got[i],want_bytes.data()+i*4,4)!=0;
    for (size_t i=size_t(m)*260;i<got.size();++i) past+=got[i]!=7.f;
  }
  std::printf("%u tokens, %zu runs: rank values that differ %zu, gate values %zu, written past the end %zu\n",m,runs,differ[0],differ[1],past);
}
