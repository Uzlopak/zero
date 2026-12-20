#include "core/test_support.hpp"
#include "qwen-asr/resample_features.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <cstdint>
#include <vector>
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==2,"usage: resample_features_16k_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create(false));const std::string dir=argv[1];
  auto pcm_m=test_value(ZeModule::load(*ctx,dir+"/asr_pcm16_to_f32.bin"));auto pm=test_value(ZeModule::load(*ctx,dir+"/asr_stft_power.bin"));
  auto vm=test_value(ZeModule::load(*ctx,dir+"/asr_mel_validate.bin"));auto mm=test_value(ZeModule::load(*ctx,dir+"/asr_mel_log_sparse.bin"));
  auto xm=test_value(ZeModule::load(*ctx,dir+"/asr_mel_max_vec4.bin"));auto sm=test_value(ZeModule::load(*ctx,dir+"/asr_mel_scale.bin"));
  auto pcm=test_value(pcm_m.kernel("asr_pcm16_to_f32"));auto pk=test_value(pm.kernel("asr_stft_power"));auto vk=test_value(vm.kernel("asr_mel_validate"));
  auto mk=test_value(mm.kernel("asr_mel_log_sparse"));auto xk=test_value(xm.kernel("asr_mel_max_vec4"));auto sk=test_value(sm.kernel("asr_mel_scale"));
  const asr::FeatureKernels fk{pk,vk,mk,xk,sk};auto hann=asr::hann_window();auto filters=asr::mel_filters();auto tw=asr::feature_twiddles();auto sparse=test_value(asr::sparse_mel_filters(filters));
  constexpr uint32_t frames=481,mf=frames/160;std::vector<uint8_t> data(frames*4);for(size_t i=0;i<data.size();++i)data[i]=static_cast<uint8_t>((i*37+71)&255);
  auto in=test_value(ZeBuffer::create(*ctx,data.size(),ZeMemory::device_unfilled));auto wave=test_value(ZeBuffer::create(*ctx,frames*4,ZeMemory::device_unfilled));
  auto dh=test_value(ZeBuffer::create(*ctx,hann.size()*4,ZeMemory::device_unfilled));auto df=test_value(ZeBuffer::create(*ctx,filters.size()*4,ZeMemory::device_unfilled));
  auto dt=test_value(ZeBuffer::create(*ctx,tw.size()*4,ZeMemory::device_unfilled));auto dr=test_value(ZeBuffer::create(*ctx,sparse.ranges.size()*4,ZeMemory::device_unfilled));auto taps=test_value(ZeBuffer::create(*ctx,sparse.taps.size()*4,ZeMemory::device_unfilled));
  auto power=test_value(ZeBuffer::create(*ctx,mf*201*4,ZeMemory::device_unfilled));auto mel=test_value(ZeBuffer::create(*ctx,(mf*128+32)*4,ZeMemory::device_unfilled));
  auto max=test_value(ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));auto flags=test_value(ZeBuffer::create(*ctx,mf*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(dh.mapped(),hann.data(),dh.size()));test_ok(ctx->copy(df.mapped(),filters.data(),df.size()));test_ok(ctx->copy(dt.mapped(),tw.data(),dt.size()));
  test_ok(ctx->copy(dr.mapped(),sparse.ranges.data(),dr.size()));test_ok(ctx->copy(taps.mapped(),sparse.taps.data(),taps.size()));
  const asr::FeatureBuffers fb{wave,dh,df,dt,power,mel,max,dr,taps,flags};
  auto candidate=test_value(ZeBatch::create(*ctx,6));test_ok(asr::record_pcm_features(candidate,pcm,in,fk,fb,frames,2));test_ok(candidate.prepare());
  auto baseline=test_value(ZeBatch::create(*ctx,6));test_ok(asr::record_pcm16(baseline,pcm,in,wave,frames,2));test_ok(asr::record_features(baseline,fk,fb,frames));test_ok(baseline.prepare());
  auto invalid=test_value(ZeBatch::create(*ctx,6));test_require(!asr::record_pcm_features(invalid,pcm,in,fk,fb,200,2),"short 16 kHz waveform rejected");
  std::vector<uint8_t> poison(mel.size(),0xa5),a(mel.size()),b(mel.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) for(auto& x:data)x^=0xff;
    test_ok(ctx->copy(in.mapped(),data.data(),data.size()));
    test_ok(ctx->copy(mel.mapped(),poison.data(),poison.size()));test_ok(candidate.run());test_ok(ctx->copy(a.data(),mel.mapped(),a.size()));
    test_ok(ctx->copy(mel.mapped(),poison.data(),poison.size()));test_ok(baseline.run());test_ok(ctx->copy(b.data(),mel.mapped(),b.size()));
    test_require(a==b,"16 kHz wrapper matches existing PCM and feature path bitwise");
    test_require(std::equal(a.end()-128,a.end(),poison.end()-128),"16 kHz feature guard unchanged");
  }
}
