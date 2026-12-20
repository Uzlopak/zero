#include "audio/wav_file.hpp"
#include "cli/asr.hpp"
#include "qwen-asr/transcriber.hpp"

#include <chrono>
#include <iostream>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}

Status measure(asr::Transcriber& model, const audio::Pcm16View& pcm, uint32_t run, asr::StreamMode mode) {
  ZERO_ASSIGN(stream, model.stream(pcm.channels, "", "", 256, pcm.frames, mode));
  std::string previous;
  size_t previous_kv = 0;
  auto event = [&](const asr::StreamUpdate& u, double ms, size_t bytes) -> Status {
    const auto& r = u.result;
    const bool grew = previous_kv && r.retained_kv_bytes > previous_kv;
    ZERO_ASSIGN(json, cli::format_asr(r.language, r.text, r.exhausted, true));
    size_t kept = 0;
    while (kept < previous.size() && kept < r.text.size() && previous[kept] == r.text[kept]) ++kept;
    while (kept < previous.size() && (uint8_t(previous[kept]) & 0xc0) == 0x80) --kept;
    std::cout << "{\"run\":" << run << ",\"frames\":" << u.frames << ",\"final\":" << (u.final ? "true" : "false")
              << ",\"mode\":\"" << (mode == asr::StreamMode::reuse ? "reuse" : "replay")
              << "\",\"reused_rows\":" << r.reused_rows
              << ",\"kv_grew\":" << (grew ? "true" : "false") << ",\"previous_kv_bytes\":" << previous_kv
              << ",\"retained_kv_bytes\":" << r.retained_kv_bytes << ",\"update_ms\":" << ms
              << ",\"retained_pcm_bytes\":" << bytes << ",\"revised_bytes\":" << previous.size() - kept
              << ",\"ids\":[";
    for (size_t i = 0; i < r.ids.size(); ++i) std::cout << (i ? "," : "") << r.ids[i];
    std::cout << "]," << std::string_view(json).substr(1);
    if (!std::cout) return failure("cannot write stream benchmark result", ErrorCode::io);
    previous = r.text;
    previous_kv = r.retained_kv_bytes;
    return {};
  };
  auto input = pcm.bytes;
  while (!input.empty()) {
    const auto n = std::min(input.size(), size_t(asr::Stream::interval) * pcm.stride);
    const auto start = Clock::now();
    ZERO_CHECK(stream.push(input.first(n),
                           [&](const auto& u) { return event(u, elapsed(start), stream.retained_pcm_bytes()); }));
    input = input.subspan(n);
  }
  const auto start = Clock::now();
  ZERO_ASSIGN(final, stream.finish());
  return event(final, elapsed(start), stream.retained_pcm_bytes());
}
Status run(int argc, char** argv) {
  if (argc != 4 && argc != 5) return failure("usage: asr_stream_bench MODEL_DIR WAV RUNS [reuse|replay|both]");
  const std::string_view mode = argc == 5 ? argv[4] : "reuse";
  if (mode != "reuse" && mode != "replay" && mode != "both") return failure("invalid stream mode");
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[3], "RUNS"));
  if (!runs || runs > 1000) return failure("expected 1 to 1000 runs");
  ZERO_ASSIGN(wav, audio::WavFile::open(argv[2]));
  const auto pcm = wav.pcm();
  if (pcm.sample_rate != 16000) return failure("expected 16 kHz WAV");
  ZERO_ASSIGN(model, asr::Transcriber::load(argv[1]));
  for (uint32_t i = 0; i < runs; ++i) {
    for (unsigned side = 0; side < 2; ++side) {
      const bool cache = (side ^ (i % 2)) != 0;
      if (mode == "both" || (mode == "reuse") == cache)
        ZERO_CHECK(measure(model, pcm, i, cache ? asr::StreamMode::reuse : asr::StreamMode::replay));
    }
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) {
    std::cerr << status.error().message << '\n';
    return 1;
  }
}
