#include "audio/wav.hpp"
#include "core/test_support.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "ze/module.hpp"

#include <cmath>
#include <cstring>
#include <fstream>
#include <numbers>

namespace {
using namespace zero;
void check(ZeContext& ctx, const ZeKernel& pcm_kernel, const ZeKernel& stft,
           const ZeKernel& fused, const asr::FeatureKernels& k, const ZeBuffer& hann,
           const ZeBuffer& filter, const ZeBuffer& twiddle, const ZeBuffer& ranges,
           const ZeBuffer& taps, std::vector<int16_t> input, uint32_t channels,
           ZeMemory memory) {
  const auto samples = static_cast<uint32_t>(input.size() / channels);
  const uint32_t frames = samples / 160, powers = frames * 201, mels = frames * 128;
  auto in = test_value(ZeBuffer::create(ctx, input.size() * sizeof(int16_t), memory));
  auto wave = test_value(ZeBuffer::create(ctx, size_t(samples) * 4, ZeMemory::device_unfilled));
  auto power = test_value(ZeBuffer::create(ctx, (size_t(powers) + 32) * 4, ZeMemory::device_unfilled));
  auto mel = test_value(ZeBuffer::create(ctx, size_t(mels) * 4, ZeMemory::device_unfilled));
  auto flags = test_value(ZeBuffer::create(ctx, size_t(frames) * 4, ZeMemory::device_unfilled));
  auto maximum = test_value(ZeBuffer::create(ctx, 4, ZeMemory::device_unfilled));
  auto make_batch = [&](bool trial) {
    auto b = test_value(ZeBatch::create(ctx, 6));
    if (!trial) {
      test_ok(asr::record_pcm16(b, pcm_kernel, in, wave, samples, channels));
      test_ok(b.add("stft", stft, {1,frames,1}, {256,1,1},
                    {wave,hann,twiddle,power,ZeArg::u32(samples),ZeArg::u32(frames)}));
    } else {
      test_ok(b.add("fused", fused, {1,frames,1}, {256,1,1},
                    {in,hann,twiddle,power,ZeArg::u32(samples),ZeArg::u32(frames),ZeArg::u32(channels)}));
    }
    test_ok(b.add("validate", k.validate, {1 + (frames - 1) / 64,1,1}, {64,1,1}, {power,flags,ZeArg::u32(frames)}));
    test_ok(b.add("mel", k.mel, {1 + (frames - 1) / 8,128,1}, {8,1,1},
                  {power,filter,ranges,taps,flags,mel,ZeArg::u32(frames)}));
    test_ok(b.add("max", k.maximum, {1,1,1}, {256,1,1}, {mel,maximum,ZeArg::u32(mels)}));
    test_ok(b.add("scale", k.scale, {1 + (mels - 1) / 64,1,1}, {64,1,1}, {mel,maximum,ZeArg::u32(mels)}));
    test_ok(b.prepare()); return b;
  };
  auto base = make_batch(false), trial = make_batch(true);
  std::vector<uint32_t> poison(size_t(powers) + 32, 0x7fa12345), ref(poison.size()), got(poison.size());
  std::vector<uint32_t> expected(mels), actual(mels);
  for (int replay = 0; replay < 2; ++replay) {
    if (replay) for (auto& sample : input) sample = static_cast<int16_t>(~sample);
    test_ok(ctx.copy(in.mapped(), input.data(), in.size()));
    test_ok(ctx.copy(power.mapped(), poison.data(), poison.size() * 4));
    test_ok(base.run()); test_ok(ctx.copy(ref.data(), power.mapped(), ref.size() * 4));
    test_ok(ctx.copy(expected.data(), mel.mapped(), expected.size() * 4));
    test_ok(ctx.copy(power.mapped(), poison.data(), poison.size() * 4));
    test_ok(trial.run()); test_ok(ctx.copy(got.data(), power.mapped(), got.size() * 4));
    test_ok(ctx.copy(actual.data(), mel.mapped(), actual.size() * 4));
    if (got != ref || actual != expected) std::fprintf(stderr,"PCM/STFT mismatch samples=%u channels=%u replay=%d\n",samples,channels,replay);
    test_require(got == ref, "PCM/STFT power and guards are bitwise equal");
    test_require(actual == expected, "PCM/STFT final features are bitwise equal");
    for (size_t i = powers; i < ref.size(); ++i) test_require(ref[i] == poison[i], "power guard unchanged");
  }
}
}
int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 4, "usage: pcm_stft_test KERNEL_DIR FUSED_BIN SPEECH_WAV");
  auto ctx = test_value(ZeContext::create(false)); const std::string dir(argv[1]);
  auto pm = test_value(ZeModule::load(*ctx, dir + "/asr_pcm16_to_f32.bin"));
  auto sm = test_value(ZeModule::load(*ctx, dir + "/asr_stft_power.bin"));
  auto fm = test_value(ZeModule::load(*ctx, argv[2]));
  auto vm = test_value(ZeModule::load(*ctx, dir + "/asr_mel_validate.bin"));
  auto mm = test_value(ZeModule::load(*ctx, dir + "/asr_mel_log_sparse.bin"));
  auto xm = test_value(ZeModule::load(*ctx, dir + "/asr_mel_max_vec4.bin"));
  auto zm = test_value(ZeModule::load(*ctx, dir + "/asr_mel_scale.bin"));
  auto p = test_value(pm.kernel("asr_pcm16_to_f32")), s = test_value(sm.kernel("asr_stft_power"));
  auto f = test_value(fm.kernel("asr_stft_power")), v = test_value(vm.kernel("asr_mel_validate"));
  auto m = test_value(mm.kernel("asr_mel_log_sparse")), x = test_value(xm.kernel("asr_mel_max_vec4"));
  auto z = test_value(zm.kernel("asr_mel_scale"));
  test_require(f.info().spill_bytes == 0 && f.info().private_bytes == 0, "fused kernel spills");
  auto h = asr::hann_window(); auto filter = asr::mel_filters(); auto twiddle = asr::feature_twiddles();
  auto compact = test_value(asr::sparse_mel_filters(filter));
  auto upload = [&](const auto& data) {
    auto out = test_value(ZeBuffer::create(*ctx, data.size() * 4, ZeMemory::device_unfilled));
    test_ok(ctx->copy(out.mapped(), data.data(), out.size())); return out;
  };
  auto dh = upload(h), df = upload(filter), dt = upload(twiddle), dr = upload(compact.ranges), da = upload(compact.taps);
  const asr::FeatureKernels k{s,v,m,x,z};
  for (uint32_t channels : {1u,2u}) for (size_t n : {201u,319u,320u,321u,359u,360u,479u,480u,481u,1601u}) {
    for (int kind = 0; kind < 4; ++kind) {
      std::vector<int16_t> input(n * channels);
      if (kind == 1) { input.front() = INT16_MAX; input.back() = INT16_MIN; }
      if (kind == 2) for (size_t i = 0; i < input.size(); ++i) input[i] = i % 2 ? INT16_MIN : INT16_MAX;
      if (kind == 3) for (size_t i = 0; i < input.size(); ++i) input[i] = static_cast<int16_t>(std::sin(float(i) * (2.f * std::numbers::pi_v<float> / 37.f)) * 30000.f);
      for (auto mem : {ZeMemory::host, ZeMemory::device_unfilled})
        check(*ctx,p,s,f,k,dh,df,dt,dr,da,input,channels,mem);
    }
  }
  std::ifstream file(argv[3], std::ios::binary | std::ios::ate); test_require(bool(file), "open speech WAV");
  auto length = file.tellg(); test_require(length > 0, "speech WAV length");
  std::vector<uint8_t> bytes(static_cast<size_t>(length)); file.seekg(0);
  file.read(reinterpret_cast<char*>(bytes.data()), length); test_require(bool(file), "read speech WAV");
  auto view = test_value(audio::parse_wav(bytes, UINT32_MAX));
  test_require(view.sample_rate == 16000, "speech WAV is 16 kHz");
  std::vector<int16_t> input(view.bytes.size() / sizeof(int16_t)); std::memcpy(input.data(),view.bytes.data(),view.bytes.size());
  for (auto mem : {ZeMemory::host, ZeMemory::device_unfilled})
    check(*ctx,p,s,f,k,dh,df,dt,dr,da,input,view.channels,mem);
}
