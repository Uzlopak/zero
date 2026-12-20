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

Status measure(asr::Transcriber& model, const audio::Pcm16View& pcm, uint32_t run, asr::StreamMode mode,
               int window, asr::StreamPolicy policy) {
  ZERO_ASSIGN(stream, model.stream(pcm.channels, "", "", 256, pcm.frames, mode, policy));
  std::string previous;
  size_t previous_kv = 0;
  auto event = [&](const asr::StreamUpdate& u, double ms, size_t bytes) -> Status {
    const auto& r = u.result;
    const bool grew = previous_kv && r.retained_kv_bytes > previous_kv;
    ZERO_ASSIGN(json, cli::format_asr(r.language, r.text, r.exhausted, true));
    size_t kept = 0;
    while (kept < previous.size() && kept < r.text.size() && previous[kept] == r.text[kept]) ++kept;
    while (kept < previous.size() && (uint8_t(previous[kept]) & 0xc0) == 0x80) --kept;
    std::cout << "{\"run\":" << run << ",\"window\":" << window << ",\"frames\":" << u.frames
              << ",\"committed_frames\":" << u.committed_frames << ",\"committed_bytes\":" << u.committed_bytes
              << ",\"final\":" << (u.final ? "true" : "false")
              << ",\"mode\":\"" << (mode == asr::StreamMode::reuse ? "reuse" : "replay")
              << "\",\"reused_rows\":" << r.reused_rows
              << ",\"kv_grew\":" << (grew ? "true" : "false") << ",\"previous_kv_bytes\":" << previous_kv
              << ",\"retained_kv_bytes\":" << r.retained_kv_bytes << ",\"update_ms\":" << ms
              << ",\"frontend_upload_bytes\":" << r.frontend_upload_bytes
              << ",\"frontend_retained_bytes\":" << r.frontend_retained_bytes
              << ",\"frontend_stft_frames\":" << r.frontend_stft_frames
              << ",\"frontend_ms\":" << r.frontend_ms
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
  auto start = Clock::now();
  while (!input.empty()) {
    const auto n = std::min(input.size(), size_t(asr::Stream::interval) * pcm.stride);
    start = Clock::now();
    ZERO_CHECK(stream.push(input.first(n),
                           [&](const auto& u) { return event(u, elapsed(start), stream.retained_pcm_bytes()); }));
    input = input.subspan(n);
  }
  if (pcm.frames % asr::Stream::interval == 0) start = Clock::now();
  ZERO_ASSIGN(final, stream.finish());
  return event(final, elapsed(start), stream.retained_pcm_bytes());
}
Status run(int argc, char** argv) {
  if (argc < 4) return failure("usage: asr_stream_bench MODEL_DIR WAV RUNS [reuse|replay|both [MORE_WAV ...]] [--continuous]");
  const bool continuous = std::string_view(argv[argc - 1]) == "--continuous";
  if (continuous && --argc < 4) return failure("missing stream benchmark inputs");
  const auto policy = continuous ? asr::StreamPolicy::continuous : asr::StreamPolicy::pauses;
  const std::string_view mode = argc >= 5 ? argv[4] : "reuse";
  if (mode != "reuse" && mode != "replay" && mode != "both") return failure("invalid stream mode");
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[3], "RUNS"));
  if (!runs || runs > 1000) return failure("expected 1 to 1000 runs");
  ZERO_ASSIGN(model, asr::Transcriber::load(argv[1]));
  for (int window = 0; window == 0 || window + 4 < argc; ++window) {
    ZERO_ASSIGN(wav, audio::WavFile::open(argv[window ? window + 4 : 2]));
    const auto pcm = wav.pcm();
    if (pcm.sample_rate != 16000) return failure("expected 16 kHz WAV");
    for (uint32_t i = 0; i < runs; ++i) {
      for (unsigned side = 0; side < 2; ++side) {
        const bool cache = (side ^ (i % 2)) != 0;
        if (mode == "both" || (mode == "reuse") == cache)
          ZERO_CHECK(measure(model, pcm, i, cache ? asr::StreamMode::reuse : asr::StreamMode::replay, window, policy));
      }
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
