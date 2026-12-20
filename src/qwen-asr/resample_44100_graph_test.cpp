#include "core/test_support.hpp"
#include "qwen-asr/resample_filter_plan.hpp"
#include "qwen-asr/resample_twiddle_plan.hpp"
#include "qwen-asr/resample_frame.hpp"
#include "qwen-asr/resample_poly_full.hpp"
#include "qwen-asr/resample_normalize.hpp"
#include "qwen-asr/resample_poly_plan.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint8_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open 44.1 kHz reference fixture");
  auto n=f.tellg();test_require(n>0,"44.1 kHz reference fixture size");std::vector<uint8_t> v(static_cast<size_t>(n));
  f.seekg(0);f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read 44.1 kHz reference fixture");return v;
}
struct Kernels { const ZeKernel &frame,&f,&g,&l,&z,&mul,&pre,&b2,&b4,&gather,&max,&scale; };
void forward(ZeBatch& batch,const Kernels& k,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& tw,const ZeBuffer& e,uint32_t blocks) {
  const auto groups=[&](uint32_t n){return 1+(blocks*n-1)/64;};
  test_ok(batch.add("radf4_first",k.f,{groups(512),1,1},{64,1,1},{a,b,ZeArg::u32(blocks)}));
  test_ok(batch.add("radf4_2",k.g,{groups(384),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(2)}));
  test_ok(batch.add("radf4_3",k.g,{groups(288),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks),ZeArg::u32(3)}));
  test_ok(batch.add("radf4_4",k.g,{groups(264),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(4)}));
  test_ok(batch.add("radf2",k.l,{groups(516),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks)}));
  test_ok(batch.add("finalize",k.z,{groups(256),1,1},{64,1,1},{b,e,a,ZeArg::u32(blocks)}));
}
void check(ZeContext& ctx,const Kernels& k,const ZeBuffer& filter,const ZeBuffer& twiddle,const ZeBuffer& e,const ZeBuffer& coeff,
           const std::string& normal_pcm,const std::string& normal_ref,const std::string& peak_pcm,
           const std::string& peak_ref,uint32_t channels) {
  auto pcm=read(normal_pcm), expected=read(normal_ref), alt_pcm=read(peak_pcm), alt_expected=read(peak_ref);
  test_require(pcm.size()==alt_pcm.size() && expected.size()==alt_expected.size() && pcm.size()%(channels*2)==0,"44.1 kHz fixture sizes");
  const uint32_t frames=static_cast<uint32_t>(pcm.size()/(channels*2));
  const uint32_t count=static_cast<uint32_t>((uint64_t(frames)*160+440)/441),live=static_cast<uint32_t>((uint64_t(frames)*320+441)/882);
  const uint32_t blocks=live?static_cast<uint32_t>(((uint64_t(live-1)*441/160+6)/1488)+1):1;
  test_require(expected.size()==size_t(count)*4 && twiddle.size()>=size_t(blocks)*512*4,"44.1 kHz fixture dimensions");
  auto in=test_value(ZeBuffer::create(ctx,pcm.size(),ZeMemory::device_unfilled));
  auto a=test_value(ZeBuffer::create(ctx,(size_t(blocks)*2048+32)*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,(size_t(blocks)*2048+32)*4,ZeMemory::device_unfilled));
  const bool pinned_output=std::getenv("ZERO_ASR_PINNED_OUTPUT")!=nullptr;
  auto out=test_value(ZeBuffer::create(ctx,(size_t(count)+32)*4,pinned_output?ZeMemory::host:ZeMemory::device_unfilled));
  auto peak=test_value(ZeBuffer::create(ctx,4,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,17));
  test_ok(asr::record_resample_frame(batch,k.frame,in,a,frames,channels,blocks,1488,280));
  forward(batch,k,a,b,twiddle,e,blocks);
  auto groups=[&](uint32_t n){return 1+(blocks*n-1)/64;};
  test_ok(batch.add("spectrum",k.mul,{groups(1024),1,1},{64,1,1},{a,filter,b,ZeArg::u32(blocks)}));
  test_ok(batch.add("preprocess",k.pre,{groups(256),1,1},{64,1,1},{b,e,a,ZeArg::u32(blocks)}));
  test_ok(batch.add("radb2",k.b2,{groups(516),1,1},{64,1,1},{a,twiddle,b,ZeArg::u32(blocks)}));
  test_ok(batch.add("radb4_2",k.b4,{groups(264),1,1},{64,1,1},{b,twiddle,a,ZeArg::u32(blocks),ZeArg::u32(2)}));
  test_ok(batch.add("radb4_3",k.b4,{groups(288),1,1},{64,1,1},{a,twiddle,b,ZeArg::u32(blocks),ZeArg::u32(3)}));
  test_ok(batch.add("radb4_4",k.b4,{groups(384),1,1},{64,1,1},{b,twiddle,a,ZeArg::u32(blocks),ZeArg::u32(4)}));
  test_ok(batch.add("radb4_5",k.b4,{groups(512),1,1},{64,1,1},{a,twiddle,b,ZeArg::u32(blocks),ZeArg::u32(5)}));
  test_ok(asr::record_resample_poly_full(batch,k.gather,b,coeff,out,blocks,frames));
  test_ok(asr::record_resample_normalize(batch,k.max,k.scale,out,peak,count));test_ok(batch.prepare());
  std::vector<uint8_t> poison(out.size(),0xa5),actual(out.size());
  for(int replay=0;replay<2;++replay) {
    if(replay){pcm=std::move(alt_pcm);expected=std::move(alt_expected);}
    test_ok(ctx.copy(in.mapped(),pcm.data(),in.size()));
    if(pinned_output) std::memcpy(out.mapped(),poison.data(),out.size()); else test_ok(ctx.copy(out.mapped(),poison.data(),out.size()));
    test_ok(batch.run());
    if(pinned_output) std::memcpy(actual.data(),out.mapped(),out.size()); else test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    size_t bad=0;for(size_t i=0;i<expected.size();i+=4)bad+=!std::equal(actual.begin()+static_cast<std::ptrdiff_t>(i),actual.begin()+static_cast<std::ptrdiff_t>(i+4),expected.begin()+static_cast<std::ptrdiff_t>(i));
    std::fprintf(stderr,"44k channels=%u replay=%d bit_differences=%zu/%u\n",channels,replay,bad,count);
    test_require(!bad,"complete 44.1 kHz waveform matches pinned reference");
    test_require(std::equal(actual.begin()+static_cast<std::ptrdiff_t>(expected.size()),actual.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"44.1 kHz output guard unchanged");
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==17,"usage: graph44 FRAME F G L FINAL MUL PRE B2 B4 POLY MAX SCALE NORMAL_DIR PEAK_DIR FILTER_DIR EDGE_DIR");
  auto ctx=test_value(ZeContext::create(false));std::vector<ZeModule> modules;modules.reserve(12);
  for(int i=1;i<=12;++i)modules.push_back(test_value(ZeModule::load(*ctx,argv[i])));
  auto frame=test_value(modules[0].kernel("asr_resample_frame_pcm16"));auto f=test_value(modules[1].kernel("asr_resample_radf4_first"));
  auto g=test_value(modules[2].kernel("asr_resample_radf4_general"));auto l=test_value(modules[3].kernel("asr_resample_radf2_last"));
  auto z=test_value(modules[4].kernel("asr_resample_pffft_finalize"));auto mul=test_value(modules[5].kernel("asr_resample_spectrum"));
  auto pre=test_value(modules[6].kernel("asr_resample_pffft_preprocess"));auto b2=test_value(modules[7].kernel("asr_resample_radb2_first"));
  auto b4=test_value(modules[8].kernel("asr_resample_radb4_general"));auto gather=test_value(modules[9].kernel("asr_resample_poly_full"));
  auto max=test_value(modules[10].kernel("asr_resample_absmax"));auto scale=test_value(modules[11].kernel("asr_resample_normalize"));
  for(const auto* kernel:{&frame,&f,&g,&l,&z,&mul,&pre,&b2,&b4,&gather,&max,&scale})test_require(kernel->info().spill_bytes==0 && kernel->info().private_bytes==0,"44.1 kHz graph kernel spills");
  const Kernels k{frame,f,g,l,z,mul,pre,b2,b4,gather,max,scale};
  const auto plan=test_value(asr::resample_filter_plan(44100));const auto table=asr::resample_twiddle_plan_2048();
  std::vector<float> repeated(33*512);for(size_t i=0;i<33;++i)std::copy(table.butterfly.begin(),table.butterfly.end(),repeated.begin()+static_cast<std::ptrdiff_t>(i*512));
  const auto pp=test_value(asr::resample_poly_plan_44100());
  auto coeff=test_value(ZeBuffer::create(*ctx,pp.coefficients.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(coeff.mapped(),pp.coefficients.data(),coeff.size()));
  auto tw=test_value(ZeBuffer::create(*ctx,repeated.size()*4,ZeMemory::device_unfilled));auto e=test_value(ZeBuffer::create(*ctx,table.finalization.size()*4,ZeMemory::device_unfilled));
  auto filter=test_value(ZeBuffer::create(*ctx,2048*4,ZeMemory::device_unfilled));auto scratch=test_value(ZeBuffer::create(*ctx,2048*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(tw.mapped(),repeated.data(),tw.size()));test_ok(ctx->copy(e.mapped(),table.finalization.data(),e.size()));test_ok(ctx->copy(filter.mapped(),plan.time.data(),filter.size()));
  auto setup=test_value(ZeBatch::create(*ctx,6));forward(setup,k,filter,scratch,tw,e,1);test_ok(setup.prepare());test_ok(setup.run());
  auto expected_filter=read(std::string(argv[15])+"/fft_filter.bin");std::vector<uint8_t> actual_filter(filter.size());test_ok(ctx->copy(actual_filter.data(),filter.mapped(),filter.size()));
  test_require(expected_filter==actual_filter,"generated GPU filter spectrum matches pinned reference");
  for(uint32_t channels:{1u,2u}) {
    const std::string name="44100-"+std::to_string(channels)+"-44101";
    check(*ctx,k,filter,tw,e,coeff,std::string(argv[13])+"/"+name+".pcm16",std::string(argv[13])+"/"+name+".f32",std::string(argv[14])+"/"+name+".pcm16",std::string(argv[14])+"/"+name+".f32",channels);
  }
  for(uint32_t channels:{1u,2u}) for(uint32_t frames:{1u,2u,3u,200u,201u,1001u}) {
    if(channels==2 && frames<3) continue;
    const std::string base=std::string(argv[16])+"/44100-"+std::to_string(channels)+"-"+std::to_string(frames);
    check(*ctx,k,filter,tw,e,coeff,base+".pcm16",base+".f32",base+".pcm16",base+".f32",channels);
  }

  return 0;
}
