#include "qwen-asr/transcriber.hpp"
#include "qwen-asr/audio_encoder.hpp"
#include "qwen-asr/chunks.hpp"
#include "qwen-asr/decoder.hpp"
#include "qwen-asr/decoder_queue.hpp"
#include "qwen-asr/output.hpp"
#include "qwen-asr/stream_frontend.hpp"
#include "qwen-asr/tokenizer.hpp"
#include "core/file_read.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <chrono>
#include <fstream>

namespace zero::asr {
namespace {
using Clock = std::chrono::steady_clock;
struct ChunkSource {
  std::span<const AudioChunk> planned{};
  const audio::WavFile* file = nullptr;
  uint32_t seconds = 1200;
  std::stop_token stop{};
  const Transcriber::ChunkObserver* observe = nullptr;
  size_t offset = 0;

  bool more() const { return file ? offset < file->pcm().frames : !planned.empty(); }
  [[nodiscard]] Result<RecordingChunk> next() {
    if (file) return recording_chunk(file->pcm(), offset, seconds, stop);
    auto chunk = planned.front();
    planned = planned.subspan(1);
    return RecordingChunk{chunk, chunk.offset + chunk.frames};
  }
  [[nodiscard]] Status consumed(size_t end) {
    if (file && (offset || end < file->pcm().frames)) ZERO_CHECK(file->discard(offset, end));
    offset = end;
    return {};
  }
};
Result<Tokenizer> read_model(const std::string& root) {
  const auto read = [&](const char* name) {
    std::ifstream in(root + "/" + name);
    return read_text(in, root + "/" + name);
  };
  ZERO_ASSIGN(config, read("config.json"));
  ZERO_ASSIGN(generation, read("generation_config.json"));
  ZERO_ASSIGN(processor, read("preprocessor_config.json"));
  ZERO_CHECK(validate_config(config, generation, processor));
  ZERO_ASSIGN(vocab, read("vocab.json"));
  ZERO_ASSIGN(merges, read("merges.txt"));
  ZERO_ASSIGN(tokenizer, read("tokenizer_config.json"));
  return load_tokenizer(vocab, merges, tokenizer);
}
} // namespace

struct Transcriber::Impl {
  struct StreamCache {
    DecoderState::Storage storage;
    WindowHistory windows;
  };

  std::unique_ptr<ZeContext> ctx;
  Tokenizer tokenizer;
  AudioEncoder encoder;
  Decoder decoder;
  DecoderQueue queue{};

  [[nodiscard]] Status encode_pcm(const audio::Pcm16View& pcm, AudioChunk c, const ZeBuffer& dst) {
    auto part = pcm;
    part.frames = uint32_t(c.frames + c.padding);
    part.bytes = pcm.bytes.subspan(c.offset * pcm.stride, c.frames * pcm.stride);
    if (!c.padding) return encoder.encode(part, dst);
    std::vector<uint8_t> padded(part.bytes.begin(), part.bytes.end());
    padded.resize(size_t(part.frames) * pcm.stride);
    part.bytes = padded;
    return encoder.encode(part, dst);
  }

