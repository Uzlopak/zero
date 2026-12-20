#include "qwen-asr/stream.hpp"
#include "qwen-asr/tokenizer.hpp"
#include "core/test_support.hpp"
#include "text/tokenizer_fixture.hpp"
#include <algorithm>
using namespace zero;
using namespace zero::asr;

namespace {
void interleaved_streams() {
  constexpr size_t block = Stream::interval * 2;
  std::vector<uint8_t> a(3 * block + 402, 0x11), b(3 * block, 0x22);
  std::fill(a.end() - 402, a.end(), 0x33);
  struct State {
    std::vector<std::string> histories, emitted;
    std::vector<uint32_t> frames;
  } left, right;
  auto replay = [](State& state, const std::vector<uint8_t>& expected, const char* label) -> Stream::Replay {
    return [&state, &expected, label](const audio::Pcm16View& pcm, std::string& history, bool tail,
                                      std::stop_token) -> Result<Transcription> {
      test_require(pcm.channels == 1 && pcm.stride == 2 && pcm.sample_rate == 16000 &&
                       pcm.bytes.size() == size_t(pcm.frames) * 2 && pcm.bytes.size() <= expected.size(),
                   "isolated PCM view shape");
      test_require(std::equal(pcm.bytes.begin(), pcm.bytes.end(), expected.begin()), "isolated PCM history");
      test_require(tail == (pcm.bytes.size() == expected.size() && expected.size() % block != 0),
                   "isolated tail flag");
      state.histories.push_back(history);
      state.frames.push_back(pcm.frames);
      history = std::string(label) + std::to_string(state.frames.size());
      Transcription value{};
      value.text = history;
      return value;
    };
  };
  auto first = test_value(Stream::create(1, replay(left, a, "A"), 100000));
  auto second = test_value(Stream::create(1, replay(right, b, "B"), 100000));
  auto emit = [](State& state) -> Stream::Sink {
    return [&state](const StreamUpdate& update) -> Status {
      test_require(!update.final, "interleaved update is partial");
      state.emitted.push_back(update.result.text);
      return {};
    };
  };
  auto emit_a = emit(left), emit_b = emit(right);
  for (size_t i = 0; i < 3; ++i) {
    test_ok(first.push(std::span(a).subspan(i * block, block), emit_a));
    test_ok(second.push(std::span(b).subspan(i * block, block), emit_b));
  }
  auto exact = test_value(second.finish());
  test_require(exact.final && exact.frames == 3 * Stream::interval && exact.result.text == "B3" &&
                   second.retained_pcm_bytes() == 0,
               "exact boundary finishes without another replay");
  test_require(!second.finish() && !second.push(b, emit_b), "exact stream closes");
  test_ok(first.push(std::span(a).last(402), emit_a));
  auto tail = test_value(first.finish());
  test_require(tail.final && tail.frames == 3 * Stream::interval + 201 && tail.result.text == "A4" &&
                   first.retained_pcm_bytes() == 0,
               "final tail replay and cleanup");
  test_require(!first.finish() && !first.push(a, emit_a), "tail stream closes");
  test_require(left.frames == std::vector<uint32_t>{32000, 64000, 96000, 96201} &&
                   right.frames == std::vector<uint32_t>{32000, 64000, 96000},
               "per-stream replay boundaries");
  test_require(left.histories == std::vector<std::string>{"", "", "A2", "A3"} &&
                   right.histories == std::vector<std::string>{"", "", "B2"},
               "interleaved history isolation");
  test_require(left.emitted == std::vector<std::string>{"A1", "A2", "A3"} &&
                   right.emitted == std::vector<std::string>{"B1", "B2", "B3"},
               "independent emissions");
}
void cancellation_and_failures() {
  constexpr size_t block = Stream::interval * 2;
  std::vector<uint8_t> bytes(2 * block, 1);
  std::stop_source stop;
  int replayed = 0, emitted = 0;
  auto resource = std::make_shared<int>(7);
  std::weak_ptr<int> weak = resource;
  auto stream = test_value(Stream::create(
      1,
      [&, resource = std::move(resource)](const auto&, std::string& history, bool,
                                          std::stop_token token) -> Result<Transcription> {
        test_require(token.stop_possible() && !token.stop_requested(), "callback receives live stop token");
        ++replayed;
        history = "not emitted";
        stop.request_stop();
        Transcription out{};
        out.text = history;
        return out;
      },
      64000));
  auto emit = [&](const StreamUpdate&) -> Status {
    ++emitted;
    return {};
  };
  test_require(!stream.push(bytes, emit, stop.get_token()) && replayed == 1 && emitted == 0,
               "stop requested during replay prevents emission");
  test_require(stream.retained_pcm_bytes() == 0 && weak.expired(), "cancel releases PCM and replay resources");
  test_require(!stream.finish() && !stream.push(bytes, emit) && replayed == 1, "cancelled stream remains closed");

  std::stop_source tail_stop;
  int tail_calls = 0;
  auto tail = test_value(Stream::create(
      1,
      [&](const auto&, std::string&, bool is_tail, std::stop_token token) -> Result<Transcription> {
        test_require(is_tail && !token.stop_requested(), "tail callback starts before stop");
        ++tail_calls;
        tail_stop.request_stop();
        return Transcription{};
      },
      32000));
  test_ok(tail.push(std::span(bytes).first(402), emit));
  test_require(!tail.finish(tail_stop.get_token()) && tail_calls == 1 && tail.retained_pcm_bytes() == 0,
               "stop requested during final replay fails and releases");
  test_require(!tail.finish() && !tail.push(bytes, emit), "cancelled final stream closes");

  int calls = 0;
  emitted = 0;
  auto owned = std::make_shared<int>(9);
  std::weak_ptr<int> observed = owned;
  auto failed = test_value(Stream::create(
      1,
      [&, owned = std::move(owned)](const auto&, std::string& history, bool,
                                    std::stop_token) -> Result<Transcription> {
        ++calls;
        history = "partial history";
        if (calls == 2) return failure("replay failure", ErrorCode::io);
        Transcription out{};
        out.text = "first";
        return out;
      },
      64000));
  auto status = failed.push(bytes, emit);
  test_require(!status && status.error().code == ErrorCode::io && status.error().message == "replay failure" &&
                   calls == 2 && emitted == 1,
               "replay error propagated after earlier emission");
  test_require(failed.retained_pcm_bytes() == 0 && observed.expired(), "failed replay releases resources");
  test_require(!failed.finish() && !failed.push(bytes, emit) && calls == 2 && emitted == 1,
               "failed replay closes stream");

  auto final_failure = test_value(Stream::create(
      1,
      [](const auto&, std::string&, bool is_tail, std::stop_token) -> Result<Transcription> {
        test_require(is_tail, "failing final replay marked tail");
        return failure("tail failure", ErrorCode::io);
      },
      32000));
  test_ok(final_failure.push(std::span(bytes).first(402), emit));
  auto final = final_failure.finish();
  test_require(!final && final.error().code == ErrorCode::io && final.error().message == "tail failure" &&
                   final_failure.retained_pcm_bytes() == 0,
               "final replay failure propagated and releases PCM");
  test_require(!final_failure.finish() && !final_failure.push(bytes, emit), "final replay failure closes stream");
}
} // namespace

