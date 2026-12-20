// Standalone trace of the native 16 kHz ASR frontend.
#include "audio/wav.hpp"
#include "cli/media_trace.hpp"
#include "format/safetensors.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/stem.hpp"
#include "qwen-asr/encoder.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "runner/kernel.hpp"
#include "ze/kernels.hpp"
#include <fstream>

namespace {
using namespace zero;

template<class T>
[[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx,const T& data) {
  const size_t bytes=data.size()*sizeof(*data.data());
  ZERO_ASSIGN(buffer,ZeBuffer::create(ctx,bytes,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buffer.mapped(),data.data(),bytes));
  return buffer;
}

[[nodiscard]] Status trace_audio(const audio::Pcm16View& pcm,const std::string& directory,
                                 const std::string& model,uint32_t runs,bool encoder,bool isolate) {
  if (pcm.sample_rate!=16000 || pcm.frames<201)
    return failure("ASR feature tracing needs at least 201 frames of 16 kHz mono or stereo PCM16");
  const auto dir=ze_kernel_directory();
  const uint32_t frames=pcm.frames/160;
  ZERO_ASSIGN(rows,asr::encoder_rows(frames));
  if (!model.empty() && rows>65536) return failure("ASR stem exceeds the encoder row limit");
  ZERO_ASSIGN(ctx,ZeContext::create(!runs));
  std::optional<asr::Stem> stem;
  std::optional<asr::EncoderAttention> block;
  ZeBuffer encoded,residual;
  if (!model.empty()) {
    ZERO_ASSIGN(file,SafeTensorsFile::open(model));
    ZERO_ASSIGN(tensors,asr::stem_tensors(file));
    ZERO_ASSIGN(stage,asr::Stem::create(*ctx,dir,tensors));
    stem.emplace(std::move(stage));
    ZERO_ASSIGN(out,ZeBuffer::create(*ctx,size_t(rows)*896*2,ZeMemory::device_unfilled));
    encoded=std::move(out);
    if (encoder) {
      ZERO_ASSIGN(weights,asr::attention_tensors(file));
      ZERO_ASSIGN(attention,asr::EncoderAttention::create(*ctx,dir,weights));
      block.emplace(std::move(attention));
      ZERO_ASSIGN(result,ZeBuffer::create(*ctx,encoded.size(),ZeMemory::device_unfilled));
      residual=std::move(result);
    }
  }
  ZERO_ASSIGN(convert,Qwen4ZeKernel::load(*ctx,dir,"asr_pcm16_to_f32"));
  ZERO_ASSIGN(stft,Qwen4ZeKernel::load(*ctx,dir,"asr_stft_power"));
  ZERO_ASSIGN(validate,Qwen4ZeKernel::load(*ctx,dir,"asr_mel_validate"));
  ZERO_ASSIGN(log,Qwen4ZeKernel::load(*ctx,dir,"asr_mel_log_sparse"));
  ZERO_ASSIGN(reduce,Qwen4ZeKernel::load(*ctx,dir,"asr_mel_max_vec4"));
  ZERO_ASSIGN(scale,Qwen4ZeKernel::load(*ctx,dir,"asr_mel_scale"));

  const auto filters=asr::mel_filters();
  ZERO_ASSIGN(sparse,asr::sparse_mel_filters(filters));
  ZERO_ASSIGN(hann,upload(*ctx,asr::hann_window()));
  ZERO_ASSIGN(dense,upload(*ctx,filters));
  ZERO_ASSIGN(twiddles,upload(*ctx,asr::feature_twiddles()));
  ZERO_ASSIGN(ranges,upload(*ctx,sparse.ranges));
  ZERO_ASSIGN(taps,upload(*ctx,sparse.taps));
  ZERO_ASSIGN(input,upload(*ctx,pcm.bytes));
  const auto floats=[&](size_t n){return ZeBuffer::create(*ctx,n*sizeof(float),ZeMemory::device_unfilled);};
  ZERO_ASSIGN(wave,floats(pcm.frames));
  ZERO_ASSIGN(power,floats(frames*201));
  ZERO_ASSIGN(mel,floats(frames*128));
  ZERO_ASSIGN(maximum,floats(1));
  ZERO_ASSIGN(flags,floats(frames));
  const uint32_t extra=block ? 4*((rows+103)/104) : 0;
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,6+(stem ? 4*((frames+99)/100) : 0)+extra));
  batch.set_section("asr.pcm");
  ZERO_CHECK(asr::record_pcm16(batch,convert.kernel,input,wave,pcm.frames,pcm.channels));
  ZERO_CHECK(asr::record_features(batch,{stft.kernel,validate.kernel,log.kernel,reduce.kernel,scale.kernel},
      {wave,hann,dense,twiddles,power,mel,maximum,ranges,taps,flags},pcm.frames));
  if (stem) ZERO_CHECK(stem->record(batch,mel,encoded,frames));
  if (block && !isolate) ZERO_CHECK(block->record(batch,encoded,residual,rows));
  ZERO_CHECK(batch.prepare());
  std::optional<ZeBatch> isolated;
  if (isolate) {
    ZERO_CHECK(batch.run());
    ZERO_ASSIGN(stage,ZeBatch::create(*ctx,extra));
    ZERO_CHECK(block->record(stage,encoded,residual,rows));
    ZERO_CHECK(stage.prepare());
    isolated.emplace(std::move(stage));
  }
  if (runs) {
    auto& measured=isolated ? *isolated : batch;
    using Clock=std::chrono::steady_clock;
    ZERO_CHECK(measured.run());
    for (uint32_t i=0;i<runs;++i) {
      const auto begin=Clock::now();
      ZERO_CHECK(measured.run());
      const double ms=std::chrono::duration<double,std::milli>(Clock::now()-begin).count();
      std::cout<<std::format("{{\"frames\":{},\"encoder_rows\":{},\"run\":{},\"ms\":{:.6f}}}\n",
                             frames,stem ? rows : 0,i,ms);
    }
    return {};
  }
  MediaTrace trace;
  ZERO_CHECK(batch.run(true));
  return trace.finish("asr",frames,"frame",directory,
      std::format("16 kHz PCM16 | channels={} | {} input frames | 128 mel bins | device input to {}",
                  pcm.channels,pcm.frames,stem ? std::format("encoder rows={}{}",rows,block ? " through first attention residual" : "") : "device features"));
}

