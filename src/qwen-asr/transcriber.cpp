#include "qwen-asr/transcriber.hpp"
#include "qwen-asr/audio_encoder.hpp"
#include "qwen-asr/chunks.hpp"
#include "qwen-asr/decoder.hpp"
#include "qwen-asr/output.hpp"
#include "qwen-asr/tokenizer.hpp"
#include "core/file_read.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <chrono>
#include <fstream>

namespace zero::asr {
namespace {
using Clock = std::chrono::steady_clock;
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
  std::unique_ptr<ZeContext> ctx;
  Tokenizer tokenizer;
  AudioEncoder encoder;
  Decoder decoder;

  [[nodiscard]] Result<Transcription> run(const std::vector<AudioChunk>& chunks, std::string_view language,
                                          std::string_view context, uint32_t budget, const auto& cancelled,
                                          const auto& encode, Clock::time_point start) {
    Transcription out{};
    std::string previous;
    for (const auto chunk : chunks) {
      if (cancelled()) return failure("ASR transcription cancelled");
      ZERO_ASSIGN(rows, audio_encoder_rows(chunk.frames + chunk.padding));
      ZERO_ASSIGN(prompt, prepare_prompt(tokenizer, context, language, rows, budget));
      ZERO_ASSIGN(state, DecoderState::create(*ctx, prompt, rows, budget, 65536, DecoderMode::tiled));
      ZERO_ASSIGN(audio, state.audio_view());
      ZERO_CHECK(encode(chunk, audio));
      // Bound the command lists (including timestamp events) on long prompts.
      const auto limit = 4 * state.tile_rows();
      for (uint32_t first = 0; first < state.prompt_rows(); first += limit) {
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
          ZERO_ASSIGN(batch, ZeBatch::create(*ctx, Decoder::next_dispatches));
          ZERO_CHECK(decoder.record_next(batch, state, i));
          ZERO_CHECK(batch.prepare());
          ZERO_CHECK(batch.run());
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
      ZERO_ASSIGN(raw, tokenizer.decode(text));
      auto part = parse_output(raw, prompt.language);
      if (!part.language.empty() && part.language != previous) {
        if (!out.language.empty()) out.language += ',';
        out.language += part.language;
        previous = std::move(part.language);
      }
      out.text += part.text;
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
      chunks, language, context, budget, [&] { return stop.stop_requested() || (disconnected && disconnected()); },
      [&](AudioChunk c, const ZeBuffer& dst) {
        audio::Pcm16View part = pcm;
        part.frames = uint32_t(c.frames + c.padding);
        part.bytes = pcm.bytes.subspan(c.offset * pcm.stride, c.frames * pcm.stride);
        std::vector<uint8_t> padded;
        if (c.padding) {
          padded.assign(part.bytes.begin(), part.bytes.end());
          padded.resize(size_t(part.frames) * pcm.stride);
          part.bytes = padded;
        }
        return impl_->encoder.encode(part, dst);
      },
      start);
}

Result<Transcription> Transcriber::transcribe(std::span<const float> mono, std::string_view language,
                                              std::string_view context, uint32_t budget, std::stop_token stop) {
  if (!impl_ || stop.stop_requested()) return failure("ASR unavailable or cancelled");
  auto start = Clock::now();
  ZERO_ASSIGN(chunks, inference_chunks(mono, stop));
  return impl_->run(
      chunks, language, context, budget, [&] { return stop.stop_requested(); },
      [&](AudioChunk c, const ZeBuffer& dst) {
        auto part = mono.subspan(c.offset, c.frames);
        if (!c.padding) return impl_->encoder.encode(part, dst);
        std::vector<float> padded(part.begin(), part.end());
        padded.resize(c.frames + c.padding);
        return impl_->encoder.encode(padded, dst);
      },
      start);
}
} // namespace zero::asr
