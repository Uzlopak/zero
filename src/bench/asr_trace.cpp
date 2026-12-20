// Standalone trace of the native 16 kHz ASR frontend.
#include "audio/wav.hpp"
#include "cli/media_trace.hpp"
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

[[nodiscard]] Status trace_audio(const audio::Pcm16View& pcm,const std::string& directory) {
  if (pcm.sample_rate!=16000 || pcm.frames<201)
    return failure("ASR feature tracing needs at least 201 frames of 16 kHz mono or stereo PCM16");
  const auto dir=ze_kernel_directory();
  ZERO_ASSIGN(ctx,ZeContext::create());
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
  const size_t frames=pcm.frames/160;
  const auto floats=[&](size_t n){return ZeBuffer::create(*ctx,n*sizeof(float),ZeMemory::device_unfilled);};
  ZERO_ASSIGN(wave,floats(pcm.frames));
  ZERO_ASSIGN(power,floats(frames*201));
  ZERO_ASSIGN(mel,floats(frames*128));
  ZERO_ASSIGN(maximum,floats(1));
  ZERO_ASSIGN(flags,floats(frames));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,6));
  batch.set_section("asr.pcm");
  ZERO_CHECK(asr::record_pcm16(batch,convert.kernel,input,wave,pcm.frames,pcm.channels));
  ZERO_CHECK(asr::record_features(batch,{stft.kernel,validate.kernel,log.kernel,reduce.kernel,scale.kernel},
      {wave,hann,dense,twiddles,power,mel,maximum,ranges,taps,flags},pcm.frames));
  ZERO_CHECK(batch.prepare());
  MediaTrace trace;
  ZERO_CHECK(batch.run(true));
  return trace.finish("asr",frames,"frame",directory,
      std::format("16 kHz PCM16 | channels={} | {} input frames | 128 mel bins | device input to device features",
                  pcm.channels,pcm.frames));
}

[[nodiscard]] Status run(int argc,char** argv) {
  std::string path,directory;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (i+1>=argc || !*argv[i+1]) return failure("missing value for "+std::string(flag));
    const std::string_view value=argv[++i];
    if (flag=="--audio") path=value;
    else if (flag=="--trace-graph") directory=value;
    else if (flag!="--trace" || value!="asr") return failure("invalid ASR trace option: "+std::string(flag));
  }
  if (path.empty()) return failure("usage: asr_trace --audio FILE.wav [--trace asr] [--trace-graph DIR]");
  std::ifstream file(path,std::ios::binary|std::ios::ate);
  if (!file) return failure("cannot open WAV: "+path,ErrorCode::io);
  const auto size=file.tellg();
  if (size<=0 || size>std::streamoff(UINT32_MAX)) return failure("invalid WAV file size");
  std::vector<uint8_t> bytes(size_t(size),0);
  if (!file.seekg(0).read(reinterpret_cast<char*>(bytes.data()),size))
    return failure("cannot read WAV: "+path,ErrorCode::io);
  ZERO_ASSIGN(pcm,audio::parse_wav(bytes,UINT32_MAX));
  return trace_audio(pcm,directory);
}
}

int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"asr_trace: "<<status.error().message<<'\n';
  return status?0:1;
}
