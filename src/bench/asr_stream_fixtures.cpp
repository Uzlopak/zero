#include "audio/wav_file.hpp"
#include "core/status.hpp"
#include <array>
#include <bit>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace {
using namespace zero;
namespace fs = std::filesystem;
constexpr uint32_t rate = 16000, stereo_frames = 10 * rate + 201;
constexpr std::array names{"long.wav", "late.wav", "peak.wav", "stereo_tail.wav"};
void u16(std::ostream &out, uint16_t n) {
  out.put(char(n));
  out.put(char(n >> 8));
}
void u32(std::ostream &out, uint32_t n) {
  u16(out, uint16_t(n));
  u16(out, uint16_t(n >> 16));
}
[[nodiscard]] Status header(std::ostream &out, uint32_t frames, uint32_t channels) {
  const uint64_t bytes = uint64_t(frames) * channels * 2;
  if (bytes > UINT32_MAX - 36)
    return failure("output WAV exceeds RIFF limit");
  out.write("RIFF", 4);
  u32(out, uint32_t(bytes + 36));
  out.write("WAVEfmt ", 8);
  u32(out, 16);
  u16(out, 1);
  u16(out, uint16_t(channels));
  u32(out, rate);
  u32(out, rate * channels * 2);
  u16(out, uint16_t(channels * 2));
  u16(out, 16);
  out.write("data", 4);
  u32(out, uint32_t(bytes));
  return out ? Status{} : failure("cannot write WAV header", ErrorCode::io);
}
int16_t sample(std::span<const uint8_t> data, size_t n) {
  return std::bit_cast<int16_t>(uint16_t(uint16_t(data[2 * n]) | (uint16_t(data[2 * n + 1]) << 8)));
}
[[nodiscard]] Status generate(const std::string &path, const std::string &output) {
  std::error_code ec;
  const auto source = fs::canonical(path, ec);
  if (ec)
    return failure("cannot resolve input WAV", ErrorCode::io);
  for (const auto *name : names) {
    const fs::path target = fs::path(output) / name;
    auto resolved = fs::weakly_canonical(target, ec);
    if (ec)
      return failure("cannot resolve output WAV", ErrorCode::io);
    if (resolved == source)
      return failure("an output path refers to the source WAV");
    const bool exists = fs::exists(target, ec);
    if (ec)
      return failure("cannot inspect output WAV", ErrorCode::io);
    if (exists && fs::equivalent(source, target, ec))
      return failure("an output path refers to the source WAV");
    if (ec)
      return failure("cannot inspect output WAV", ErrorCode::io);
  }
  ZERO_ASSIGN(wav, audio::WavFile::open(source.string()));
  const auto pcm = wav.pcm();
  if (pcm.sample_rate != rate || pcm.channels != 1 || pcm.frames < stereo_frames)
    return failure("input must be a mono 16 kHz PCM16 WAV with at least 160201 samples");
  if (uint64_t(pcm.frames) * 4 > UINT32_MAX - 36)
    return failure("output WAV exceeds RIFF limit");
  fs::create_directories(output, ec);
  if (ec)
    return failure("cannot create output directory", ErrorCode::io);
  for (size_t kind = 0; kind < names.size(); ++kind) {
    const uint32_t frames = kind == 0   ? pcm.frames * 2
                            : kind == 1 ? 6 * rate + 1
                            : kind == 2 ? 12 * rate + 1
                                        : stereo_frames;
    const uint32_t channels = kind == 3 ? 2 : 1;
    std::ofstream out(fs::path(output) / names[kind], std::ios::binary | std::ios::trunc);
    if (!out)
      return failure("cannot create output WAV", ErrorCode::io);
    ZERO_CHECK(header(out, frames, channels));
    if (kind == 0)
      for (int i = 0; i < 2; ++i)
        out.write(reinterpret_cast<const char *>(pcm.bytes.data()), std::streamsize(pcm.bytes.size()));
    else if (kind == 1) {
      std::array<char, 4096> zeros{};
      size_t left = 2 * rate * 2;
      while (left) {
        const auto n = std::min(left, zeros.size());
        out.write(zeros.data(), std::streamsize(n));
        left -= n;
      }
      out.write(reinterpret_cast<const char *>(pcm.bytes.data()), 4 * rate * 2);
      u16(out, 32767);
    } else if (kind == 2) {
      for (size_t i = 0; i < 12 * rate; ++i)
        u16(out, uint16_t(sample(pcm.bytes, i % pcm.frames) / 8));
      u16(out, 32767);
    } else
      for (size_t i = 0; i < stereo_frames; ++i) {
        const auto left = sample(pcm.bytes, i),
                   right = i ? sample(pcm.bytes, i - 1) : int16_t(left == 0 ? 1 : 0);
        u16(out, uint16_t(left));
        u16(out, uint16_t(right));
      }
    out.close();
    if (!out)
      return failure("cannot write output WAV", ErrorCode::io);
  }
  return {};
}
[[nodiscard]] Status split(const std::string &path, const fs::path &output, uint32_t seconds) {
  ZERO_ASSIGN(wav, audio::WavFile::open(path));
  const auto pcm = wav.pcm();
  if (pcm.sample_rate != rate || pcm.frames < 201) return failure("expected at least 201 frames at 16 kHz");
  std::error_code ec;
  if (!fs::create_directories(output, ec))
    return failure("a new output directory is required for split windows", ErrorCode::io);
  size_t offset = 0;
  for (size_t i = 0; offset < pcm.frames; ++i) {
    const size_t remaining = pcm.frames - offset;
    size_t frames = std::min<size_t>(remaining, seconds * rate);
    // A final stream needs at least 201 frames for reflection padding.
    if (remaining > frames && remaining - frames < 201) frames = remaining - 201;
    std::ofstream out(output / ("part" + std::to_string(i) + ".wav"), std::ios::binary | std::ios::noreplace);
    ZERO_CHECK(header(out, uint32_t(frames), pcm.channels));
    const auto bytes = pcm.bytes.subspan(offset * pcm.stride, frames * pcm.stride);
    out.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
    out.close();
    if (!out) return failure("cannot write split WAV", ErrorCode::io);
    offset += frames;
  }
  return {};
}
[[nodiscard]] Status run(int argc, char **argv) {
  std::string path, out;
  uint32_t seconds = 0;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--help" || flag == "-h") {
      std::cout << "usage: asr_stream_fixtures --wav WAV --out DIR [--split-seconds N]\n";
      return {};
    }
    if (++i == argc)
      return failure("missing option value");
    if (flag == "--wav" && path.empty())
      path = argv[i];
    else if (flag == "--out" && out.empty())
      out = argv[i];
    else if (flag == "--split-seconds" && !seconds) {
      ZERO_ASSIGN(n, parse_number<uint32_t>(argv[i], flag));
      if (!n || n > 1200) return failure("window length must be 1 to 1200 seconds");
      seconds = n;
    } else
      return failure("unknown or duplicate option: " + std::string(flag));
  }
  if (path.empty() || out.empty())
    return failure("--wav and --out are required");
  return seconds ? split(path, out, seconds) : generate(path, out);
}
} // namespace
int main(int argc, char **argv) {
  auto result = run(argc, argv);
  if (!result) {
    std::cerr << "stream fixtures: " << result.error().message << '\n';
    return 1;
  }
  return 0;
}