[[nodiscard]] Status run(int argc,char** argv) {
  std::string path,directory,model;
  uint32_t runs=0;
  bool trace=false,encoder=false,isolate=false;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--encoder") { encoder=true; continue; }
    if (flag=="--encoder-only") { encoder=true; isolate=true; continue; }
    if (i+1>=argc || !*argv[i+1]) return failure("missing value for "+std::string(flag));
    const std::string_view value=argv[++i];
    if (flag=="--audio") path=value;
    else if (flag=="--model") model=value;
    else if (flag=="--bench-runs") {
      ZERO_ASSIGN(n,parse_number<uint32_t>(value,flag));
      if (!n) return failure("benchmark runs must be positive");
      runs=n;
    }
    else if (flag=="--trace-graph") directory=value;
    else if (flag=="--trace" && value=="asr") trace=true;
    else return failure("invalid ASR trace option: "+std::string(flag));
  }
  if (encoder && model.empty()) return failure("encoder attention requires --model");
  if (isolate && !runs) return failure("--encoder-only requires --bench-runs");
  if (runs && (trace || !directory.empty())) return failure("benchmark timing and tracing require separate runs");
  if (path.empty()) return failure("usage: asr_trace --audio FILE.wav [--model MODEL.safetensors [--encoder | --encoder-only]] [--trace-graph DIR | --bench-runs N]");
  std::ifstream file(path,std::ios::binary|std::ios::ate);
  if (!file) return failure("cannot open WAV: "+path,ErrorCode::io);
  const auto size=file.tellg();
  if (size<=0 || size>std::streamoff(UINT32_MAX)) return failure("invalid WAV file size");
  std::vector<uint8_t> bytes(size_t(size),0);
  if (!file.seekg(0).read(reinterpret_cast<char*>(bytes.data()),size))
    return failure("cannot read WAV: "+path,ErrorCode::io);
  ZERO_ASSIGN(pcm,audio::parse_wav(bytes,UINT32_MAX));
  return trace_audio(pcm,directory,model,runs,encoder,isolate);
}
}

int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"asr_trace: "<<status.error().message<<'\n';
  return status?0:1;
}
