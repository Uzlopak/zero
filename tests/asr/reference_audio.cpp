#include "bench/media_process.hpp"
#include "reference_io.hpp"
#include <array>
#include <cmath>
#include <format>
#include <fstream>
#include <iostream>
#include <openssl/sha.h>
#include <sndfile.h>
#include <soxr.h>

namespace asr_ref {
namespace {
Tensor resample(const Tensor& pcm, int rate) {
  const int64_t n = (pcm.numel() * 16000 + rate - 1) / rate;
  auto result = at::zeros({n}, at::kFloat);
  size_t used = 0, produced = 0;
  auto quality = soxr_quality_spec(SOXR_HQ, 0);
  const auto error = soxr_oneshot(rate, 16000, 1, pcm.data_ptr<float>(), size_t(pcm.numel()), &used,
                                  result.data_ptr<float>(), size_t(n), &produced, nullptr, &quality, nullptr);
  TORCH_CHECK(!error && used == size_t(pcm.numel()) && produced + 1 >= size_t(n), "resampling failed");
  return result;
}

// Slaney's linear scale below 1 kHz and logarithmic scale above it, with unit-area triangles.
Tensor filters() {
  constexpr double step = 200.0 / 3;
  const double log_step = std::log(6.4) / 27;
  const double high = 15 + std::log(8.) / log_step;
  std::array<double, 130> edge{};
  for (size_t i = 0; i < edge.size(); ++i) {
    double mel = double(i) * (high / 129);
    edge[i] = mel < 15 ? mel * step : 1000 * std::exp(log_step * (mel - 15));
  }
  auto values = at::empty({201, 128}, at::kFloat);
  auto* p = values.data_ptr<float>();
  for (int bin = 0; bin <= 200; ++bin) {
    for (size_t i = 0; i < 128; ++i) {
      double left = (40 * bin - edge[i]) / (edge[i + 1] - edge[i]);
      double right = (edge[i + 2] - 40 * bin) / (edge[i + 2] - edge[i + 1]);
      *p++ = float(std::max(0., std::min(left, right)) * (2 / (edge[i + 2] - edge[i])));
    }
  }
  return values;
}
} // namespace

Tensor waveform(const fs::path& path, bool streaming) {
  SF_INFO info{};
  std::unique_ptr<SNDFILE, decltype(&sf_close)> file(sf_open(path.c_str(), SFM_READ, &info), sf_close);
  TORCH_CHECK(file && info.frames > 0 && info.channels > 0 && info.samplerate > 0, "cannot read ", path);
  if (streaming)
    TORCH_CHECK(info.samplerate == 16000 && (info.format & SF_FORMAT_SUBMASK) == SF_FORMAT_PCM_16,
                "streaming reference expects 16 kHz PCM16");
  auto input = at::empty({info.frames, info.channels}, at::kFloat);
  TORCH_CHECK(sf_readf_float(file.get(), input.data_ptr<float>(), info.frames) == info.frames, "short input");
  Tensor pcm = info.channels == 1 ? input.flatten() : input.mean(1);
  if (info.samplerate != 16000)
    pcm = resample(pcm, info.samplerate);
  const float peak = pcm.abs().max().item<float>();
  TORCH_CHECK(std::isfinite(peak), "nonfinite PCM");
  if (peak > 1)
    pcm.div_(peak);
  return pcm;
}
Tensor features(const Tensor& pcm) {
  TORCH_CHECK(pcm.numel() > 200, "audio too short for reflected STFT");
  auto spec = at::stft(pcm.unsqueeze(0), 400, 160, 400, at::hann_window(400, at::kFloat), true, "reflect",
                       false, true, true);
  auto power = spec.slice(-1, 0, -1).abs().pow(2);
  auto log = at::matmul(filters().t(), power).clamp_min(1.e-10).log10();
  return ((at::maximum(log, log.max() - 8.) + 4.) / 4.).squeeze(0).contiguous();
}
std::string checksum(const Tensor& pcm) {
  unsigned char digest[SHA256_DIGEST_LENGTH];
  SHA256(static_cast<const unsigned char*>(pcm.data_ptr()), pcm.nbytes(), digest);
  std::string hex;
  for (auto byte : digest)
    hex += std::format("{:02x}", byte);
  return hex;
}
std::pair<Tensor, bool> native_mel(const fs::path& build, const Tensor& pcm, const Tensor& mel) {
  TempDir tmp(build);
  save(tmp.path / "speech.pcm.f32", pcm.data_ptr(), pcm.nbytes());
  save(tmp.path / "speech.mel.f32", mel.data_ptr(), mel.nbytes());
  const auto output = tmp.path / "native.f32";
  auto child = checked(zero::media::run({build / "qwen_asr_features_test", build / "ze"},
                                        {{"ZERO_ASR_FEATURE_REFERENCE_DIR", tmp.path},
                                         {"ZERO_ASR_FEATURE_ONLY", "speech"},
                                         {"ZERO_ASR_FEATURE_OUTPUT", output}}));
  auto actual = at::empty_like(mel);
  std::ifstream in(output, std::ios::binary);
  TORCH_CHECK(in.read(static_cast<char*>(actual.data_ptr()), std::streamsize(actual.nbytes())) &&
                  in.peek() == EOF && at::isfinite(actual).all().item<bool>(),
              "invalid native features ", child.err);
  if (child.code)
    std::cerr << child.err;
  return {actual, child.code == 0};
}
} // namespace asr_ref
