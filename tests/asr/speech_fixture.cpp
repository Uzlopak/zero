// Reproduce the continuous-speech benchmark fixtures from the original recording.
#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <memory>
#include <numbers>
#include <numeric>
#include <sndfile.h>
#include <string_view>
#include <vector>

namespace {
constexpr int up = 160, down = 441, radius = 10 * down;
std::vector<double> taps() {
  // The baseline used a DC-normalized Kaiser-windowed sinc, beta 5, with zero padding.
  std::vector<double> h(2 * radius + 1);
  for (int i = -radius; i <= radius; ++i) {
    double x = std::numbers::pi * i / down;
    double t = double(i) / radius;
    const auto window = std::cyl_bessel_i(0., 5 * std::sqrt(1 - t * t));
    h[size_t(i + radius)] = window * (i ? std::sin(x) / x : 1.);
  }
  const auto scale = up / std::accumulate(h.begin(), h.end(), 0.);
  for (auto& coefficient : h)
    coefficient *= scale;
  return h;
}

bool extract(const char* source, const char* destination, int seconds) {
  SF_INFO input{};
  using File = std::unique_ptr<SNDFILE, decltype(&sf_close)>;
  File file(sf_open(source, SFM_READ, &input), sf_close);
  if (!file || input.samplerate != 44100 || input.channels != 2 ||
      sf_seek(file.get(), 30 * 44100, SEEK_SET) != 30 * 44100)
    return false;
  std::error_code ec;
  if (std::filesystem::equivalent(source, destination, ec))
    return false;
  const int frames = seconds * 44100;
  std::vector<double> stereo(size_t(frames) * 2), pcm(size_t(seconds) * 16000);
  if (sf_readf_double(file.get(), stereo.data(), frames) != frames)
    return false;
  file.reset();
  auto h = taps();
  for (int i = 0; i < int(pcm.size()); ++i) {
    const int center = i * down;
    const int first = std::max(0, (center - radius + up - 1) / up);
    const int last = std::min(frames - 1, (center + radius) / up);
    for (int j = first; j <= last; ++j) {
      auto index = size_t(j) * 2;
      pcm[size_t(i)] += (stereo[index] + stereo[index + 1]) * 0.5 * h[size_t(center - j * up + radius)];
    }
  }
  SF_INFO output{};
  output.samplerate = 16000;
  output.channels = 1;
  output.format = SF_FORMAT_WAV | SF_FORMAT_PCM_16;
  File wav(sf_open(destination, SFM_WRITE, &output), sf_close);
  if (!wav || sf_command(wav.get(), SFC_SET_CLIPPING, nullptr, SF_TRUE) != SF_TRUE) return false;
  if (sf_writef_double(wav.get(), pcm.data(), sf_count_t(pcm.size())) != sf_count_t(pcm.size()))
    return false;
  return sf_close(wav.release()) == 0;
}
} // namespace
int main(int argc, char** argv) {
  int seconds = 50;
  if (argc == 4) {
    std::string_view value(argv[3]);
    auto [end, ec] = std::from_chars(value.data(), value.data() + value.size(), seconds);
    if (ec != std::errc{} || end != value.data() + value.size() || seconds < 1 || seconds > 300) {
      std::fputs("Expected an integer duration of 1 to 300 seconds.\n", stderr);
      return 1;
    }
  }
  if ((argc == 3 || argc == 4) && extract(argv[1], argv[2], seconds))
    return 0;
  std::fputs("Expected readable 44.1 kHz stereo source and writable WAV. Usage: asr_speech_fixture SOURCE "
             "OUTPUT.wav [SECONDS]\n",
             stderr);
  return 1;
}
