#include "core/test_support.hpp"
#include "qwen-asr/resample_frame.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <cstring>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint8_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open framing fixture");
  auto n=f.tellg();test_require(n>0,"framing fixture length");std::vector<uint8_t>v(static_cast<size_t>(n));
  f.seekg(0);f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read framing fixture");return v;
}
std::vector<uint32_t> oracle(const std::vector<uint8_t>& input,uint32_t channels,uint32_t blocks,uint32_t advance,uint32_t preload) {
  const size_t frames=input.size()/(channels*2);std::vector<uint32_t> out(size_t(blocks)*2048);
  for(uint32_t block=0;block<blocks;++block)for(uint32_t i=0;i<2048;++i) {
    const int64_t frame=int64_t(block)*advance+i-preload;float value=0.f;
    if(frame>=0 && static_cast<uint64_t>(frame)<frames) {
      auto sample=[&](size_t index) {const uint16_t bits=uint16_t(input[index*2])|uint16_t(uint16_t(input[index*2+1])<<8);return std::bit_cast<int16_t>(bits);};
      const size_t index=static_cast<size_t>(frame)*channels;int32_t sum=sample(index);
      if(channels==2)sum+=sample(index+1);
      value=float(sum)*(channels==2?1.f/65536.f:1.f/32768.f);
    }
    out[size_t(block)*2048+i]=std::bit_cast<uint32_t>(value);
  }
  return out;
}
void check(ZeContext& ctx,const ZeKernel& kernel,std::vector<uint8_t> input,uint32_t channels,
           uint32_t blocks,uint32_t advance,uint32_t preload,const std::vector<uint8_t>* cpu) {
  const uint32_t frames=static_cast<uint32_t>(input.size()/(channels*2));
  auto expected=oracle(input,channels,blocks,advance,preload);
  if(cpu) {test_require(cpu->size()==expected.size()*4,"framing reference size");
    test_require(std::equal(cpu->begin(),cpu->end(),reinterpret_cast<const uint8_t*>(expected.data())),"CPU framing oracle matches libsoxr");}
  for(auto memory : {ZeMemory::device_unfilled,ZeMemory::host}) {
  auto in=test_value(ZeBuffer::create(ctx,input.size(),memory));
  auto out=test_value(ZeBuffer::create(ctx,(expected.size()+32)*4,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_ok(asr::record_resample_frame(batch,kernel,in,out,frames,channels,blocks,advance,preload));test_ok(batch.prepare());
  std::vector<uint32_t> poison(expected.size()+32,0x7fa12345),got(poison.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) {for(auto& x:input)x^=0xff;expected=oracle(input,channels,blocks,advance,preload);}
    if(memory==ZeMemory::host) std::memcpy(in.mapped(),input.data(),in.size());
    else test_ok(ctx.copy(in.mapped(),input.data(),in.size()));
    test_ok(ctx.copy(out.mapped(),poison.data(),out.size()));
    test_ok(batch.run());test_ok(ctx.copy(got.data(),out.mapped(),out.size()));
    size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=got[i]!=expected[i];
    std::fprintf(stderr,"framing channels=%u frames=%u replay=%d bit_differences=%zu/%zu\n",channels,frames,replay,bad,expected.size());
    test_require(bad==0,"framing bits match CPU oracle");
    test_require(std::equal(got.begin()+static_cast<std::ptrdiff_t>(expected.size()),got.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"framing guard unchanged");
  }
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==6,"usage: frame_test KERNEL PCM441 REF441 PCM48 REF48");
  auto ctx=test_value(ZeContext::create(false));auto mod=test_value(ZeModule::load(*ctx,argv[1]));auto kernel=test_value(mod.kernel("asr_resample_frame_pcm16"));
  test_require(kernel.info().spill_bytes==0 && kernel.info().private_bytes==0,"framing kernel spills");
  for(int k=0;k<2;++k) {
    auto pcm=read(argv[2+k*2]),ref=read(argv[3+k*2]);const uint32_t advance=k?1468:1488,preload=k?290:280;
    const auto blocks=static_cast<uint32_t>(ref.size()/(2048*4));check(*ctx,kernel,pcm,1,blocks,advance,preload,&ref);
    std::vector<uint8_t> stereo(pcm.size()*2);
    for(size_t i=0;i<pcm.size()/2;++i) {const size_t j=(i+17)%(pcm.size()/2);stereo[i*4]=pcm[i*2];stereo[i*4+1]=pcm[i*2+1];stereo[i*4+2]=pcm[j*2];stereo[i*4+3]=pcm[j*2+1];}
    check(*ctx,kernel,stereo,2,blocks,advance,preload,nullptr);
    for(size_t frames:{size_t(1),size_t(2),size_t(201),size_t(1468),size_t(1469)}) {
      std::vector<uint8_t> small(pcm.begin(),pcm.begin()+static_cast<std::ptrdiff_t>(frames*2));
      check(*ctx,kernel,small,1,2,advance,preload,nullptr);
    }
  }
  auto backing=test_value(ZeBuffer::create(*ctx,16384,ZeMemory::device_unfilled));
  auto in=test_value(ZeBuffer::view(backing,0,4096));auto out=test_value(ZeBuffer::view(backing,0,16384));auto invalid=test_value(ZeBatch::create(*ctx,1));
  test_require(!asr::record_resample_frame(invalid,kernel,in,out,2048,1,2,1468,290),"overlapping framing buffers rejected");
  test_require(!asr::record_resample_frame(invalid,kernel,in,out,2048,1,2,0,290),"invalid framing schedule rejected");
  test_require(!asr::record_resample_frame(invalid,kernel,in,out,2049,1,2,1468,290),"short PCM buffer rejected");
}
