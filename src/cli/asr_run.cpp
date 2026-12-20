#include "cli/asr.hpp"
#include "audio/wav_file.hpp"
#include "qwen-asr/transcriber.hpp"

#include <algorithm>
#include <iostream>
#include <vector>

namespace zero::cli {
Result<int> run_asr(std::span<const std::string_view> args) {
  if (std::ranges::any_of(args, [](auto arg) { return arg == "--help" || arg == "-h"; })) {
    std::cout << asr_help();
    if (!std::cout) return failure("cannot write ASR help", ErrorCode::io);
    return 0;
  }
  ZERO_ASSIGN(options, parse_asr(args));
  ZERO_ASSIGN(wav, audio::WavFile::open(options.audio));
  const auto pcm=wav.pcm();
  if (pcm.sample_rate != 16000)
    return failure("ASR currently requires a 16000 Hz WAV file", ErrorCode::unsupported);
  ZERO_ASSIGN(transcriber, asr::Transcriber::load(options.model));
  ZERO_ASSIGN(result, transcriber.transcribe(pcm, options.language, options.context, options.max_tokens));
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
