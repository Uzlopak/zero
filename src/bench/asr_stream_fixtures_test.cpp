#include "bench/media_test.hpp"
#include "audio/wav.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <unistd.h>

namespace {
using namespace zero;
using namespace zero::media_test;
std::string read(const std::string& path) {
  std::ifstream f(path, std::ios::binary);
  test_require(bool(f), "open fixture");
  return {std::istreambuf_iterator<char>(f), std::istreambuf_iterator<char>()};
}
audio::Pcm16View parse(const std::string& bytes) {
  return test_value(
      audio::parse_wav(std::span(reinterpret_cast<const uint8_t*>(bytes.data()), bytes.size()), UINT32_MAX));
}
int16_t sample(const audio::Pcm16View& p, size_t index) {
  auto n = 2 * index;
  return std::bit_cast<int16_t>(uint16_t(uint16_t(p.bytes[n]) | (uint16_t(p.bytes[n + 1]) << 8)));
}
int16_t source(size_t i) {
  return int16_t(int(i % 201) - 100);
}
Output generate(const std::string& file, const std::string& dir) {
  return run({MEDIA_TOOL_PATH, "--wav", file, "--out", dir});
}
void fixtures() {
  TempDir t;
  auto input = t.path + "/input.wav", out = t.path + "/out";
  constexpr size_t n = 11 * 16000 + 17;
  wav(input, n);
  auto original = read(input);
  test_require(generate(input, out).code == 0, "generate streaming fixtures");
  test_require(read(input) == original, "source preserved");
  auto file = read(out + "/long.wav");
  auto long_wav = parse(file);
  test_require(long_wav.channels == 1 && long_wav.sample_rate == 16000 && long_wav.frames == 2 * n, "long shape");
  for (size_t i = 0; i < 2 * n; ++i) test_require(sample(long_wav, i) == source(i % n), "long samples");
  file = read(out + "/late.wav");
  auto late = parse(file);
  test_require(late.channels == 1 && late.frames == 96001, "late shape");
  for (size_t i = 0; i < late.frames; ++i)
    test_require(sample(late, i) == (i < 32000 ? 0 : i < 96000 ? source(i - 32000) : 32767), "late samples");
  file = read(out + "/peak.wav");
  auto peak = parse(file);
  test_require(peak.channels == 1 && peak.frames == 192001, "peak shape");
  for (size_t i = 0; i < peak.frames; ++i)
    test_require(sample(peak, i) == (i < 192000 ? source(i % n) / 8 : 32767), "peak samples");
  file = read(out + "/stereo_tail.wav");
  auto stereo = parse(file);
  test_require(stereo.channels == 2 && stereo.frames == 160201, "stereo tail shape");
  for (size_t i = 0; i < stereo.frames; ++i)
    test_require(sample(stereo, 2 * i) == source(i) && sample(stereo, 2 * i + 1) == (i ? source(i - 1) : 0),
                 "stereo samples");
}
void errors() {
  TempDir t;
  std::error_code ec;
  auto src = t.path + "/long.wav";
  wav(src, 160201);
  auto original = read(src);
  test_require(generate(src, t.path).code != 0 && read(src) == original &&
                   !std::filesystem::exists(t.path + "/late.wav", ec),
               "reject source path");
  auto out = t.path + "/dir";
  std::filesystem::create_directory(out, ec);
  test_require(!ec, "create fixture directory");
  test_require(::link(src.c_str(), (out + "/peak.wav").c_str()) == 0, "create hardlink");
  test_require(generate(src, out).code != 0 && read(src) == original &&
                   !std::filesystem::exists(out + "/long.wav", ec),
               "reject source hardlink");
  auto short_file = t.path + "/short.wav";
  wav(short_file, 100);
  test_require(generate(short_file, t.path + "/short").code != 0, "reject short input");
  auto silent = t.path + "/silent.wav";
  wav(silent, 160201);
  auto bytes = read(silent);
  auto pcm = parse(bytes);
  const auto offset = reinterpret_cast<const char*>(pcm.bytes.data()) - bytes.data();
  std::fill(bytes.begin() + offset, bytes.end(), 0);
  write(silent, bytes);
  auto quiet = t.path + "/quiet";
  test_require(generate(silent, quiet).code == 0, "generate silent input");
  auto result = read(quiet + "/stereo_tail.wav");
  auto stereo = parse(result);
  test_require(sample(stereo, 0) == 0 && sample(stereo, 1) == 1, "silent stereo channels differ");
}
void windows() {
  TempDir t;
  const auto src = t.path + "/in.wav", out = t.path + "/parts";
  wav(src, 2 * 480000 + 201, 2);
  const auto split = [&](std::string value) {
    return run({MEDIA_TOOL_PATH, "--wav", src, "--out", out, "--split-seconds", value});
  };
  for (auto value : {"0", "-1", "1201", "1.5"}) test_require(split(value).code != 0, "bad window length");
  test_require(split("30").code == 0, "split stereo into 30-second streams");
  auto original = read(src);
  auto pcm = parse(original);
  size_t offset = 0;
  for (const auto& name : {"part0.wav", "part1.wav", "part2.wav"}) {
    auto file = read(out + "/" + name);
    auto part = parse(file);
    test_require(part.channels == 2 && part.frames == (offset < 2 * 480000 * 4 ? 480000 : 201) &&
                     std::ranges::equal(part.bytes, pcm.bytes.subspan(offset, part.bytes.size())),
                 "preserve all channels and the short final window");
    offset += part.bytes.size();
  }
  test_require(offset == pcm.bytes.size() && split("30").code != 0, "no loss or overwrite");
  const auto tiny = t.path + "/tail.wav", tail = t.path + "/tail";
  wav(tiny, 80001);
  test_require(run({MEDIA_TOOL_PATH, "--wav", tiny, "--out", tail, "--split-seconds", "5"}).code == 0 &&
                   parse(read(tail + "/part0.wav")).frames == 79800 &&
                   parse(read(tail + "/part1.wav")).frames == 201,
               "leave enough samples for the last stream without adding silence");
}
} // namespace
int main() {
  fixtures();
  windows();
  errors();
}
