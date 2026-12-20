#include "core/test_support.hpp"
#include "qwen-asr/resample_normalize.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open normalization fixture");
  auto n=f.tellg();test_require(n>0 && n%4==0,"normalization fixture size");std::vector<uint32_t>v(static_cast<size_t>(n)/4);
  f.seekg(0);f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read normalization fixture");return v;
}
std::pair<std::vector<uint32_t>,uint32_t> oracle(const std::vector<uint32_t>& input) {
  float peak=0;for(auto x:input)peak=std::max(peak,std::abs(std::bit_cast<float>(x)));
  std::vector<uint32_t> result(input.size());for(size_t i=0;i<input.size();++i) {
    float x=std::bit_cast<float>(input[i]);if(peak>1.f)x/=peak;x=std::clamp(x,-1.f,1.f);result[i]=std::bit_cast<uint32_t>(x);
  }
  return {result,std::bit_cast<uint32_t>(peak)};
}
void check(ZeContext& ctx,const ZeKernel& max,const ZeKernel& scale,std::vector<uint32_t> input,const std::vector<uint32_t>* ref) {
  auto [expected,peak]=oracle(input);if(ref)test_require(expected==*ref,"CPU normalizer matches pinned reference");
  auto data=test_value(ZeBuffer::create(ctx,(input.size()+32)*4,ZeMemory::device_unfilled));auto maximum=test_value(ZeBuffer::create(ctx,4,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,2));test_ok(asr::record_resample_normalize(batch,max,scale,data,maximum,static_cast<uint32_t>(input.size())));test_ok(batch.prepare());
  std::vector<uint32_t> values(input.size()+32,0x7fa12345),got(values.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) {for(auto& x:input)x^=0x80000000u;auto pair=oracle(input);expected=std::move(pair.first);peak=pair.second;}
    std::copy(input.begin(),input.end(),values.begin());test_ok(ctx.copy(data.mapped(),values.data(),data.size()));
    const uint32_t poison=0x7fa12345;test_ok(ctx.copy(maximum.mapped(),&poison,4));test_ok(batch.run());
    test_ok(ctx.copy(got.data(),data.mapped(),data.size()));uint32_t actual_peak=0;test_ok(ctx.copy(&actual_peak,maximum.mapped(),4));
    size_t bad=0;for(size_t i=0;i<expected.size();++i) if(got[i]!=expected[i]) {if(bad<4) std::fprintf(stderr,"index=%zu input=%08x gpu=%08x cpu=%08x peak=%08x\n",i,input[i],got[i],expected[i],peak);++bad;}
    std::fprintf(stderr,"normalize count=%zu replay=%d bit_differences=%zu/%zu\n",input.size(),replay,bad,input.size());
    test_require(actual_peak==peak,"absolute maximum exact");test_require(!bad,"normalized output exact");
    test_require(std::equal(got.begin()+static_cast<std::ptrdiff_t>(input.size()),got.end(),values.begin()+static_cast<std::ptrdiff_t>(input.size())),"normalization guard unchanged");
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==7,"usage: normalize_test MAX_BIN SCALE_BIN RAW_441 REF_441 RAW_48 REF_48");
  auto ctx=test_value(ZeContext::create(false));auto mm=test_value(ZeModule::load(*ctx,argv[1])),sm=test_value(ZeModule::load(*ctx,argv[2]));
  auto max=test_value(mm.kernel("asr_resample_absmax")),scale=test_value(sm.kernel("asr_resample_normalize"));
  for(const auto* k:{&max,&scale})test_require(k->info().spill_bytes==0 && k->info().private_bytes==0,"normalization kernel spills");
  for(int i=0;i<2;++i){auto raw=read(argv[3+i*2]),ref=read(argv[4+i*2]);check(*ctx,max,scale,std::move(raw),&ref);}
  for(size_t n:{size_t(1),size_t(3),size_t(7),size_t(8),size_t(9),size_t(63),size_t(64),size_t(65),size_t(255),size_t(256),size_t(257),size_t(4095),size_t(4096),size_t(4097)}) {
    std::vector<uint32_t> v(n);for(size_t i=0;i<n;++i) v[i]=std::bit_cast<uint32_t>(float(int(i%17)-8)*0.1875f);
    v[0]=0x80000000u;if(n>1)v[n-1]=std::bit_cast<uint32_t>(1.1897813f);check(*ctx,max,scale,std::move(v),nullptr);
  }
  auto data=test_value(ZeBuffer::create(*ctx,1024,ZeMemory::device_unfilled));auto alias=test_value(ZeBuffer::view(data,0,4));auto batch=test_value(ZeBatch::create(*ctx,2));
  test_require(!asr::record_resample_normalize(batch,max,scale,data,alias,128),"overlapping peak rejected");
  test_require(!asr::record_resample_normalize(batch,max,scale,data,alias,0),"empty waveform rejected");
}
