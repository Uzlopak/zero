#include "core/test_support.hpp"
#include "qwen-asr/transcriber.hpp"
#include "qwen-asr/audio_encoder.hpp"
#include "qwen-asr/decoder.hpp"
#include <cstdlib>
#include <cstdio>

using namespace zero;
using namespace zero::asr;
namespace {
// Only a stream can prove append-only PCM, committed KV and immutable prompt identity.
template <class T>
concept PublicCache = requires { typename T::Storage; };
template <class T>
concept PublicResume = requires(T& state, ZeContext& ctx) { state.prepare_kv(ctx, 104); };
template <class T>
concept PublicSkip = requires(T& encoder, audio::Pcm16View pcm, ZeBuffer& output, WindowHistory& h) {
  encoder.encode(pcm, output, &h);
};
static_assert(!PublicCache<DecoderState> && !PublicResume<DecoderState> && !PublicSkip<AudioEncoder>);
void compare(Transcriber& model) {
  constexpr uint32_t step = Stream::interval;
  constexpr size_t slab_bytes = size_t(256) * 28 * 2 * 2048;
  constexpr uint32_t max_updates = 24;
  auto full = test_value(model.stream(1, "English", "", 8, max_updates * step + 1, StreamMode::replay,
                                      StreamPolicy::continuous));
  auto fast = test_value(model.stream(1, "English", "", 8, max_updates * step + 1, StreamMode::reuse,
                                      StreamPolicy::continuous));
  StreamUpdate expected{};
  auto capture = [&](const StreamUpdate& update) -> Status {
    expected = update;
    return {};
  };
  auto check = [&](const StreamUpdate& update) -> Status {
    const auto& a = expected.result;
    const auto& b = update.result;
    test_require(expected.frames == update.frames && expected.final == update.final && a.ids == b.ids &&
                     a.text == b.text && a.exhausted == b.exhausted && a.language == b.language,
                 "stream cache versus full replay");
    return {};
  };
  std::vector<uint8_t> block(step * 2, 0);
  size_t previous_kv = 0;
  bool reused_before_growth = false, grew = false, invalidated = false;
  for (uint32_t i = 1; i <= max_updates; ++i) {
    // Change the peak only after the stable prefix has crossed an observed KV allocation boundary.
    const bool change_peak = grew;
    if (change_peak) {
      block[0] = 0xff;
      block[1] = 0x7f;
    }
    test_ok(full.push(block, capture));
    test_ok(fast.push(block, [&](const StreamUpdate& update) -> Status {
      ZERO_CHECK(check(update));
      const auto bytes = update.result.retained_kv_bytes;
      if (change_peak) {
        test_require(update.result.reused_rows == 0 && bytes == previous_kv &&
                         stable_audio_rows(update.frames - step, 1.f, 1.f) > 0,
                     "changed peak invalidates a stable prefix without another KV growth");
        invalidated = true;
      } else {
        if (previous_kv && bytes > previous_kv) {
          test_require(previous_kv % slab_bytes == 0 && bytes - previous_kv == slab_bytes,
                       "observed one 256-position KV capacity growth");
          test_require(reused_before_growth && update.result.reused_rows > 0,
                       "stable prefix reuse survives KV capacity growth");
          std::fprintf(stderr, "stream KV growth: update=%u frames=%u bytes=%zu->%zu reused_rows=%u\n", i,
                       update.frames, previous_kv, bytes, update.result.reused_rows);
          grew = true;
        } else if (update.result.reused_rows) {
          reused_before_growth = true;
        }
      }
      if (bytes) previous_kv = bytes;
      return {};
    }));
    if (invalidated) break;
  }
  test_require(grew && invalidated, "observed stable-prefix growth and changed-peak invalidation");
  test_ok(full.push(std::span(block).first(2), capture));
  test_ok(fast.push(std::span(block).first(2), check));
  expected = test_value(full.finish());
  test_ok(check(test_value(fast.finish())));
}
} // namespace
int main() {
  test_require(stable_audio_rows(128000, 1.f, 1.f) == 0 && stable_audio_rows(128039, 1.f, 1.f) == 0 &&
                   stable_audio_rows(128040, 1.f, 1.f) == 104 && stable_audio_rows(256040, 1.f, 1.f) == 208 &&
                   stable_audio_rows(256040, 1.f, 2.f) == 0,
               "reflection halo, complete windows and normalization");
  if (const auto* root = std::getenv("ZERO_ASR_TEST_MODEL")) {
    auto model = test_value(Transcriber::load(root));
    compare(model);
  }
}