int main() {
  interleaved_streams();
  cancellation_and_failures();
  Tokenizer::ByteBpe minimal;
  for (auto piece : fixture::byte_vocabulary()) minimal.tokens.emplace_back(piece);
  auto tokenizer = test_value(Tokenizer::create_qwen2(std::move(minimal)));
  auto prefix = [&](std::string_view text, bool tail = false) {
    return test_value(stream_prefix(tokenizer, text, tail));
  };
  test_require(prefix("abcdefghi") == "abcd" && prefix("abc").empty(), "five token rollback");
  test_require(prefix("abc", true) == "a" && prefix("", true).empty(), "reference tail minimum");
  test_require(prefix("a你1234") == "a" && prefix("a你12345") == "a你", "rollback at a UTF-8 boundary");
  std::vector<uint8_t> data(3 * 64000 + 2, 0);
  data.back() = 127;
  std::vector<std::string> prefixes;
  std::vector<size_t> frames;
  auto replay = [&](const audio::Pcm16View& pcm, std::string& raw, bool tail,
                    std::stop_token) -> Result<Transcription> {
    prefixes.push_back(raw);
    frames.push_back(pcm.frames);
    test_require(pcm.bytes.size() == pcm.frames * pcm.stride && pcm.sample_rate == 16000, "PCM view");
    test_require(tail == (pcm.bytes.back() == 127), "late impulse appears only at flush");
    raw = "raw" + std::to_string(frames.size());
    Transcription out{};
    out.text = raw;
    return out;
  };
  const auto emit = [](const StreamUpdate& update) -> Status {
    test_require(!update.final && update.frames % 32000 == 0, "partial update");
    return {};
  };
  test_require(!Stream::create(0, replay) && !Stream::create(3, replay) && !Stream::create(1, {}), "bad setup");
  auto stream = test_value(Stream::create(1, replay));
  for (size_t p = 0; p < data.size(); p += 3333)
    test_ok(stream.push(std::span(data).subspan(p, std::min(size_t(3333), data.size() - p)), emit));
  auto last = test_value(stream.finish());
  test_require(last.final && last.frames == 96001 && last.result.text == "raw4", "final partial hop");
  test_require(frames == std::vector<size_t>{32000, 64000, 96000, 96001}, "replay includes all audio");
  test_require(prefixes == std::vector<std::string>{"", "", "raw2", "raw3"}, "first two updates unfixed");
  test_require(!stream.finish() && !stream.push(data, emit), "closed stream");
  auto stereo = test_value(Stream::create(2, replay));
  test_ok(stereo.push(std::span(data).first(128000), emit));
  test_require(test_value(stereo.finish()).result.text == "raw5" && frames.size() == 5, "exact end avoids replay");
  auto truncated = test_value(
      Stream::create(1, [](const auto&, std::string& raw, bool, std::stop_token) -> Result<Transcription> {
        Transcription out{};
        out.text = raw = "hi\xe4\xbd";
        out.exhausted = true;
        out.retained_kv_bytes = 4096;
        return out;
      }));
  test_ok(truncated.push(std::span(data).first(64000), [](const StreamUpdate& update) -> Status {
    test_require(update.result.text == "hi", "drop partial UTF-8 token at budget");
    return {};
  }));
  test_require(!test_value(truncated.finish()).result.retained_kv_bytes, "closed stream releases cache");
  auto partial = test_value(Stream::create(1, replay));
  test_ok(partial.push(std::span(data).first(403), emit));
  test_require(!partial.finish(), "partial frame");
  auto empty = test_value(Stream::create(1, replay));
  test_require(!empty.finish(), "empty input");
  auto refused = test_value(Stream::create(1, replay));
  test_require(!refused.push(data, [](const auto&) -> Status { return failure("closed sink"); }) &&
                   !refused.finish() && !refused.retained_pcm_bytes(),
               "sink failure stops stream");
  std::stop_source stop;
  stop.request_stop();
  auto cancelled = test_value(Stream::create(1, replay));
  test_require(!cancelled.push(data, emit, stop.get_token()), "cancel before replay");
  auto limit = test_value(Stream::create(1, replay, 32000));
  test_require(!limit.push(data, emit), "reject excess bytes before submission");
  test_require(!Stream::create(1, replay, 0) && !Stream::create(1, replay, 19200001), "capacity");
}
