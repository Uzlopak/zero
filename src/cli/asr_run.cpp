#include "cli/asr.hpp"
#include "audio/wav_file.hpp"
#include "qwen-asr/transcriber.hpp"

#include <algorithm>
#include <iostream>
#include <array>
#include <cerrno>
#include <unistd.h>

namespace zero::cli {
namespace {
Status report(const asr::StreamUpdate& update) {
  const auto& result = update.result;
  ZERO_ASSIGN(json, format_asr(result.language, result.text, result.exhausted, true));
  std::cout << "{\"frames\":" << update.frames << ",\"committed_frames\":" << update.committed_frames
            << ",\"committed_bytes\":" << update.committed_bytes
            << ",\"final\":" << (update.final ? "true" : "false") << ","
            << std::string_view(json).substr(1) << std::flush;
  if (!std::cout) return failure("cannot write ASR stream", ErrorCode::io);
  return {};
}
Result<int> stream_audio(const AsrOptions& options, const audio::Pcm16View* file) {
  if (file && (file->frames < 201 || file->frames > asr::Stream::maximum))
    return failure("ASR stream requires 201 samples to 1200 seconds of audio");
  ZERO_ASSIGN(model, asr::Transcriber::load(options.model));
  ZERO_ASSIGN(stream, model.stream(file ? file->channels : 1, options.language, options.context,
                                   options.max_tokens, file ? file->frames : asr::Stream::maximum));
  if (file) {
    ZERO_CHECK(stream.push(file->bytes, report));
  } else {
    std::array<uint8_t, 16384> bytes;
    for (;;) {
      const auto count = ::read(STDIN_FILENO, bytes.data(), bytes.size());
      if (count < 0 && errno == EINTR) continue;
      if (count < 0) return failure("cannot read ASR PCM stream", ErrorCode::io);
      if (!count) break;
      ZERO_CHECK(stream.push(std::span(bytes).first(size_t(count)), report));
    }
  }
  ZERO_ASSIGN(last, stream.finish());
  ZERO_CHECK(report(last));
  return 0;
}
} // namespace
Result<int> run_asr(std::span<const std::string_view> args) {
  if (std::ranges::any_of(args, [](auto arg) { return arg == "--help" || arg == "-h"; })) {
    std::cout << asr_help();
    if (!std::cout) return failure("cannot write ASR help", ErrorCode::io);
    return 0;
  }
  ZERO_ASSIGN(options, parse_asr(args));
  if (options.stream && options.audio == "-") return stream_audio(options, nullptr);
  ZERO_ASSIGN(wav, audio::WavFile::open(options.audio));
  const auto pcm = wav.pcm();
  if (pcm.sample_rate != 16000)
    return failure("ASR currently requires a 16000 Hz WAV file", ErrorCode::unsupported);
  if (options.stream) return stream_audio(options, &pcm);
  ZERO_ASSIGN(transcriber, asr::Transcriber::load(options.model));
  ZERO_ASSIGN(result, transcriber.transcribe_file(wav, options.language, options.context, options.max_tokens,
                                                  options.chunk_seconds));
  ZERO_ASSIGN(formatted, format_asr(result.language, result.text, result.exhausted, options.json));
  std::cout << formatted;
  if (!std::cout) return failure("cannot write ASR output", ErrorCode::io);
  if (result.exhausted && !options.json) {
    std::cerr << "warning: transcription reached the token limit and may be incomplete\n";
    if (!std::cerr) return failure("cannot write ASR warning", ErrorCode::io);
  }
  return 0;
}
} // namespace zero::cli
