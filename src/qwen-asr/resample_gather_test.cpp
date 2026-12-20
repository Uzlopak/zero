#include "core/test_support.hpp"
#include "qwen-asr/resample_gather.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open gather fixture");
  auto n=f.tellg();test_require(n>0 && n%4==0,"gather fixture size");std::vector<uint32_t>v(static_cast<size_t>(n)/4);
  f.seekg(0);f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read gather fixture");return v;
}
std::vector<uint32_t> oracle(const std::vector<uint32_t>& inverse,uint32_t frames) {
  const uint32_t count=static_cast<uint32_t>((uint64_t(frames)+2)/3),live=static_cast<uint32_t>((uint64_t(frames)+1)/3);
  std::vector<uint32_t> out(count,0);for(uint32_t i=0;i<live;++i) {const uint64_t x=uint64_t(i)*3;out[i]=inverse[(x/1468)*2048+x%1468];}return out;
}
void check(ZeContext& ctx,const ZeKernel& kernel,std::vector<uint32_t> inverse,uint32_t frames,const std::vector<uint32_t>* ref) {
  auto expected=oracle(inverse,frames);if(ref)test_require(expected==*ref,"CPU gather matches pinned raw waveform");
  auto in=test_value(ZeBuffer::create(ctx,inverse.size()*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(ctx,(expected.size()+32)*4,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,1));test_ok(asr::record_resample_gather_48000(batch,kernel,in,out,static_cast<uint32_t>(inverse.size()/2048),frames));test_ok(batch.prepare());
  std::vector<uint32_t> poison(expected.size()+32,0x7fa12345),got(poison.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) {for(auto& x:inverse)x^=0x80000000u;expected=oracle(inverse,frames);}
    test_ok(ctx.copy(in.mapped(),inverse.data(),in.size()));test_ok(ctx.copy(out.mapped(),poison.data(),out.size()));test_ok(batch.run());test_ok(ctx.copy(got.data(),out.mapped(),out.size()));
    size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=got[i]!=expected[i];
    std::fprintf(stderr,"gather frames=%u replay=%d bit_differences=%zu/%zu\n",frames,replay,bad,expected.size());test_require(!bad,"gather bits match oracle");
    test_require(std::equal(got.begin()+static_cast<std::ptrdiff_t>(expected.size()),got.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"gather guard unchanged");
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==5,"usage: gather_test KERNEL NORMAL_DIR NORMAL_RAW OVERSHOOT_DIR");
  auto ctx=test_value(ZeContext::create(false));auto mod=test_value(ZeModule::load(*ctx,argv[1]));auto kernel=test_value(mod.kernel("asr_resample_gather_48000"));
  test_require(kernel.info().spill_bytes==0 && kernel.info().private_bytes==0,"gather kernel spills");
  auto normal=read(std::string(argv[2])+"/fft_inverse.bin"),ref=read(argv[3]);
  auto peak=read(std::string(argv[4])+"/fft_inverse.bin"),raw=read(std::string(argv[4])+"/raw.f32");
  check(*ctx,kernel,normal,48001,&ref);check(*ctx,kernel,peak,48001,&raw);
  for(uint32_t frames:{1u,2u,3u,4u,4399u,4400u,4401u})check(*ctx,kernel,normal,frames,nullptr);
  auto backing=test_value(ZeBuffer::create(*ctx,normal.size()*4,ZeMemory::device_unfilled));auto overlap=test_value(ZeBuffer::view(backing,0,64004));auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!asr::record_resample_gather_48000(batch,kernel,backing,overlap,static_cast<uint32_t>(normal.size()/2048),48001),"gather overlap rejected");
  test_require(!asr::record_resample_gather_48000(batch,kernel,backing,overlap,0,48001),"empty block list rejected");
  test_require(!asr::record_resample_gather_48000(batch,kernel,backing,overlap,1,48001),"insufficient blocks rejected");
}
