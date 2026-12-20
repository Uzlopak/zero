#include "qwen-asr/stream.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <vector>

using namespace zero;
using namespace zero::asr;

namespace {
constexpr uint32_t rate = 16000, quiet_frames = rate / 10;
void exercise(uint32_t channels, size_t fragment, uint32_t quiet, uint32_t length, uint32_t cut) {
  const size_t stride = channels * 2;
  const uint32_t frames = cut + 4 * rate + 239;
  std::vector<uint8_t> data(frames * stride, 0);
  // Only the last channel carries signal. Quiet frames still contain background noise.
  for (size_t i = 0; i < frames; ++i) {
    const bool low = i >= quiet && i < quiet + length;
    data[(i + 1) * stride - 1] = low ? 1 : 50;
  }
  size_t resets = 0, calls = 0, events = 0;
  auto stream = test_value(Stream::create(channels,
      [&](const audio::Pcm16View& pcm, std::string& history, bool, std::stop_token) -> Result<Transcription> {
        const size_t first = resets ? cut : 0;
        test_require(pcm.frames <= 35 * rate && pcm.frames >= 201 &&
                         std::ranges::equal(pcm.bytes, std::span(data).subspan(first * stride, pcm.frames * stride)),
                     "exact source PCM within the active window");
        test_require(history.empty() == (calls < 2), "restart rollback history");
        ++calls;
        history = "hypothesis";
        Transcription result{};
        result.text = resets ? "second" : (pcm.frames == cut ? "first" : "draft");
        result.language = "English";
        result.exhausted = !resets && pcm.frames == cut;
        result.retained_kv_bytes = 16;
        return result;
      }, frames, StreamPolicy::pauses, [&] { ++resets; calls = 0; }));
  for (size_t i = 0; i < data.size(); i += fragment) {
    test_ok(stream.push(std::span(data).subspan(i, std::min(fragment, data.size() - i)),
        [&](const StreamUpdate& update) -> Status {
          test_require(update.frames == ++events * Stream::interval && !update.final, "global partial schedule");
          test_require(stream.retained_pcm_bytes() == (update.frames - (resets ? cut : 0)) * stride,
                       "only uncommitted PCM remains");
          if (update.frames >= cut)
            test_require(update.committed_frames == cut && update.result.text.starts_with("first") &&
                             update.result.exhausted, "immutable completed transcript and sticky exhaustion");
          return {};
        }));
  }
  auto final = test_value(stream.finish());
  test_require(resets == 1 && final.frames == frames && final.final && final.committed_frames == cut &&
                   final.result.language == "English" && final.result.text == "first second" &&
                   final.result.exhausted && !stream.retained_pcm_bytes(), "joined final result");
}
void boundary() {
  std::vector<uint8_t> bytes(2 * 35 * rate + 2, 1);
  for (size_t extra : {0u, 2u}) {
    unsigned resets = 0;
    auto stream = test_value(Stream::create(1,
        [&](const auto& pcm, std::string&, bool, std::stop_token) -> Result<Transcription> {
          if (resets) test_require(pcm.frames >= 201 && pcm.bytes[0] == 1 && pcm.bytes[2] == 0, "tiny EOF tail");
          Transcription r{};
          r.text = resets ? "B" : "A";
          r.language = resets ? "Chinese" : "English";
          return r;
        }, Stream::maximum, StreamPolicy::pauses, [&] { ++resets; }));
    test_ok(stream.push(std::span(bytes).first(2 * 35 * rate + extra), [](const auto&) -> Status { return {}; }));
    auto last = test_value(stream.finish());
    test_require(resets == 1 && last.frames == 35 * rate + extra / 2 &&
                     last.result.text == (extra ? "AB" : "A") &&
                     last.result.language == (extra ? "English,Chinese" : "English"), "EOF on or after reset");
  }
}
void sustained() {
  std::vector<uint8_t> block(Stream::interval * 2, 1);
  uint32_t resets = 0, events = 0;
  auto stream = test_value(Stream::create(1,
      [&](const auto& pcm, std::string&, bool, std::stop_token) -> Result<Transcription> {
        test_require(pcm.frames <= 35 * rate, "bounded PCM input");
        Transcription r{};
        r.language = resets == 1 ? "Chinese" : "English";
        r.text = resets == 1 ? "二" : "one";
        return r;
      }, Stream::maximum, StreamPolicy::pauses, [&] { ++resets; }));
  auto check = [&](const StreamUpdate& update) -> Status {
    test_require(update.frames == ++events * Stream::interval &&
                     update.committed_frames == resets * 35 * rate &&
                     stream.retained_pcm_bytes() <= 35 * rate * 2, "bounded history on every hop");
    return {};
  };
  for (size_t i = 0; i < Stream::maximum / Stream::interval; ++i) test_ok(stream.push(block, check));
  test_require(!stream.push(block, check), "resets do not reset the total input limit");
  auto final = test_value(stream.finish());
  test_require(final.frames == Stream::maximum && resets == 34 && final.result.language == "English,Chinese,English" &&
                   final.result.text.starts_with("one二one one") && !stream.retained_pcm_bytes(),
               "twenty minutes, repeated cuts, language changes and release");
}
} // namespace
int main() {
  exercise(1, 3333, 26 * rate, quiet_frames, 26 * rate + quiet_frames);
  exercise(2, 1 << 24, 30 * rate - quiet_frames, quiet_frames, 30 * rate);
  exercise(2, 137, 27 * rate, quiet_frames - 320, 35 * rate);
  exercise(1, 64000, 24 * rate, quiet_frames, 35 * rate);
  boundary();
  sustained();
}