  [[nodiscard]] Result<Transcription> run(ChunkSource source, std::string_view language,
                                          std::string_view context, uint32_t budget, const auto& cancelled,
                                          const auto& encode, Clock::time_point start,
                                          std::string* history = nullptr, bool tail = false,
                                          StreamCache* cache = nullptr) {
    Transcription out{};
    const auto admission = Clock::now();
    DecoderQueue::Session session(queue);
    out.queue_ms = std::chrono::duration<double, std::milli>(Clock::now() - admission).count();
    std::string previous;
    while (source.more()) {
      if (cancelled()) return failure("ASR transcription cancelled");
      ZERO_ASSIGN(piece, source.next());
      const auto chunk = piece.audio;
      ZERO_ASSIGN(rows, audio_encoder_rows(chunk.frames + chunk.padding));
      ZERO_ASSIGN(prompt, prepare_prompt(tokenizer, context, language, rows, budget));
      std::string prefix;
      if (history && !history->empty()) {
        ZERO_ASSIGN(retained, stream_prefix(tokenizer, *history, tail));
        prefix = std::move(retained);
        ZERO_ASSIGN(ids, encode_text(tokenizer, prefix));
        if (ids.size() > 65536 - budget - prompt.ids.size())
          return failure("ASR streaming prefix exceeds context");
        prompt.ids.insert(prompt.ids.end(), ids.begin(), ids.end());
      }
      ZERO_ASSIGN(state, DecoderState::create(*ctx, prompt, rows, budget, 65536, DecoderMode::tiled,
                                              cache ? &cache->storage : nullptr));
      if (cache && !state.restored()) cache->windows = {};
      ZERO_ASSIGN(audio, state.audio_view());
      ZERO_CHECK(encode(chunk, audio));
      ZERO_CHECK(source.consumed(piece.end));
      if (cache) {
        if (cancelled()) return failure("ASR transcription cancelled");
        ZERO_CHECK(state.prepare_kv(*ctx, cache->windows.reused));
        out.reused_rows = cache->windows.reused;
      }
      out.peak_kv_bytes = std::max(out.peak_kv_bytes, state.kv_bytes());
      // Bound the command lists (including timestamp events) on long prompts.
      const auto limit = 4 * state.tile_rows();
      for (uint32_t first = state.resume_position(); first < state.prompt_rows(); first += limit) {
        if (cancelled()) return failure("ASR transcription cancelled");
        ZERO_ASSIGN(batch, ZeBatch::create(*ctx, 4 * Decoder::next_dispatches));
        ZERO_CHECK(decoder.record_range(batch, state, first, std::min(limit, state.prompt_rows() - first)));
        ZERO_CHECK(batch.prepare());
        ZERO_CHECK(batch.run());
      }
      std::vector<int32_t> text;
      for (uint32_t i = 0; i < budget; ++i) {
        if (cancelled()) return failure("ASR transcription cancelled");
        if (i) {
          ZERO_ASSIGN(paired, session.advance(*ctx, decoder, state, i));
          out.paired_steps += paired;
        }
        if (cancelled()) return failure("ASR transcription cancelled");
        ZERO_ASSIGN(token, state.token(*ctx, i));
        if (out.ids.empty())
          out.first_ms = std::chrono::duration<double, std::milli>(Clock::now() - start).count();
        out.ids.push_back(token);
        if (token == 151643 || token == 151645) break;
        if (!tokenizer.is_special(int32_t(token))) text.push_back(int32_t(token));
        if (i + 1 == budget) out.exhausted = true;
      }
      if (cache) {
        out.retained_kv_bytes = state.kv_bytes();
        state.release_kv(cache->storage);
      }
      ZERO_ASSIGN(raw, tokenizer.decode(text));
      if (history) {
        prefix += raw;
        *history = std::move(prefix);
      }
      auto part = parse_output(history ? *history : raw, prompt.language);
      if (source.observe && *source.observe) (*source.observe)(piece, part.text);
      if (source.seconds == 1200) out.text += part.text;
      else append_segment(out.text, part.text, previous, part.language);
      if (!part.language.empty() && part.language != previous) {
        if (!out.language.empty()) out.language += ',';
        out.language += part.language;
        previous = std::move(part.language);
      }
    }
    out.decode_ms = std::chrono::duration<double, std::milli>(Clock::now() - start).count() - out.first_ms;
    return out;
  }
};

Transcriber::Transcriber(std::unique_ptr<Impl> impl) : impl_(std::move(impl)) {
}
Transcriber::Transcriber(Transcriber&&) noexcept = default;
Transcriber::~Transcriber() = default;
Result<Transcriber> Transcriber::load(const std::string& root) {
  ZERO_ASSIGN(tokenizer, read_model(root));
  ZERO_ASSIGN(file, SafeTensorsFile::open(root + "/model.safetensors"));
  ZERO_CHECK(validate_weights(file));
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  const auto dir = ze_kernel_directory();
  ZERO_ASSIGN(encoder, AudioEncoder::load(*ctx, dir, file));
  ZERO_ASSIGN(decoder, Decoder::load(*ctx, dir, file, true));
  return Transcriber(
      std::make_unique<Impl>(std::move(ctx), std::move(tokenizer), std::move(encoder), std::move(decoder)));
}

Result<Transcription> Transcriber::transcribe(const audio::Pcm16View& pcm, std::string_view language,
                                              std::string_view context, uint32_t budget, std::stop_token stop,
                                              const std::function<bool()>& disconnected) {
  if (!impl_ || stop.stop_requested()) return failure("ASR unavailable or cancelled");
  auto start = Clock::now();
  ZERO_ASSIGN(chunks, inference_chunks(pcm, stop));
  return impl_->run(
      {chunks}, language, context, budget, [&] { return stop.stop_requested() || (disconnected && disconnected()); },
      [&](AudioChunk c, const ZeBuffer& dst) { return impl_->encode_pcm(pcm, c, dst); },
      start);
}

Result<Transcription> Transcriber::transcribe_file(const audio::WavFile& file, std::string_view language,
    std::string_view context, uint32_t budget, uint32_t seconds, std::stop_token stop, const ChunkObserver& observe) {
  if (!impl_ || stop.stop_requested()) return failure("ASR unavailable or cancelled");
  const auto start = Clock::now();
  const auto pcm = file.pcm();
  if (!pcm.frames) return failure("empty ASR recording");
  return impl_->run({.file = &file, .seconds = seconds, .stop = stop, .observe = &observe},
                    language, context, budget, [&] { return stop.stop_requested(); },
                    [&](AudioChunk c, const ZeBuffer& dst) { return impl_->encode_pcm(pcm, c, dst); }, start);
}

Result<Transcription> Transcriber::transcribe(std::span<const float> mono, std::string_view language,
                                              std::string_view context, uint32_t budget, std::stop_token stop) {
  if (!impl_ || stop.stop_requested()) return failure("ASR unavailable or cancelled");
  auto start = Clock::now();
  ZERO_ASSIGN(chunks, inference_chunks(mono, stop));
  return impl_->run(
      {chunks}, language, context, budget, [&] { return stop.stop_requested(); },
      [&](AudioChunk c, const ZeBuffer& dst) {
        auto part = mono.subspan(c.offset, c.frames);
        if (!c.padding) return impl_->encoder.encode(part, dst);
        std::vector<float> padded(part.begin(), part.end());
        padded.resize(c.frames + c.padding);
        return impl_->encoder.encode(padded, dst);
      },
      start);
}

Result<Stream> Transcriber::stream(uint32_t channels, std::string language, std::string context, uint32_t budget,
                                   uint32_t capacity, StreamMode mode, StreamPolicy policy) {
  if (!impl_ || !budget) return failure("invalid streaming transcriber or output budget");
  ZERO_CHECK(prepare_prompt(impl_->tokenizer, context, language, 1, budget));
  struct Session {
    std::shared_ptr<Impl> owner;
    Impl::StreamCache cache;
    StreamFrontend frontend;
  };
  auto session = std::make_shared<Session>();
  session->owner = impl_;
  return Stream::create(
      channels,
      [session, language = std::move(language), context = std::move(context), budget,
       mode](const audio::Pcm16View& pcm, std::string& history, bool tail, std::stop_token stop)
          -> Result<Transcription> {
        // The stream only appends PCM. Context, language and all tokens preceding the audio are fixed.
        const auto& model = session->owner;
        auto* cache = mode == StreamMode::reuse && pcm.frames > 128000 ? &session->cache : nullptr;
        auto* frontend = mode == StreamMode::reuse ? &session->frontend : nullptr;
        Transcription stats{};
        const AudioChunk chunk{0, pcm.frames, 0};
        ZERO_ASSIGN(result, model->run(
            {std::span(&chunk, 1)}, language, context, budget, [&] { return stop.stop_requested(); },
            [&](AudioChunk, const ZeBuffer& dst) {
              return model->encoder.encode(pcm, dst, cache ? &cache->windows : nullptr, frontend, &stats);
            },
            Clock::now(), &history, tail, cache));
        result.frontend_upload_bytes = stats.frontend_upload_bytes;
        result.frontend_retained_bytes = stats.frontend_retained_bytes;
        result.frontend_stft_frames = stats.frontend_stft_frames;
        result.frontend_ms = stats.frontend_ms;
        return result;
      },
      capacity, policy, [session] { session->cache = {}; session->frontend = {}; });
}
} // namespace zero::asr
