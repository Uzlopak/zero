#include "qwen-asr/transcriber.hpp"
#include <algorithm>
#include <array>
#include <barrier>
#include <chrono>
#include <cstdio>
#include <optional>
#include <sys/resource.h>
#include <thread>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
using Outputs = std::array<asr::Transcription, 2>;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double, std::milli>(Clock::now() - start).count();
}

[[nodiscard]] Result<Outputs> wave(asr::Transcriber& model, const std::array<audio::Pcm16View, 2>& audio,
                                   bool paired, uint32_t run) {
  std::array<std::optional<Result<asr::Transcription>>, 2> results;
  std::array<double, 2> done{}, first{}, queued{};
  auto start = Clock::now();
  auto invoke = [&](size_t i) {
    auto wait = elapsed(start);
    results[i].emplace(model.transcribe(audio[i], "", "", 1024));
    done[i] = elapsed(start);
    if (*results[i]) {
      first[i] = wait + (**results[i]).first_ms;
      queued[i] = wait + (**results[i]).queue_ms;
    }
  };
  if (paired) {
    std::barrier ready(2, [&]() noexcept { start = Clock::now(); });
    std::jthread peer([&] { ready.arrive_and_wait(); invoke(1); });
    ready.arrive_and_wait();
    invoke(0);
  } else {
    invoke(0);
    invoke(1);
  }
  ZERO_ASSIGN(a, std::move(*results[0]));
  ZERO_ASSIGN(b, std::move(*results[1]));
  if (a.paired_steps != b.paired_steps || (!paired && a.paired_steps))
    return failure("inconsistent ASR pairing");
  const auto wall = std::max(done[0], done[1]);
  const auto seconds = (double(audio[0].frames) + audio[1].frames) / 16000.;
  struct rusage usage{};
  if (getrusage(RUSAGE_SELF, &usage)) return failure("cannot read peak RSS");
  std::printf("{\"run\":%u,\"paired\":%s,\"paired_steps\":%u,\"wall_ms\":%.4f,"
              "\"audio_s_per_s\":%.5f,\"tokens\":[%zu,%zu],\"first_ms\":[%.4f,%.4f],"
              "\"done_ms\":[%.4f,%.4f],\"queued_ms\":[%.4f,%.4f],\"peak_rss_kib\":%ld,"
              "\"kv_bytes\":[%zu,%zu]}\n",
              run, paired ? "true" : "false", a.paired_steps, wall, seconds * 1000 / wall, a.ids.size(),
              b.ids.size(), first[0], first[1], done[0], done[1], queued[0], queued[1], usage.ru_maxrss,
              a.peak_kv_bytes, b.peak_kv_bytes);
  std::fflush(stdout);
  return Outputs{std::move(a), std::move(b)};
}

[[nodiscard]] Status run(char** argv) {
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[4], "runs"));
  if (!runs || runs > 1000) return failure("runs must be between 1 and 1000");
  ZERO_ASSIGN(a, audio::WavFile::open(argv[2]));
  ZERO_ASSIGN(b, audio::WavFile::open(argv[3]));
  ZERO_ASSIGN(model, asr::Transcriber::load(argv[1]));
  std::optional<Outputs> expected;
  for (uint32_t n = 0; n <= runs; ++n) {
    for (uint32_t j = 0; j < 2; ++j) {
      ZERO_ASSIGN(current, wave(model, {a.pcm(), b.pcm()}, (n + j) % 2, n));
      if (!expected) {
        expected.emplace(std::move(current));
        continue;
      }
      for (size_t i = 0; i < 2; ++i) {
        const auto& x = (*expected)[i];
        const auto& y = current[i];
        if (x.ids != y.ids || x.language != y.language || x.text != y.text || x.exhausted != y.exhausted)
          return failure("concurrent transcription differs from serial reference");
      }
    }
  }
  return {};
}
} // namespace
int main(int argc, char** argv) {
  if (argc != 5) {
    std::fprintf(stderr, "usage: asr_pair_bench MODEL_DIR FIRST.wav SECOND.wav RUNS\n");
    return 2;
  }
  auto status = run(argv);
  if (!status) std::fprintf(stderr, "%s\n", status.error().message.c_str());
  return status ? 0 : 1;
}
