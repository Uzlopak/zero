// Standalone trace of the native 16 kHz ASR frontend.
#include "audio/wav.hpp"
#include "cli/media_trace.hpp"
#include "format/safetensors.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/decoder.hpp"
#include "qwen-asr/stem.hpp"
#include "qwen-asr/encoder.hpp"
#include "qwen-asr/feature_constants.hpp"
#include "qwen-asr/features.hpp"
#include "qwen-asr/mel_sparse.hpp"
#include "qwen-asr/pcm.hpp"
#include "runner/kernel.hpp"
#include "ze/kernels.hpp"
#include <fstream>
#include <sys/resource.h>

namespace {
using namespace zero;
using asr::EncoderStage;
struct DecoderOptions {
  bool enabled = false, copy = false, step = false, full = false;
};

template <class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx, const T& data) {
  const size_t bytes = data.size() * sizeof(*data.data());
  ZERO_ASSIGN(buffer, ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buffer.mapped(), data.data(), bytes));
  return buffer;
}

[[nodiscard]] Status trace_audio(const audio::Pcm16View& pcm, const std::string& directory,
                                 const std::string& model, uint32_t runs, std::optional<EncoderStage> stage,
                                 bool isolate, bool record_each, DecoderOptions options) {
  if (pcm.sample_rate != 16000 || pcm.frames < 201)
    return failure("ASR feature tracing needs at least 201 frames of 16 kHz mono or stereo PCM16");
  const auto dir = ze_kernel_directory();
  const uint32_t frames = pcm.frames / 160;
  ZERO_ASSIGN(rows, asr::encoder_rows(frames));
  if (!model.empty() && rows > 65536) return failure("ASR stem exceeds the encoder row limit");
  ZERO_ASSIGN(ctx, ZeContext::create(!runs));
  std::optional<asr::Stem> stem;
  std::optional<asr::Encoder> encoder;
  std::optional<asr::Decoder> decoder;
  std::optional<asr::DecoderState> state;
  ZeBuffer encoded, residual;
  if (!model.empty()) {
    ZERO_ASSIGN(file, SafeTensorsFile::open(model));
    ZERO_ASSIGN(tensors, asr::stem_tensors(file));
    ZERO_ASSIGN(front, asr::Stem::create(*ctx, dir, tensors));
    stem.emplace(std::move(front));
    ZERO_ASSIGN(out, ZeBuffer::create(*ctx, size_t(rows) * 896 * 2, ZeMemory::device_unfilled));
    encoded = std::move(out);
    if (stage) {
      const uint32_t windows = *stage == EncoderStage::tower ? asr::Encoder::production_windows_per_group : 1;
      ZERO_ASSIGN(tower, asr::Encoder::load(*ctx, dir, file, *stage, windows));
      encoder.emplace(std::move(tower));
      if (options.enabled) {
        ZERO_ASSIGN(prompt, asr::decoder_prompt(rows));
        ZERO_ASSIGN(sequence,
                    asr::DecoderState::create(*ctx, prompt, rows, 1, 65536,
                                              options.full ? asr::DecoderMode::tiled : asr::DecoderMode::block));
        state.emplace(std::move(sequence));
        ZERO_ASSIGN(layer, asr::Decoder::load(*ctx, dir, file, options.full));
        decoder.emplace(std::move(layer));
      }
      ZERO_ASSIGN(result, state && !options.copy
                              ? state->audio_view()
                              : ZeBuffer::create(*ctx, size_t(rows) * encoder->output_width() * 2,
                                                 ZeMemory::device_unfilled));
      residual = std::move(result);
    }
  }
  ZERO_ASSIGN(convert, Qwen4ZeKernel::load(*ctx, dir, "asr_pcm16_to_f32"));
  ZERO_ASSIGN(stft, Qwen4ZeKernel::load(*ctx, dir, "asr_stft_power"));
  ZERO_ASSIGN(validate, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_validate"));
  ZERO_ASSIGN(log, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_log_sparse"));
  ZERO_ASSIGN(reduce, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_max_vec4"));
  ZERO_ASSIGN(scale, Qwen4ZeKernel::load(*ctx, dir, "asr_mel_scale"));

  const auto filters = asr::mel_filters();
  ZERO_ASSIGN(sparse, asr::sparse_mel_filters(filters));
  ZERO_ASSIGN(hann, upload(*ctx, asr::hann_window()));
  ZERO_ASSIGN(dense, upload(*ctx, filters));
  ZERO_ASSIGN(twiddles, upload(*ctx, asr::feature_twiddles()));
  ZERO_ASSIGN(ranges, upload(*ctx, sparse.ranges));
  ZERO_ASSIGN(taps, upload(*ctx, sparse.taps));
  ZERO_ASSIGN(input, upload(*ctx, pcm.bytes));
  const auto floats = [&](size_t n) {
    return ZeBuffer::create(*ctx, n * sizeof(float), ZeMemory::device_unfilled);
  };
  ZERO_ASSIGN(wave, floats(pcm.frames));
  ZERO_ASSIGN(power, floats(frames * 201));
  ZERO_ASSIGN(mel, floats(frames * 128));
  ZERO_ASSIGN(maximum, floats(1));
  ZERO_ASSIGN(flags, floats(frames));
  const uint32_t extra =
      encoder ? encoder->dispatches(rows) + (decoder ? decoder->prefill_dispatches(*state) : 0) : 0;
  const auto prepare = [&](bool frontend, bool encode) -> Result<ZeBatch> {
    const uint32_t features = frontend ? 6 + (stem ? 4 * ((frames + 99) / 100) : 0) : 0;
    ZERO_ASSIGN(batch, ZeBatch::create(*ctx, features + (encode ? extra : 0)));
    if (frontend) {
      batch.set_section("asr.pcm");
      ZERO_CHECK(asr::record_pcm16(batch, convert.kernel, input, wave, pcm.frames, pcm.channels));
      ZERO_CHECK(asr::record_features(
          batch, {stft.kernel, validate.kernel, log.kernel, reduce.kernel, scale.kernel},
          {wave, hann, dense, twiddles, power, mel, maximum, ranges, taps, flags}, pcm.frames));
      if (stem) ZERO_CHECK(stem->record(batch, mel, encoded, frames));
    }
    if (encode) ZERO_CHECK(encoder->record(batch, encoded, residual, rows));
    if (encode && decoder) ZERO_CHECK(decoder->record_prefill(batch, *state, options.copy ? &residual : nullptr));
    ZERO_CHECK(batch.prepare());
    return batch;
  };
  if (isolate) {
    ZERO_ASSIGN(inputs, prepare(true, options.step));
    ZERO_CHECK(inputs.run());
  }
  if (options.step) {
    residual = {};
    encoded = {};
    encoder.reset();
    stem.reset();
  }
  const auto measured = [&]() -> Result<ZeBatch> {
    if (!options.step) return prepare(!isolate, stage.has_value());
    ZERO_ASSIGN(batch, ZeBatch::create(*ctx, asr::Decoder::step_dispatches));
    // Fixed continuation token for repeatable first-step timing.
    ZERO_CHECK(decoder->record_step(batch, *state, 9707));
    ZERO_CHECK(batch.prepare());
    return batch;
  };
  std::optional<ZeBatch> recorded;
  if (!record_each) {
    ZERO_ASSIGN(batch, measured());
    recorded.emplace(std::move(batch));
  }
  if (runs) {
    const auto run_once = [&]() -> Status {
      if (recorded) return recorded->run();
      ZERO_ASSIGN(fresh, measured());
      return fresh.run();
    };
    using Clock = std::chrono::steady_clock;
    ZERO_CHECK(run_once());
    const size_t output = state     ? (options.step ? 2048 : state->prompt_rows() * 2048)
                          : encoder ? residual.size()
                          : stem    ? encoded.size()
                                    : mel.size();
    for (uint32_t i = 0; i < runs; ++i) {
      const auto begin = Clock::now();
      ZERO_CHECK(run_once());
      const double ms = std::chrono::duration<double, std::milli>(Clock::now() - begin).count();
      rusage usage{};
      if (getrusage(RUSAGE_SELF, &usage)) return failure("cannot read peak process memory");
      std::cout
          << std::format(
                 R"({{"frames":{},"encoder_rows":{},"run":{},"ms":{:.6f},"audio_seconds_per_s":{:.4f},)"
                 R"("record_each":{},"encoder_scratch_bytes":{},"output_bytes":{},"peak_rss_kib":{},)"
                 R"("decoder_scratch_bytes":{},"kv_bytes":{},"prompt_rows":{},"audio_copy_bytes":{},"cached_step":{}}})",
                 frames, !model.empty() ? rows : 0, i, ms, options.step ? 0.0 : pcm.frames / (16.0 * ms),
                 record_each, encoder ? encoder->scratch_bytes() : 0, output, usage.ru_maxrss,
                 state ? state->scratch_bytes() : 0, state ? state->kv_bytes() : 0,
                 state ? state->prompt_rows() : 0, options.copy ? residual.size() : 0, options.step)
          << '\n';
    }
    return {};
  }
  MediaTrace trace;
  ZERO_CHECK(recorded->run(true));
  const char* endpoint = options.full                       ? " through GPU greedy selection"
                         : decoder                          ? " through first causal decoder block"
                         : stage == EncoderStage::tower     ? " through all 18 layers and output projection"
                         : stage == EncoderStage::block     ? " through encoder block 0"
                         : stage == EncoderStage::attention ? " through first attention residual"
                                                            : "";
  return trace.finish(
      "asr", frames, "frame", directory,
      std::format("16 kHz PCM16 | channels={} | {} input frames | 128 mel bins | device input to {}", pcm.channels,
                  pcm.frames, stem ? std::format("encoder rows={}{}", rows, endpoint) : "device features"));
}

[[nodiscard]] Status run(int argc, char** argv) {
  std::string path, directory, model;
  uint32_t runs = 0;
  bool trace = false, isolate = false, record_each = false;
  std::optional<EncoderStage> stage;
  DecoderOptions options;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--copy-audio") {
      options.copy = true;
      continue;
    }
    if (flag == "--first-token" || flag == "--decoder" || flag == "--decoder-only" || flag == "--cached-step") {
      if (stage) return failure("select one ASR stage");
      options.enabled = true;
      options.step = flag == "--cached-step";
      options.full = flag == "--first-token";
      isolate = flag != "--decoder" && !options.full;
      stage = EncoderStage::tower;
      continue;
    }
    if (flag == "--record-each") {
      record_each = true;
      continue;
    }
    if (flag == "--tower" || flag == "--tower-only" || flag == "--encoder" || flag == "--encoder-only" ||
        flag == "--block" || flag == "--block-only") {
      if (stage) return failure("select one encoder stage");
      stage = flag.starts_with("--tower")   ? EncoderStage::tower
              : flag.starts_with("--block") ? EncoderStage::block
                                            : EncoderStage::attention;
      isolate = flag.ends_with("-only");
      continue;
    }
    if (i + 1 >= argc || !*argv[i + 1]) return failure("missing value for " + std::string(flag));
    const std::string_view value = argv[++i];
    if (flag == "--audio")
      path = value;
    else if (flag == "--model")
      model = value;
    else if (flag == "--bench-runs") {
      ZERO_ASSIGN(n, parse_number<uint32_t>(value, flag));
      if (!n) return failure("benchmark runs must be positive");
      runs = n;
    } else if (flag == "--trace-graph")
      directory = value;
    else if (flag == "--trace" && value == "asr")
      trace = true;
    else
      return failure("invalid ASR trace option: " + std::string(flag));
  }
  if (options.copy && (!options.enabled || options.step)) return failure("--copy-audio needs decoder prefill");
  if (record_each && !runs) return failure("--record-each requires --bench-runs");
  if (stage && model.empty()) return failure("encoder stage requires --model");
  if (isolate && !runs) return failure("isolated timing requires --bench-runs");
  if (runs && (trace || !directory.empty())) return failure("benchmark timing and tracing require separate runs");
  if (path.empty())
    return failure(
        "usage: asr_trace --audio FILE.wav [--model MODEL.safetensors [--encoder | --encoder-only | --block | "
        "--block-only | --tower | --tower-only | --decoder | --first-token | --decoder-only | --cached-step]] "
        "[--copy-audio] "
        "[--trace-graph DIR | --bench-runs N [--record-each]]");
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  if (!file) return failure("cannot open WAV: " + path, ErrorCode::io);
  const auto size = file.tellg();
  if (size <= 0 || size > std::streamoff(UINT32_MAX)) return failure("invalid WAV file size");
  std::vector<uint8_t> bytes(size_t(size), 0);
  if (!file.seekg(0).read(reinterpret_cast<char*>(bytes.data()), size))
    return failure("cannot read WAV: " + path, ErrorCode::io);
  ZERO_ASSIGN(pcm, audio::parse_wav(bytes, UINT32_MAX));
  return trace_audio(pcm, directory, model, runs, stage, isolate, record_each, options);
}
} // namespace

int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "asr_trace: " << status.error().message << '\n';
  return status ? 0 : 1;
}
