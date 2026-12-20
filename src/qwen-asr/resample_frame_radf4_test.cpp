#include "core/test_support.hpp"
#include "qwen-asr/resample_frame.hpp"
#include "qwen-asr/resample_frame_radf4.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <vector>
namespace {
using namespace zero;
void check(ZeContext& ctx,const ZeKernel& frame,const ZeKernel& first,const ZeKernel& fused,
           uint32_t frames,uint32_t channels,uint32_t advance,uint32_t preload,ZeMemory memory) {
  const uint32_t blocks=1+(frames+preload)/advance;
  std::vector<uint8_t> pcm(size_t(frames)*channels*2);
  for(size_t i=0;i<pcm.size();++i) pcm[i]=static_cast<uint8_t>((i*83+i/7+71)&255);
  auto in=test_value(ZeBuffer::create(ctx,pcm.size(),memory));
  auto temp=test_value(ZeBuffer::create(ctx,size_t(blocks)*8192,ZeMemory::device_unfilled));
  auto expected=test_value(ZeBuffer::create(ctx,size_t(blocks)*8192+128,ZeMemory::device_unfilled));
  auto actual=test_value(ZeBuffer::create(ctx,size_t(blocks)*8192+128,ZeMemory::device_unfilled));
  auto old=test_value(ZeBatch::create(ctx,2));
  test_ok(asr::record_resample_frame(old,frame,in,temp,frames,channels,blocks,advance,preload));
  test_ok(old.add("first",first,{blocks*8,1,1},{64,1,1},{temp,expected,ZeArg::u32(blocks)}));test_ok(old.prepare());
  auto trial=test_value(ZeBatch::create(ctx,1));
  test_ok(asr::record_resample_frame_radf4(trial,fused,in,actual,frames,channels,blocks,advance,preload));
  test_ok(trial.prepare());std::vector<uint8_t> guard(actual.size(),0xa5),a(actual.size()),b(actual.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) for(auto& x:pcm)x^=0xff;
    if(memory==ZeMemory::host)std::memcpy(in.mapped(),pcm.data(),pcm.size());else test_ok(ctx.copy(in.mapped(),pcm.data(),pcm.size()));
    test_ok(ctx.copy(expected.mapped(),guard.data(),guard.size()));test_ok(ctx.copy(actual.mapped(),guard.data(),guard.size()));
    test_ok(old.run());test_ok(trial.run());test_ok(ctx.copy(a.data(),expected.mapped(),a.size()));test_ok(ctx.copy(b.data(),actual.mapped(),b.size()));
    test_require(a==b,"fused PCM frame/radix-4 output, replay and guards match bitwise");
    test_require(std::equal(a.end()-128,a.end(),guard.end()-128),"radix-4 guard remains poisoned");
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==4,"usage: frame_radf4_test FRAME FIRST FUSED");
  auto ctx=test_value(ZeContext::create(false));auto fm=test_value(ZeModule::load(*ctx,argv[1]));auto rm=test_value(ZeModule::load(*ctx,argv[2]));auto xm=test_value(ZeModule::load(*ctx,argv[3]));
  auto frame=test_value(fm.kernel("asr_resample_frame_pcm16"));auto first=test_value(rm.kernel("asr_resample_radf4_first"));auto fused=test_value(xm.kernel("asr_resample_frame_radf4"));
  test_require(!fused.info().spill_bytes&&!fused.info().private_bytes,"fused kernel has no spills or scratch");
  for(auto memory:{ZeMemory::device_unfilled,ZeMemory::host}) for(uint32_t channels:{1u,2u})
    for(uint32_t frames:{1u,2u,3u,200u,201u,1467u,1468u,1469u,1487u,1488u,1489u,48001u}) {
      check(*ctx,frame,first,fused,frames,channels,1468,290,memory);
      check(*ctx,frame,first,fused,frames,channels,1488,280,memory);
    }
  auto backing=test_value(ZeBuffer::create(*ctx,32768,ZeMemory::device_unfilled));
  auto input=test_value(ZeBuffer::view(backing,0,4096));
  auto output=test_value(ZeBuffer::view(backing,0,16384));
  auto separate=test_value(ZeBuffer::create(*ctx,16384,ZeMemory::device_unfilled));
  auto invalid=test_value(ZeBatch::create(*ctx,1));
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,output,2048,1,2,1468,290),"overlap rejected");
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,separate,2049,1,2,1468,290),"short input rejected");
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,separate,2048,1,3,1468,290),"short output rejected");
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,separate,2048,3,2,1468,290),"invalid channels rejected");
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,separate,2048,1,2,0,290),"invalid schedule rejected");
  test_require(!asr::record_resample_frame_radf4(invalid,fused,input,separate,2048,1,0,1468,290),"empty block list rejected");
}
