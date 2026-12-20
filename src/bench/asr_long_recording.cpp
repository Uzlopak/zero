#include "audio/wav_file.hpp"
#include "bench/media_process.hpp"
#include "core/status.hpp"
#include <array>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <simdjson.h>
#include <unistd.h>

namespace {
using namespace zero;
namespace fs = std::filesystem;
struct Temp {
  std::string path;
  ~Temp() {
    if (!path.empty()) {
      std::error_code ec;
      fs::remove_all(path, ec);
    }
  }
};
void u16(std::ostream &out, uint16_t n) {
  out.put(char(n));
  out.put(char(n >> 8));
}
void u32(std::ostream &out, uint32_t n) {
  u16(out, uint16_t(n));
  u16(out, uint16_t(n >> 16));
}
[[nodiscard]] Status boundary(const std::string &path, audio::Pcm16View a, audio::Pcm16View b) {
  constexpr size_t offset = 1195 * 32000;
  if (a.sample_rate != 16000 || a.channels != 1 || b.sample_rate != 16000 || b.channels != 1)
    return failure("clips must be 16 kHz mono PCM16");
  if (a.bytes.size() > offset || b.bytes.size() <= 3 * 32000)
    return failure("use a short first clip and a second clip longer than 3 s");
  const uint64_t size = uint64_t(offset) + 2 * 32000 + b.bytes.size();
  if (size > UINT32_MAX - 36)
    return failure("output exceeds RIFF limit");
  std::ofstream out(path, std::ios::binary);
  if (!out)
    return failure("cannot create boundary WAV", ErrorCode::io);
  out.write("RIFF", 4);
  u32(out, uint32_t(size + 36));
  out.write("WAVEfmt ", 8);
  u32(out, 16);
  u16(out, 1);
  u16(out, 1);
  u32(out, 16000);
  u32(out, 32000);
  u16(out, 2);
  u16(out, 16);
  out.write("data", 4);
  u32(out, uint32_t(size));
  std::array<char, 4096> zeros{};
  const auto silence = [&](size_t left) {
    while (left) {
      const auto n = std::min(left, zeros.size());
      out.write(zeros.data(), std::streamsize(n));
      left -= n;
    }
  };
  silence(offset - a.bytes.size());
  out.write(reinterpret_cast<const char *>(a.bytes.data()), std::streamsize(a.bytes.size()));
  silence(2 * 32000);
  out.write(reinterpret_cast<const char *>(b.bytes.data()), std::streamsize(b.bytes.size()));
  out.close();
  return out ? Status{} : failure("cannot write boundary WAV", ErrorCode::io);
}
struct ResultRow {
  std::string text, language;
  bool exhausted;
  double seconds;
};
[[nodiscard]] Result<ResultRow> parse(std::string_view json) {
  simdjson::dom::parser p;
  simdjson::dom::element d;
  std::string_view text, language;
  ResultRow r{};
  if (p.parse(json.data(), json.size()).get(d) || d["audio_seconds"].get(r.seconds) ||
      d["transcription"]["text"].get(text) || d["transcription"]["language"].get(language) ||
      d["transcription"]["exhausted"].get(r.exhausted))
    return failure("invalid benchmark JSON");
  r.text = text;
  r.language = language;
  return r;
}
[[nodiscard]] Result<std::string> invoke(const std::string &bench, const std::string &model,
                                         const std::string &path) {
  ZERO_ASSIGN(out, media::run({bench, model, path, "1", "128"}));
  if (out.code)
    return failure("benchmark failed: " + out.err);
  return out.out;
}
[[nodiscard]] Status run(int argc, char **argv) {
  if (argc == 2 && (std::string_view(argv[1]) == "--help" || std::string_view(argv[1]) == "-h")) {
    std::cout << "usage: asr_long_recording BENCH MODEL CORPUS [--result FILE] [--save-wav FILE]\n";
    return {};
  }
  std::vector<std::string> positional;
  std::string saved, export_path;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg = argv[i];
    if (arg == "--result" || arg == "--save-wav") {
      auto& path = arg == "--result" ? saved : export_path;
      if (!path.empty() || ++i == argc || !argv[i][0] || std::string_view(argv[i]).starts_with("--"))
        return failure("invalid path for " + std::string(arg));
      path = argv[i];
    } else if (arg.starts_with('-'))
      return failure("unknown option");
    else
      positional.emplace_back(arg);
  }
  if (positional.size() != 3)
    return failure("usage: asr_long_recording BENCH MODEL CORPUS [--result FILE] [--save-wav FILE]");
  const auto left = (fs::path(positional[2]) / "jfk.wav").string(),
             right = (fs::path(positional[2]) / "asr_zh.wav").string();
  ZERO_ASSIGN(a, audio::WavFile::open(left));
  ZERO_ASSIGN(b, audio::WavFile::open(right));
  char name[] = "/tmp/zero-asr-long-XXXXXX";
  if (!::mkdtemp(name))
    return failure("cannot create temporary directory", ErrorCode::io);
  Temp temp{name};
  const auto wav = temp.path + "/boundary.wav";
  ZERO_CHECK(boundary(wav, a.pcm(), b.pcm()));
  if (!export_path.empty()) {
    std::error_code ec;
    if (!fs::copy_file(wav, export_path, ec)) return failure("cannot save fixture: " + ec.message(), ErrorCode::io);
  }
  std::string json;
  if (!saved.empty()) {
    std::ifstream in(saved);
    if (!in)
      return failure("cannot open saved result", ErrorCode::io);
    json.assign(std::istreambuf_iterator<char>(in), {});
    if (!in.eof() && in.fail())
      return failure("cannot read saved result", ErrorCode::io);
  } else {
    ZERO_ASSIGN(value, invoke(positional[0], positional[1], wav));
    json = std::move(value);
  }
  ZERO_ASSIGN(result, parse(json));
  std::cout << json;
  if (json.empty() || json.back() != '\n')
    std::cout << '\n';
  ZERO_ASSIGN(ja, invoke(positional[0], positional[1], left));
  ZERO_ASSIGN(jb, invoke(positional[0], positional[1], right));
  ZERO_ASSIGN(ra, parse(ja));
  ZERO_ASSIGN(rb, parse(jb));
  if (result.seconds <= 1200 || result.exhausted || ra.exhausted || rb.exhausted)
    return failure("short or truncated boundary run");
  if (result.language != "English,Chinese" || result.text != ra.text + rb.text)
    return failure("joined transcript differs from isolated speech");
  return {};
}
} // namespace
int main(int argc, char **argv) {
  auto r = run(argc, argv);
  if (!r) {
    std::cerr << r.error().message << '\n';
    return 1;
  }
  return 0;
}
