#include "audio/wav_file.hpp"
#include "core/file_read.hpp"
#include "qwen-asr/chunks.hpp"
#include "ze/buffer.hpp"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <memory>
#include <sys/resource.h>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 4) return failure("usage: asr_recording_io WAV CHUNK_SECONDS view|discard|pread");
  ZERO_ASSIGN(seconds, parse_number<uint32_t>(argv[2], "CHUNK_SECONDS"));
  const std::string_view mode = argv[3];
  if (!seconds || seconds > 1200 || (mode != "view" && mode != "discard" && mode != "pread"))
    return failure("expected 1 to 1200 seconds and view, discard or pread");
  ZERO_ASSIGN(file, audio::WavFile::open(argv[1]));
  const auto pcm = file.pcm();
  // Compare identical source ranges, including silent samples. Exclude boundary planning and model work.
  const size_t target = size_t(seconds) * 16000;
  ZERO_ASSIGN(chunks, asr::audio_chunks(pcm, {target, std::min<size_t>(80000, target / 4), 1600, 8000}));
  const size_t bytes = std::ranges::max(chunks, {}, &asr::AudioChunk::frames).frames * pcm.stride;
  ZERO_CHECK(file.discard(0, pcm.frames));
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(device, ZeBuffer::create(*ctx, bytes, ZeMemory::device_unfilled));
  const auto close_file = [](FILE* stream) { std::fclose(stream); };
  std::unique_ptr<FILE, decltype(close_file)> input;
  std::vector<uint8_t> staging;
  if (mode == "pread") {
    input.reset(std::fopen(argv[1], "rb"));
    if (!input) return failure("cannot reopen input WAV", ErrorCode::io);
    staging.resize(bytes);
  }
  std::vector<double> samples;
  for (int pass = 0; pass <= 15; ++pass) {
    const auto start = Clock::now();
    for (auto chunk : chunks) {
      const auto offset = chunk.offset * pcm.stride;
      auto source = pcm.bytes.subspan(offset, chunk.frames * pcm.stride);
      if (input) {
        auto dst = std::span(staging).first(source.size());
        ZERO_CHECK(pread_exact(fileno(input.get()), file.pcm_offset() + offset, dst));
        source = dst;
      }
      ZERO_CHECK(ctx->copy(device.mapped(), source.data(), source.size()));
      if (mode == "discard") ZERO_CHECK(file.discard(chunk.offset, chunk.offset + chunk.frames));
    }
    if (pass) samples.push_back(std::chrono::duration<double, std::milli>(Clock::now() - start).count());
  }
  struct rusage usage{};
  if (getrusage(RUSAGE_SELF, &usage)) return failure("cannot read peak RSS", ErrorCode::io);
  std::ranges::sort(samples);
  std::printf("{\"mode\":\"%s\",\"chunks\":%zu,\"pcm_bytes\":%zu,\"device_bytes\":%zu,\"staging_bytes\":%zu,"
              "\"peak_rss_kib\":%ld,\"samples\":%zu,\"min_ms\":%.4f,\"median_ms\":%.4f,\"max_ms\":%.4f}\n",
              argv[3], chunks.size(), pcm.bytes.size(), bytes, staging.size(), usage.ru_maxrss,
              samples.size(), samples.front(), samples[samples.size()/2], samples.back());
  return {};
}
} // namespace
int main(int argc, char** argv) {
  auto status = run(argc, argv);
  if (!status) std::fprintf(stderr, "%s\n", status.error().message.c_str());
  return status ? 0 : 1;
}
