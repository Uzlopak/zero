// Experimental fixed-rate comparison with checked setup and execution.
#include "qwen-asr/resample_filter_plan.hpp"
#include "qwen-asr/resample_twiddle_plan.hpp"
#include "qwen-asr/resample_poly_plan.hpp"
#include "qwen-asr/resample_frame.hpp"
#include "qwen-asr/resample_frame_radf4.hpp"
#include "qwen-asr/resample_poly_full.hpp"
#include "qwen-asr/resample_normalize.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <cstdio>
#include <fstream>
#include "qwen-asr/resample_gather.hpp"
#include "qwen-asr/resample.hpp"
#include <chrono>
#include <bit>
#include <cstdlib>
#include <cstring>
using Clock = std::chrono::steady_clock;
static double elapsed(Clock::time_point a) { return std::chrono::duration<double,std::milli>(Clock::now()-a).count(); }
using namespace zero;
struct Kernels { const ZeKernel &frame,&f,&g,&l,&z,&mul,&pre,&b2,&b4,&gather,&max,&scale; };
[[nodiscard]] static Status forward(ZeBatch& batch,const Kernels& k,const ZeBuffer& a,const ZeBuffer& b,const ZeBuffer& tw,const ZeBuffer& e,uint32_t blocks,bool skip_first=false) {
  const auto groups=[&](uint32_t n){return 1+(blocks*n-1)/64;};
  if(!skip_first) ZERO_CHECK(batch.add("radf4_first",k.f,{groups(512),1,1},{64,1,1},{a,b,ZeArg::u32(blocks)}));
  ZERO_CHECK(batch.add("radf4_2",k.g,{groups(384),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(2)}));
  ZERO_CHECK(batch.add("radf4_3",k.g,{groups(288),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks),ZeArg::u32(3)}));
  ZERO_CHECK(batch.add("radf4_4",k.g,{groups(264),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(4)}));
  ZERO_CHECK(batch.add("radf2",k.l,{groups(516),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks)}));
  ZERO_CHECK(batch.add("finalize",k.z,{groups(256),1,1},{64,1,1},{b,e,a,ZeArg::u32(blocks)}));
  return {};
}
[[nodiscard]] static Result<std::vector<uint8_t>> read_pcm(const char* path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);
  if(!f) return failure("cannot open PCM fixture",ErrorCode::io);
  const auto n=f.tellg(); if(n<=0) return failure("empty PCM fixture",ErrorCode::validation);
  std::vector<uint8_t> v(static_cast<size_t>(n)); f.seekg(0); f.read(reinterpret_cast<char*>(v.data()),n);
  if(!f) return failure("cannot read PCM fixture",ErrorCode::io);
  return v;
}
[[nodiscard]] static Status run(int argc,char** argv) {
  using namespace zero;
  if(argc!=18) return failure("usage: asr_resample_xe FRAME F G L FINAL MUL PRE B2 B4 POLY_OR_GATHER MAX SCALE RATE CHANNELS FRAMES PCM16 REPEATS");
  auto rate=parse_number<uint32_t>(argv[13],"rate"), channels=parse_number<uint32_t>(argv[14],"channels"), frames=parse_number<uint32_t>(argv[15],"frames"), repeats=parse_number<uint32_t>(argv[17],"repeats");
  if(!rate||!channels||!frames||!repeats||(*rate!=44100&&*rate!=48000)||(*channels!=1&&*channels!=2)||!*frames||*frames>12000000||!*repeats||*repeats>1000) return failure("invalid benchmark dimensions");
  ZERO_ASSIGN(seed,read_pcm(argv[16])); if(seed.size()%(*channels*2)) return failure("invalid PCM fixture size");
  std::vector<uint8_t> pcm(size_t(*frames)*(*channels)*2); for(size_t i=0;i<pcm.size();++i)pcm[i]=seed[i%seed.size()];
  const uint32_t count=static_cast<uint32_t>((uint64_t(*frames)*16000+*rate-1)/ *rate);
  const uint32_t live=*rate==48000?static_cast<uint32_t>((uint64_t(*frames)+1)/3):static_cast<uint32_t>((uint64_t(*frames)*320+441)/882);
  const uint32_t advance=*rate==48000?1468:1488,preload=*rate==48000?290:280;
  const uint32_t blocks=live?static_cast<uint32_t>((*rate==48000?uint64_t(live-1)*3:(uint64_t(live-1)*441/160+6))/advance+1):1;
  audio::Pcm16View input{pcm,*rate,*channels,*channels*2,*frames};
  auto t=Clock::now(); ZERO_ASSIGN(ctx,ZeContext::create(false)); std::vector<ZeModule> modules; modules.reserve(12);
  for(int i=1;i<=12;++i) { ZERO_ASSIGN(module,ZeModule::load(*ctx,argv[i])); modules.push_back(std::move(module)); }
  const bool fused_frame=std::getenv("ZERO_ASR_FUSED_FRAME")!=nullptr;
  ZERO_ASSIGN(frame,modules[0].kernel(fused_frame?"asr_resample_frame_radf4":"asr_resample_frame_pcm16")); ZERO_ASSIGN(f,modules[1].kernel("asr_resample_radf4_first"));
  ZERO_ASSIGN(g,modules[2].kernel("asr_resample_radf4_general"));ZERO_ASSIGN(l,modules[3].kernel("asr_resample_radf2_last"));
  ZERO_ASSIGN(z,modules[4].kernel("asr_resample_pffft_finalize"));ZERO_ASSIGN(mul,modules[5].kernel("asr_resample_spectrum"));
  ZERO_ASSIGN(pre,modules[6].kernel("asr_resample_pffft_preprocess"));ZERO_ASSIGN(b2,modules[7].kernel("asr_resample_radb2_first"));
  ZERO_ASSIGN(b4,modules[8].kernel("asr_resample_radb4_general"));ZERO_ASSIGN(outk,modules[9].kernel(*rate==48000?"asr_resample_gather_48000":"asr_resample_poly_full"));
  ZERO_ASSIGN(max,modules[10].kernel("asr_resample_absmax"));ZERO_ASSIGN(scale,modules[11].kernel("asr_resample_normalize"));
  const Kernels k{frame,f,g,l,z,mul,pre,b2,b4,outk,max,scale};
  ZERO_ASSIGN(plan,asr::resample_filter_plan(*rate)); auto table=asr::resample_twiddle_plan_2048();ZERO_ASSIGN(pp,asr::resample_poly_plan_44100());
  std::vector<float> repeated(size_t(blocks)*512);
  for(size_t i=0;i<blocks;++i)
    std::copy(table.butterfly.begin(),table.butterfly.end(),repeated.begin()+static_cast<std::ptrdiff_t>(i*512));
  ZERO_ASSIGN(tw,ZeBuffer::create(*ctx,repeated.size()*4,ZeMemory::device_unfilled));ZERO_ASSIGN(e,ZeBuffer::create(*ctx,table.finalization.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(coeff,ZeBuffer::create(*ctx,pp.coefficients.size()*4,ZeMemory::device_unfilled));ZERO_ASSIGN(filter,ZeBuffer::create(*ctx,8192,ZeMemory::device_unfilled));
  ZERO_ASSIGN(fs,ZeBuffer::create(*ctx,8192,ZeMemory::device_unfilled));
  const bool borrowed_input=std::getenv("ZERO_ASR_BORROWED_INPUT")!=nullptr;
  const bool pinned_input=borrowed_input || std::getenv("ZERO_ASR_PINNED_INPUT")!=nullptr;
  ZERO_ASSIGN(in,ZeBuffer::create(*ctx,pcm.size(),pinned_input?ZeMemory::host:ZeMemory::device_unfilled));
  ZERO_ASSIGN(cpu_out,ZeBuffer::create(*ctx,size_t(count)*4,ZeMemory::host));
  auto cpu_span=std::span<float>(static_cast<float*>(cpu_out.mapped()),count);
  if(borrowed_input) { std::memcpy(in.mapped(),pcm.data(),pcm.size()); input.bytes=std::span<const uint8_t>(static_cast<const uint8_t*>(in.mapped()),pcm.size()); }
  ZERO_ASSIGN(a,ZeBuffer::create(*ctx,size_t(blocks)*8192,ZeMemory::device_unfilled));ZERO_ASSIGN(b,ZeBuffer::create(*ctx,size_t(blocks)*8192,ZeMemory::device_unfilled));
  const bool pinned_output=std::getenv("ZERO_ASR_PINNED_OUTPUT")!=nullptr;
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,size_t(count)*4,pinned_output?ZeMemory::host:ZeMemory::device_unfilled));ZERO_ASSIGN(peak,ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(tw.mapped(),repeated.data(),tw.size()));ZERO_CHECK(ctx->copy(e.mapped(),table.finalization.data(),e.size()));ZERO_CHECK(ctx->copy(coeff.mapped(),pp.coefficients.data(),coeff.size()));ZERO_CHECK(ctx->copy(filter.mapped(),plan.time.data(),filter.size()));
  ZERO_ASSIGN(setup,ZeBatch::create(*ctx,6));ZERO_CHECK(forward(setup,k,filter,fs,tw,e,1));ZERO_CHECK(setup.prepare());ZERO_CHECK(setup.run());
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,fused_frame?16:17));
  if(fused_frame) ZERO_CHECK(asr::record_resample_frame_radf4(batch,frame,in,b,*frames,*channels,blocks,advance,preload));
  else ZERO_CHECK(asr::record_resample_frame(batch,frame,in,a,*frames,*channels,blocks,advance,preload));
  ZERO_CHECK(forward(batch,k,a,b,tw,e,blocks,fused_frame));
  auto groups=[&](uint32_t n){return 1+(blocks*n-1)/64;};
  ZERO_CHECK(batch.add("spectrum",mul,{groups(1024),1,1},{64,1,1},{a,filter,b,ZeArg::u32(blocks)}));
  ZERO_CHECK(batch.add("preprocess",pre,{groups(256),1,1},{64,1,1},{b,e,a,ZeArg::u32(blocks)}));
  ZERO_CHECK(batch.add("radb2",b2,{groups(516),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks)}));
  ZERO_CHECK(batch.add("radb4_2",b4,{groups(264),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(2)}));
  ZERO_CHECK(batch.add("radb4_3",b4,{groups(288),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks),ZeArg::u32(3)}));
  ZERO_CHECK(batch.add("radb4_4",b4,{groups(384),1,1},{64,1,1},{b,tw,a,ZeArg::u32(blocks),ZeArg::u32(4)}));
  ZERO_CHECK(batch.add("radb4_5",b4,{groups(512),1,1},{64,1,1},{a,tw,b,ZeArg::u32(blocks),ZeArg::u32(5)}));
  if(*rate==48000)ZERO_CHECK(asr::record_resample_gather_48000(batch,outk,b,out,blocks,*frames));else ZERO_CHECK(asr::record_resample_poly_full(batch,outk,b,coeff,out,blocks,*frames));
  ZERO_CHECK(asr::record_resample_normalize(batch,max,scale,out,peak,count));ZERO_CHECK(batch.prepare());
  const double setup_ms=elapsed(t);std::vector<float> actual(count);
  if(pinned_input) std::memcpy(in.mapped(),pcm.data(),pcm.size()); else ZERO_CHECK(ctx->copy(in.mapped(),pcm.data(),pcm.size()));
  ZERO_CHECK(batch.run());
  if(pinned_output) std::memcpy(actual.data(),out.mapped(),out.size()); else ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
  ZERO_ASSIGN(ref,asr::resample_pcm16(input,count));if(ref.size()!=actual.size()) return failure("benchmark result size differs",ErrorCode::validation);
  ZERO_CHECK(asr::resample_pcm16_into(input,cpu_span));
  if(std::memcmp(ref.data(),cpu_span.data(),ref.size()*sizeof(float))!=0) return failure("pinned CPU output differs",ErrorCode::validation);
  for(size_t i=0;i<ref.size();++i)if(std::bit_cast<uint32_t>(ref[i])!=std::bit_cast<uint32_t>(actual[i])) {std::fprintf(stderr,"mismatch at %zu: %08x %08x\n",i,std::bit_cast<uint32_t>(ref[i]),std::bit_cast<uint32_t>(actual[i]));return failure("Xe output differs",ErrorCode::validation);}
  std::printf("{\"setup_ms\":%.6f,\"rate\":%u,\"channels\":%u,\"frames\":%u,\"blocks\":%u,\"device_bytes\":%zu,\"host_pinned_bytes\":%zu,\"output_residency\":\"%s\",\"parity\":true}\n",setup_ms,*rate,*channels,*frames,blocks,tw.size()+e.size()+coeff.size()+filter.size()+fs.size()+(pinned_input?0:in.size())+a.size()+b.size()+(pinned_output?0:out.size())+peak.size(),cpu_out.size()+(pinned_input?in.size():0)+(pinned_output?out.size():0),pinned_output?"host_usm":"device");
  for(uint32_t r=0;r<*repeats;++r) for(int pos=0;pos<4;++pos) {
    bool gpu=(pos==1||pos==2)!=(r%2!=0); t=Clock::now();
    if(gpu) {if(pinned_input) {if(!borrowed_input) std::memcpy(in.mapped(),pcm.data(),pcm.size());} else ZERO_CHECK(ctx->copy(in.mapped(),pcm.data(),pcm.size()));auto u=Clock::now();ZERO_CHECK(batch.run());double gpu_ms=elapsed(u),device_ms=elapsed(t);auto v=Clock::now();if(!pinned_output) ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));double read_ms=pinned_output?0:elapsed(v);std::printf("{\"arm\":\"xe_host_output\",\"round\":%u,\"position\":%d,\"ms\":%.6f,\"submit_sync_ms\":%.6f,\"output_ready_ms\":%.6f,\"read_ms\":%.6f}\n",r,pos,elapsed(t),gpu_ms,device_ms,read_ms);}
    else {ZERO_CHECK(asr::resample_pcm16_into(input,cpu_span));double cpu_ms=elapsed(t);if(!pinned_output) ZERO_CHECK(ctx->copy(out.mapped(),cpu_span.data(),out.size()));std::printf("{\"arm\":\"cpu_host_output\",\"round\":%u,\"position\":%d,\"ms\":%.6f,\"output_ready_ms\":%.6f}\n",r,pos,cpu_ms,elapsed(t));}
  }
  return {};
}
int main(int argc,char** argv) {
  auto result=run(argc,argv);
  if(!result) { std::fprintf(stderr,"%s\n",result.error().message.c_str()); return 1; }
  return 0;
}
