#include "audio/wav_file.hpp"
#include "bench/media_test.hpp"
#include "qwen-asr/stream.hpp"
#include <simdjson.h>
#include <algorithm>
#include <chrono>
#include <csignal>
#include <cerrno>
#include <fstream>
#include <iostream>
#include <poll.h>
#include <sstream>
#include <thread>
#include <unistd.h>

namespace {
using namespace zero;
using namespace zero::media_test;
constexpr auto hop = asr::Stream::interval;
using Clock = std::chrono::steady_clock;

[[nodiscard]] Status validate(std::string_view line, uint32_t expected, bool final) {
  simdjson::dom::parser parser;
  simdjson::dom::element row;
  uint64_t frames, committed_frames, committed_bytes;
  bool finished, exhausted;
  std::string_view text, language;
  if (parser.parse(line.data(), line.size()).get(row) || row["frames"].get(frames) || frames != expected ||
      row["final"].get(finished) || finished != final || row["exhausted"].get(exhausted) ||
      row["text"].get(text) || row["language"].get(language) ||
      row["committed_frames"].get(committed_frames) || committed_frames > frames ||
      row["committed_bytes"].get(committed_bytes) || committed_bytes > text.size())
    return failure("invalid stream event fields or boundaries");
  return {};
}

[[nodiscard]] Status send_pcm(int fd, std::span<const uint8_t> data, Clock::time_point deadline) {
  constexpr size_t chunks[] = {1, 4093, 17, 8191, 2, 257, 16381, 5, 1024, 33};
  size_t i = 0;
  while (!data.empty()) {
    if (Clock::now() >= deadline) return failure("timed out feeding PCM stream");
    const auto n = ::write(fd, data.data(), std::min(data.size(), chunks[i++ % std::size(chunks)]));
    if (n < 0 && errno == EINTR) continue;
    if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
      pollfd wait{fd, POLLOUT, 0};
      const auto remaining = std::chrono::ceil<std::chrono::milliseconds>(deadline - Clock::now()).count();
      if (remaining <= 0) return failure("timed out feeding PCM stream");
      const int ready = ::poll(&wait, 1, int(std::min<int64_t>(remaining, 1000)));
      if (ready < 0 && errno == EINTR) continue;
      if (ready < 0 || (wait.revents & (POLLERR | POLLHUP | POLLNVAL)))
        return failure("PCM stream input closed or poll failed", ErrorCode::io);
      continue;
    }
    if (n <= 0) return failure("cannot feed PCM stream", ErrorCode::io);
    data = data.subspan(size_t(n));
  }
  return {};
}
} // namespace

int main(int argc, char** argv) {
  std::signal(SIGPIPE, SIG_IGN);
  test_require(argc == 2, "pass zero executable");
  auto help = run({argv[1], "asr", "--help"});
  test_require(!help.code && help.out.contains("--stream") && help.out.contains("PCM16LE"), "stream help");
  const auto* model = std::getenv("ZERO_ASR_TEST_MODEL");
  const auto* wav_path = std::getenv("ZERO_ASR_TEST_WAV");
  if (model && !*model) model = nullptr;
  if (wav_path && !*wav_path) wav_path = nullptr;
  test_require(!wav_path || model, "ZERO_ASR_TEST_WAV requires ZERO_ASR_TEST_MODEL");
  if (!wav_path) {
    std::cerr << "ASR stream integration skipped: set ZERO_ASR_TEST_WAV to enable real audio checks\n";
    return 0;
  }
  auto file = test_value(audio::WavFile::open(wav_path));
  const auto pcm = file.pcm();
  test_require(pcm.sample_rate == 16000 && pcm.channels == 1 && pcm.frames >= hop,
               "use at least 2s of mono PCM16");
  auto command = [&](std::string input) {
    return std::vector<std::string>{argv[1],        "asr", "--model", model, "--stream",
                                    "--max-tokens", "64",  "--audio", input};
  };
  auto recorded = run(command(wav_path));
  test_require(!recorded.code, recorded.err);
  std::istringstream lines(recorded.out);
  std::string line;
  for (uint32_t frame = hop; frame <= pcm.frames; frame += hop) {
    test_require(bool(std::getline(lines, line)), "missing partial");
    test_ok(validate(line, frame, false));
  }
  test_require(bool(std::getline(lines, line)), "missing final");
  test_ok(validate(line, pcm.frames, true));
  test_require(!std::getline(lines, line), "extra events after final");
  auto live = run(command("-"), [&](int fd, const std::string& path) -> Status {
    const auto limit = Clock::now() + std::chrono::seconds(30);
    ZERO_CHECK(send_pcm(fd, pcm.bytes.first(hop * 2), limit));
    for (;;) {
      std::ifstream in(path);
      if (std::getline(in, line) && !in.eof()) break;
      if (Clock::now() >= limit) return failure("first event must be flushed before EOF");
      std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    ZERO_CHECK(validate(line, hop, false));
    return send_pcm(fd, pcm.bytes.subspan(hop * 2), Clock::now() + std::chrono::seconds(120));
  });
  test_require(!live.code && live.out == recorded.out, "stdin and file stream differ");
  auto bad = run(command("-"), [&](int fd, const auto&) -> Status {
    return send_pcm(fd, pcm.bytes.first(403), Clock::now() + std::chrono::seconds(30));
  });
  test_require(bad.code && bad.out.empty() && bad.err.contains("incomplete"), "reject trailing partial sample");
}
