// Experimental fixed-rate comparison with checked setup and execution.
#include "cli/media_trace.hpp"
#include "qwen-asr/resample_filter_plan.hpp"
#include "qwen-asr/resample_features_harness.hpp"
#include "qwen-asr/resample_features.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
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
Status zero::asr::run_resample_features_harness(int argc,char** argv,bool check_only) {
  using namespace zero;
  if(argc!=18) return failure("usage: asr_resample_xe FRAME F G L FINAL MUL PRE B2 B4 POLY_OR_GATHER MAX SCALE RATE CHANNELS FRAMES PCM16 REPEATS");
  auto rate=parse_number<uint32_t>(argv[13],"rate"), channels=parse_number<uint32_t>(argv[14],"channels"), frames=parse_number<uint32_t>(argv[15],"frames"), repeats=parse_number<uint32_t>(argv[17],"repeats");
  if(!rate||!channels||!frames||!repeats||(*rate!=44100&&*rate!=48000)||(*channels!=1&&*channels!=2)||!*frames||*frames>12000000||!*repeats||*repeats>1000) return failure("invalid benchmark dimensions");
  ZERO_ASSIGN(seed,read_pcm(argv[16])); if(seed.size()%(*channels*2)) return failure("invalid PCM fixture size");
  std::vector<uint8_t> pcm(size_t(*frames)*(*channels)*2); for(size_t i=0;i<pcm.size();++i)pcm[i]=seed[i%seed.size()];
  const uint32_t count=static_cast<uint32_t>((uint64_t(*frames)*16000+*rate-1)/ *rate);
  const uint32_t live=*rate==48000?static_cast<uint32_t>((uint64_t(*frames)+1)/3):static_cast<uint32_t>((uint64_t(*frames)*320+441)/882);
  const uint32_t advance=*rate==48000?1468:1488;
  const uint32_t blocks=live?static_cast<uint32_t>((*rate==48000?uint64_t(live-1)*3:(uint64_t(live-1)*441/160+6))/advance+1):1;
  audio::Pcm16View input{pcm,*rate,*channels,*channels*2,*frames};
  const char* trace_dir=std::getenv("ZERO_ASR_TRACE_GRAPH");
  if(trace_dir && !*trace_dir) return failure("ZERO_ASR_TRACE_GRAPH needs a directory");
  auto t=Clock::now(); ZERO_ASSIGN(ctx,ZeContext::create(trace_dir!=nullptr)); std::vector<ZeModule> modules; modules.reserve(12);
  for(int i=1;i<=12;++i) { ZERO_ASSIGN(module,ZeModule::load(*ctx,argv[i])); modules.push_back(std::move(module)); }
  const bool fused_frame=true;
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
  const bool pinned_output=false;
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,(size_t(count)+32)*4,pinned_output?ZeMemory::host:ZeMemory::device_unfilled));ZERO_ASSIGN(peak,ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(tw.mapped(),repeated.data(),tw.size()));ZERO_CHECK(ctx->copy(e.mapped(),table.finalization.data(),e.size()));ZERO_CHECK(ctx->copy(coeff.mapped(),pp.coefficients.data(),coeff.size()));ZERO_CHECK(ctx->copy(filter.mapped(),plan.time.data(),filter.size()));
  ZERO_ASSIGN(setup,ZeBatch::create(*ctx,6));ZERO_CHECK(forward(setup,k,filter,fs,tw,e,1));ZERO_CHECK(setup.prepare());ZERO_CHECK(setup.run());
  const char* feature_dir=std::getenv("ZERO_ASR_FEATURE_KERNEL_DIR");
  if(!feature_dir) return failure("ZERO_ASR_FEATURE_KERNEL_DIR is required");
  const std::string fd(feature_dir);
  ZERO_ASSIGN(pm,ZeModule::load(*ctx,fd+"/asr_stft_power.bin"));ZERO_ASSIGN(vm,ZeModule::load(*ctx,fd+"/asr_mel_validate.bin"));
  ZERO_ASSIGN(mm,ZeModule::load(*ctx,fd+"/asr_mel_log_sparse.bin"));ZERO_ASSIGN(xm,ZeModule::load(*ctx,fd+"/asr_mel_max_vec4.bin"));
  ZERO_ASSIGN(sm,ZeModule::load(*ctx,fd+"/asr_mel_scale.bin"));
  ZERO_ASSIGN(power_k,pm.kernel("asr_stft_power"));ZERO_ASSIGN(validate_k,vm.kernel("asr_mel_validate"));
  ZERO_ASSIGN(mel_k,mm.kernel("asr_mel_log_sparse"));ZERO_ASSIGN(max_k,xm.kernel("asr_mel_max_vec4"));ZERO_ASSIGN(scale_k,sm.kernel("asr_mel_scale"));
  auto hann=asr::hann_window();auto filters=asr::mel_filters();auto ftw=asr::feature_twiddles();ZERO_ASSIGN(compact,asr::sparse_mel_filters(filters));
  const uint32_t mf=count/160; if(count<201) return failure("ASR feature reflection requires 201 samples",ErrorCode::validation);
  ZERO_ASSIGN(dh,ZeBuffer::create(*ctx,hann.size()*4,ZeMemory::device_unfilled));ZERO_ASSIGN(df,ZeBuffer::create(*ctx,filters.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(dt,ZeBuffer::create(*ctx,ftw.size()*4,ZeMemory::device_unfilled));ZERO_ASSIGN(dr,ZeBuffer::create(*ctx,compact.ranges.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(dtap,ZeBuffer::create(*ctx,compact.taps.size()*4,ZeMemory::device_unfilled));ZERO_ASSIGN(flags,ZeBuffer::create(*ctx,size_t(mf)*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(power,ZeBuffer::create(*ctx,size_t(mf)*201*4,ZeMemory::device_unfilled));ZERO_ASSIGN(mel,ZeBuffer::create(*ctx,(size_t(mf)*128+32)*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(mmax,ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(dh.mapped(),hann.data(),dh.size()));ZERO_CHECK(ctx->copy(df.mapped(),filters.data(),df.size()));ZERO_CHECK(ctx->copy(dt.mapped(),ftw.data(),dt.size()));
  ZERO_CHECK(ctx->copy(dr.mapped(),compact.ranges.data(),dr.size()));ZERO_CHECK(ctx->copy(dtap.mapped(),compact.taps.data(),dtap.size()));
  const asr::FeatureKernels fk{power_k,validate_k,mel_k,max_k,scale_k};
  const asr::FeatureBuffers fb{out,dh,df,dt,power,mel,mmax,dr,dtap,flags};
  std::optional<ZeModule> three_module;std::optional<ZeKernel> three_kernel;
  if(const char* path=std::getenv("ZERO_ASR_RADF4_THREE")) {
    ZERO_ASSIGN(module,ZeModule::load(*ctx,path));three_module.emplace(std::move(module));
    ZERO_ASSIGN(kernel,three_module->kernel("asr_resample_radf4_three"));three_kernel.emplace(std::move(kernel));
  }
  const bool use_three=three_kernel && asr::use_resample_radf4_three(*rate,*frames);
  if(const char* expected=std::getenv("ZERO_ASR_EXPECT_THREE")) {
    if((expected[0]=='1')!=use_three || (expected[0]!='0' && expected[0]!='1') || expected[1]!='\0')
      return failure("unexpected local FFT selection",ErrorCode::validation);
  }
  const asr::ResampleFeatureKernels rk{frame,g,l,z,mul,pre,b2,b4,outk,max,scale,three_kernel?&*three_kernel:nullptr};
  const asr::ResampleFeatureBuffers rb{in,a,b,tw,e,filter,coeff,peak};
  if(check_only) {
    ZERO_ASSIGN(invalid,ZeBatch::create(*ctx,21));
    const asr::ResampleFeatureBuffers aliased{in,a,a,tw,e,filter,coeff,peak};
    if(asr::record_resample_features(invalid,rk,aliased,fk,fb,*rate,*frames,*channels) || invalid.size()!=0)
      return failure("overlapping integrated buffers were accepted",ErrorCode::validation);
    const asr::ResampleFeatureBuffers short_input{in,a,b,tw,e,filter,coeff,peak};
    if(asr::record_resample_features(invalid,rk,short_input,fk,fb,*rate,*frames,3) || invalid.size()!=0)
      return failure("invalid integrated channel count was accepted",ErrorCode::validation);
  }
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,21));
  ZERO_CHECK(asr::record_resample_features(batch,rk,rb,fk,fb,*rate,*frames,*channels));ZERO_CHECK(batch.prepare());
  ZERO_ASSIGN(cpu_batch,ZeBatch::create(*ctx,5));ZERO_CHECK(asr::record_features(cpu_batch,fk,fb,count));ZERO_CHECK(cpu_batch.prepare());
  const double setup_ms=elapsed(t);
  const size_t melbytes=size_t(mf)*128*4;std::vector<uint8_t> expected(mel.size()),actual(mel.size()),poison(mel.size(),0xa5);
  std::vector<uint8_t> wave_poison(out.size(),0xa5),wave_actual(out.size());
  std::vector<uint8_t> scratch_poison;
  if(check_only) scratch_poison.assign(std::max({a.size(),b.size(),power.size(),flags.size(),peak.size(),mmax.size()}),0xa5);
  for(int replay=0;replay<2;++replay) {
    if(replay) for(auto& x:pcm)x^=0xff;
    if(pinned_input) std::memcpy(in.mapped(),pcm.data(),pcm.size()); else ZERO_CHECK(ctx->copy(in.mapped(),pcm.data(),pcm.size()));
    if(check_only) for(const ZeBuffer* scratch:{&a,&b,&power,&flags,&peak,&mmax})
      ZERO_CHECK(ctx->copy(scratch->mapped(),scratch_poison.data(),scratch->size()));
    ZERO_CHECK(ctx->copy(out.mapped(),wave_poison.data(),wave_poison.size()));ZERO_CHECK(ctx->copy(mel.mapped(),poison.data(),poison.size()));
    // Trace only the original GPU input, excluding setup, the CPU oracle and the changed-input replay.
    std::optional<MediaTrace> trace;
    if(trace_dir && !replay) trace.emplace();
    ZERO_CHECK(batch.run(trace.has_value()));
    if(trace) {
      ZERO_CHECK(trace->finish("asr",mf,"frame",trace_dir,
          std::format("{} Hz PCM16 | channels={} | {} input frames | GPU resampling and 128 mel bins",*rate,*channels,*frames)));
      trace.reset();
    }
    ZERO_CHECK(ctx->copy(actual.data(),mel.mapped(),mel.size()));ZERO_CHECK(ctx->copy(wave_actual.data(),out.mapped(),out.size()));
    ZERO_CHECK(asr::resample_pcm16_into(input,cpu_span));
    if(std::memcmp(wave_actual.data(),cpu_span.data(),size_t(count)*4)!=0 ||
       !std::equal(wave_actual.begin()+static_cast<std::ptrdiff_t>(size_t(count)*4),wave_actual.end(),wave_poison.begin()+static_cast<std::ptrdiff_t>(size_t(count)*4)))
      return failure("integrated waveform differs bitwise or guard changed",ErrorCode::validation);
    ZERO_CHECK(ctx->copy(out.mapped(),cpu_span.data(),size_t(count)*4));
    ZERO_CHECK(ctx->copy(mel.mapped(),poison.data(),poison.size()));ZERO_CHECK(cpu_batch.run());ZERO_CHECK(ctx->copy(expected.data(),mel.mapped(),mel.size()));
    if(actual!=expected || !std::equal(actual.begin()+static_cast<std::ptrdiff_t>(melbytes),actual.end(),poison.begin()+static_cast<std::ptrdiff_t>(melbytes)))
      return failure("integrated features differ bitwise or guard changed",ErrorCode::validation);
  }
  std::printf("{\"setup_ms\":%.6f,\"rate\":%u,\"channels\":%u,\"frames\":%u,\"blocks\":%u,\"samples\":%u,\"mel_frames\":%u,\"radf4_three\":%s,\"device_bytes\":%zu,\"host_pinned_bytes\":%zu,\"parity\":true,\"replay\":true}\n",setup_ms,*rate,*channels,*frames,blocks,count,mf,use_three?"true":"false",tw.size()+e.size()+coeff.size()+filter.size()+fs.size()+(pinned_input?0:in.size())+a.size()+b.size()+out.size()+peak.size()+dh.size()+df.size()+dt.size()+dr.size()+dtap.size()+flags.size()+power.size()+mel.size()+mmax.size(),cpu_out.size()+(pinned_input?in.size():0));
  if(check_only || trace_dir) return {};
  for(uint32_t r=0;r<*repeats;++r) for(int pos=0;pos<4;++pos) {
    bool gpu=(pos==1||pos==2)!=(r%2!=0); t=Clock::now();
    if(gpu) {if(pinned_input) {if(!borrowed_input) std::memcpy(in.mapped(),pcm.data(),pcm.size());} else ZERO_CHECK(ctx->copy(in.mapped(),pcm.data(),pcm.size()));ZERO_CHECK(batch.run());}
    else {ZERO_CHECK(asr::resample_pcm16_into(input,cpu_span));ZERO_CHECK(ctx->copy(out.mapped(),cpu_span.data(),size_t(count)*4));ZERO_CHECK(cpu_batch.run());}
    std::printf("{\"arm\":\"%s\",\"round\":%u,\"position\":%d,\"output_ready_ms\":%.6f}\n",gpu?"xe_features":"cpu_features",r,pos,elapsed(t));
  }
  return {};
}
