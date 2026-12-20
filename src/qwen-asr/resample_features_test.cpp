#include "core/test_support.hpp"
#include "qwen-asr/resample_features.hpp"
#include <cstdint>
#include <limits>
int main() {
  using namespace zero;
  for(uint32_t rate:{16000u,44100u,48000u}) for(uint32_t frames:{201u,1001u,44101u,48001u}) {
    auto shape=asr::resample_feature_shape(rate,frames);
    const uint64_t count=(uint64_t(frames)*16000+rate-1)/rate;
    if(count<201) { test_require(!shape,"feature reflection rejects short waveform"); continue; }
    test_require(bool(shape),"valid resample shape");
    test_require(shape->samples==count,"ceil output length");
    test_require((rate==16000)==(shape->blocks==0),"16 kHz bypass needs no FFT blocks");
    if(rate==48000) test_require(shape->advance==1468 && shape->preload==290,"48 kHz overlap-save schedule");
    if(rate==44100) test_require(shape->advance==1488 && shape->preload==280,"44.1 kHz overlap-save schedule");
  }
  for(uint32_t rate:{44100u,48000u}) {
    test_require(!asr::use_resample_radf4_three(rate,rate*45-1),"short clip keeps baseline FFT");
    test_require(asr::use_resample_radf4_three(rate,rate*45),"long clip selects local FFT");
  }
  test_require(!asr::use_resample_radf4_three(16000,16000*60),"16 kHz bypass never selects local FFT");
  test_require(!asr::resample_feature_shape(32000,1000),"unsupported conversion rejected");
  test_require(!asr::resample_feature_shape(0,1000),"invalid rate rejected");
  test_require(!asr::resample_feature_shape(16000,200),"reflection minimum enforced");
  test_require(!asr::resample_feature_shape(44100,std::numeric_limits<uint32_t>::max()),"oversized graph rejected");
}
