#include "core/test_support.hpp"
#include "qwen-asr/stem_conv1.hpp"
#include "runner/kernel.hpp"
#include "ze/kernels.hpp"

#include <algorithm>
#include <bit>
#include <cmath>

namespace {
using namespace zero;
uint16_t bf(float x) {
  const auto bits=std::bit_cast<uint32_t>(x);
  return uint16_t((bits+0x7fffu+((bits>>16)&1u))>>16);
}
float fp(uint16_t x) { return std::bit_cast<float>(uint32_t(x)<<16); }

template<class T> ZeBuffer upload(ZeContext& ctx, const T& data) {
  auto b=test_value(ZeBuffer::create(ctx,data.size()*sizeof(data[0]),ZeMemory::device_unfilled));
  test_ok(ctx.copy(b.mapped(),data.data(),b.size()));
  return b;
}

void check(ZeContext& ctx,const ZeKernel& kernel,const ZeBuffer& table,uint32_t frames,uint32_t start) {
  const uint32_t width=(std::min(frames,100u)+1)/2;
  const uint32_t count=width*64*480;
  std::vector<float> mel(128*frames);
  std::vector<uint16_t> weights(480*9),bias(480),actual(count+32);
  for (size_t i=0;i<weights.size();++i) weights[i]=bf(float(int(i%13)-6)/32.f);
  for (size_t i=0;i<bias.size();++i) bias[i]=bf(float(int(i%19)-9)/16.f);
  auto w=upload(ctx,weights),b=upload(ctx,bias);
  auto input=test_value(ZeBuffer::create(ctx,mel.size()*4,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::create(ctx,actual.size()*2,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!asr::record_stem_conv1(batch,kernel,input,w,b,table,output,frames,start,0),"zero width");
  test_require(!asr::record_stem_conv1(batch,kernel,input,w,b,table,output,frames,start,width+1),"wide output");
  test_require(!asr::record_stem_conv1(batch,kernel,input,w,b,table,output,frames,frames,width),"invalid offset");
  test_require(!asr::record_stem_conv1(batch,kernel,input,w,b,b,output,frames,start,width),"short GELU table");
  test_require(!asr::record_stem_conv1(batch,kernel,input,w,b,table,w,frames,start,width),"short output");
  test_ok(asr::record_stem_conv1(batch,kernel,input,w,b,table,output,frames,start,width));
  test_ok(batch.prepare());
  for (int pass:{1,-1}) {
    for (size_t i=0;i<mel.size();++i) mel[i]=float(pass*(int(i%27)-13))/15.f;
    std::ranges::fill(actual,0xa5a5u);
    test_ok(ctx.copy(input.mapped(),mel.data(),input.size()));
    test_ok(ctx.copy(output.mapped(),actual.data(),output.size()));
    test_ok(batch.run());
    test_ok(ctx.copy(actual.data(),output.mapped(),output.size()));
    for (uint32_t t=0;t<width;++t) for (uint32_t f=0;f<64;++f) for (uint32_t c=0;c<480;++c) {
      float sum=0;
      for (uint32_t y=0;y<3;++y) for (uint32_t x=0;x<3;++x) {
        const auto freq=2*f+y-1, col=2*t+x-1;
        if (freq<128 && col<std::min(100u,frames-start))
          sum+=fp(bf(mel[freq*frames+start+col]))*fp(weights[c*9+y*3+x]);
      }
      const float value=fp(bf(sum+fp(bias[c])));
      const float gelu=0.5f*value*(1.f+std::erf(value/std::sqrt(2.f)));
      test_require(actual[(t*64+f)*480+c]==bf(gelu),"first convolution, bias, GELU and layout");
    }
    test_require(std::all_of(actual.begin()+count,actual.end(),[](auto n){return n==0xa5a5;}),"output guard");
  }
}
}

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create(false));
  auto loaded=test_value(Qwen4ZeKernel::load(*ctx,ze_kernel_directory(),"asr_stem_input"));
  auto table=upload(*ctx,asr::stem_gelu());
  check(*ctx,loaded.kernel,table,1,0);
  check(*ctx,loaded.kernel,table,9,0);
  check(*ctx,loaded.kernel,table,101,0);
  check(*ctx,loaded.kernel,table,101,100);
}
