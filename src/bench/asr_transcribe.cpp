#include "audio/wav_file.hpp"
#include "bench/asr_segment_sweep_align.hpp"
#include "cli/asr.hpp"
#include "core/file_read.hpp"
#include "qwen-asr/transcriber.hpp"

#include <chrono>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sys/resource.h>
#include <vector>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
double elapsed_ms(Clock::time_point start) {
  return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 4 || argc > 7)
    return failure("usage: asr_transcribe_bench MODEL_DIR AUDIO.wav RUNS [MAX_TOKENS [CHUNK_SECONDS [REFERENCE]]]");
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[3], "RUNS"));
  if (!runs || runs > 1000) return failure("RUNS must be between 1 and 1000");
  uint32_t max_tokens = 1024;
  if (argc >= 5) {
    ZERO_ASSIGN(n, parse_number<uint32_t>(argv[4], "MAX_TOKENS"));
    if (!n) return failure("MAX_TOKENS must be positive");
    max_tokens = n;
  }
  uint32_t target = 1200;
  if (argc >= 6) {
    ZERO_ASSIGN(n, parse_number<uint32_t>(argv[5], "CHUNK_SECONDS"));
    if (!n || n > 1200) return failure("CHUNK_SECONDS must be between 1 and 1200");
    target = n;
  }
  std::string reference;
  if (argc == 7) {
    std::ifstream input(argv[6]);
    ZERO_ASSIGN(text, read_text(input, argv[6]));
    if (text.empty()) return failure("empty reference transcript");
    reference = std::move(text);
  }
  ZERO_ASSIGN(wav, audio::WavFile::open(argv[2]));
  const auto pcm=wav.pcm();
  if (pcm.sample_rate != 16000) return failure("benchmark requires a 16000 Hz WAV file", ErrorCode::unsupported);
  const auto load_start = Clock::now();
  ZERO_ASSIGN(model, asr::Transcriber::load(argv[1]));
  const double startup_ms = elapsed_ms(load_start);
  const double audio_seconds = double(pcm.frames) / pcm.sample_rate;
  for (uint32_t run = 0; run < runs; ++run) {
    std::vector<asr::RecordingChunk> pieces;
    std::vector<std::string> transcripts;
    const auto start = Clock::now();
    ZERO_ASSIGN(result, model.transcribe_file(wav, "", "", max_tokens, target, {},
        [&](const auto& chunk, std::string_view text) {
          pieces.push_back(chunk);
          if (!reference.empty()) transcripts.emplace_back(text);
        }));
    const double wall_ms = elapsed_ms(start);
    if (!std::isfinite(result.first_ms) || !std::isfinite(result.decode_ms) || result.first_ms < 0 ||
        result.decode_ms < 0)
      return failure("invalid transcription timings", ErrorCode::validation);
    struct rusage usage{};
    if (getrusage(RUSAGE_SELF, &usage) != 0) return failure("cannot read peak process memory", ErrorCode::io);
    ZERO_ASSIGN(result_json, cli::format_asr(result.language, result.text, result.exhausted, true));
    std::string score;
    if (!reference.empty()) {
      ZERO_ASSIGN(comparison, asr_sweep::compare(reference, transcripts));
      score = ",\"comparison\":" + comparison;
    }
    result_json.pop_back(); // remove the formatter's newline before embedding the object
    const size_t count = result.ids.size();
    const size_t decode_tokens = count ? count - 1 : 0;
    const double decode_tps = result.decode_ms > 0 ? double(decode_tokens) * 1000.0 / result.decode_ms : 0;
    const double audio_tps = wall_ms > 0 ? audio_seconds * 1000.0 / wall_ms : 0;
    std::cout << std::setprecision(17) << "{\"run\":" << run << ",\"phase\":\"" << (run ? "warm" : "first")
              << "\",\"startup_ms\":" << startup_ms << ",\"wall_ms\":" << wall_ms
              << ",\"first_ms\":" << result.first_ms << ",\"decode_ms\":" << result.decode_ms
              << ",\"generated_tokens\":" << count << ",\"decode_tokens\":" << decode_tokens
              << ",\"decode_tokens_per_second\":" << decode_tps << ",\"audio_seconds\":" << audio_seconds
              << ",\"audio_seconds_per_second\":" << audio_tps << ",\"peak_rss_kib\":" << usage.ru_maxrss
              << ",\"peak_kv_bytes\":" << result.peak_kv_bytes << ",\"chunk_seconds\":" << target
              << ",\"chunks\":[";
    for (size_t i = 0; i < pieces.size(); ++i) {
      const auto& chunk = pieces[i];
      std::cout << (i ? "," : "") << "{\"end\":" << chunk.end << ",\"offset\":" << chunk.audio.offset
                << ",\"frames\":" << chunk.audio.frames << ",\"padding\":" << chunk.audio.padding
                << "}";
    }
    std::cout << "],\"transcription\":" << result_json << score << "}\n";
    if (!std::cout) return failure("cannot write benchmark output", ErrorCode::io);
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  auto status = run(argc, argv);
  if (!status) {
    std::cerr << status.error().message << '\n';
    return 1;
  }
  return 0;
}
