#include "audio/wav_file.hpp"
#include "bench/asr_segment_sweep_align.hpp"
#include "bench/media_http.hpp"
#include "bench/media_process.hpp"
#include "core/status.hpp"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <simdjson.h>
#include <unistd.h>

namespace {
using namespace zero;
namespace fs = std::filesystem;
using Clock = std::chrono::steady_clock;
struct Options {
  std::string zero = "build/zero", bench, lock, model, audio, reference, language;
  uint64_t repeat = 1, runs = 1, tokens = 1024;
  std::vector<double> seconds;
};
struct Temp {
  std::string path;
  ~Temp() {
    if (!path.empty()) {
      std::error_code ec;
      fs::remove_all(path, ec);
    }
  }
};
struct Text {
  std::string text, language, extra;
  bool exhausted = false;
  double wall = 0;
};
struct Sample {
  Text text;
  double startup = 0, wall = 0;
};
struct Measurement {
  std::vector<Sample> samples;
  bool stable = true;
  double process = 0;
};
struct Cut {
  uint64_t start, end;
  Measurement measurement;
};
void u16(std::ostream &f, uint16_t n) {
  f.put(char(n));
  f.put(char(n >> 8));
}
void u32(std::ostream &f, uint32_t n) {
  u16(f, uint16_t(n));
  u16(f, uint16_t(n >> 16));
}
[[nodiscard]] Status wav(const std::string &path, audio::Pcm16View src, uint64_t begin, uint64_t end) {
  const uint64_t size = (end - begin) * src.stride;
  if (size > UINT32_MAX - 36)
    return failure("repeated WAV exceeds the RIFF size limit");
  std::ofstream f(path, std::ios::binary);
  if (!f)
    return failure("cannot create segment WAV", ErrorCode::io);
  f.write("RIFF", 4);
  u32(f, uint32_t(size + 36));
  f.write("WAVEfmt ", 8);
  u32(f, 16);
  u16(f, 1);
  u16(f, uint16_t(src.channels));
  u32(f, 16000);
  u32(f, 16000 * src.stride);
  u16(f, uint16_t(src.stride));
  u16(f, 16);
  f.write("data", 4);
  u32(f, uint32_t(size));
  while (begin < end) {
    const uint64_t offset = begin % src.frames, count = std::min(uint64_t(src.frames) - offset, end - begin);
    f.write(reinterpret_cast<const char *>(src.bytes.data() + offset * src.stride),
            std::streamsize(count * src.stride));
    begin += count;
  }
  f.close();
  return f ? Status{} : failure("cannot write segment WAV", ErrorCode::io);
}
[[nodiscard]] Result<Options> options(int argc, char **argv) {
  Options o;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--help" || flag == "-h")
      return failure(
          "usage: asr_segment_sweep --model DIR --audio WAV --seconds N [--zero PATH | --bench PATH] "
          "[--repeat N] [--runs N] [--reference FILE] [--language NAME] [--max-tokens N] [--gpu-lock FILE]");
    if (flag == "--seconds") {
      while (i + 1 < argc && std::string_view(argv[i + 1]).substr(0, 2) != "--") {
        ZERO_ASSIGN(n, parse_number<double>(argv[++i], "seconds"));
        o.seconds.push_back(n);
      }
      continue;
    }
    if (++i == argc)
      return failure("missing option value");
    const std::string_view value = argv[i];
    if (flag == "--zero")
      o.zero = value;
    else if (flag == "--bench")
      o.bench = value;
    else if (flag == "--gpu-lock")
      o.lock = value;
    else if (flag == "--model")
      o.model = value;
    else if (flag == "--audio")
      o.audio = value;
    else if (flag == "--reference")
      o.reference = value;
    else if (flag == "--language")
      o.language = value;
    else if (flag == "--repeat" || flag == "--runs" || flag == "--max-tokens") {
      ZERO_ASSIGN(n, parse_number<uint64_t>(value, flag));
      if (flag == "--repeat")
        o.repeat = n;
      else if (flag == "--runs")
        o.runs = n;
      else
        o.tokens = n;
    } else
      return failure("unknown option: " + std::string(flag));
  }
  if (o.model.empty() || o.audio.empty() || o.seconds.empty() || !o.repeat || !o.runs || !o.tokens)
    return failure("model, audio, seconds and positive repeat, runs and max-tokens required");
  if (!o.bench.empty() && (!o.language.empty() || o.runs > 999))
    return failure("--bench cannot accept --language and supports at most 999 runs");
  for (double s : o.seconds)
    if (!std::isfinite(s) || s < 201.0 / 16000 || s > double(INT64_MAX) / 16000)
      return failure("segment duration must be finite and at least 201 samples");
  return o;
}
[[nodiscard]] Result<Text> transcript(simdjson::dom::element d) {
  Text t;
  std::string_view text, language;
  if (d["text"].get(text) || d["language"].get(language) || d["exhausted"].get(t.exhausted))
    return failure("invalid transcript JSON");
  t.text = text;
  t.language = language;
  return t;
}
std::string text_json(const Text &t) {
  return "{\"text\":" + media::quote(t.text) + ",\"language\":" + media::quote(t.language) +
         ",\"exhausted\":" + (t.exhausted ? "true" : "false") +
         ",\"wall_seconds\":" + std::format("{}", t.wall) + t.extra + "}";
}
[[nodiscard]] Result<media::Output> launch(const Options &o, std::vector<std::string> command) {
  if (!o.lock.empty())
    command.insert(command.begin(), {"flock", o.lock});
  ZERO_ASSIGN(out, media::run(command));
  if (out.code)
    return failure("transcription command failed: " + out.err);
  return out;
}
[[nodiscard]] Result<Text> transcribe(const Options &o, const std::string &wavfile) {
  std::vector<std::string> command{o.zero,  "asr",      "--model", o.model,        "--audio",
                                   wavfile, "--output", "json",    "--max-tokens", std::to_string(o.tokens)};
  if (!o.language.empty())
    command.insert(command.end(), {"--language", o.language});
  const auto start = Clock::now();
  ZERO_ASSIGN(out, launch(o, std::move(command)));
  const double elapsed = std::chrono::duration<double>(Clock::now() - start).count();
  simdjson::dom::parser p;
  simdjson::dom::element d;
  if (p.parse(out.out).get(d))
    return failure("zero asr returned invalid JSON");
  ZERO_ASSIGN(t, transcript(d));
  t.wall = elapsed;
  return t;
}
[[nodiscard]] Result<Measurement> benchmark(const Options &o, const std::string &path) {
  const auto start = Clock::now();
  ZERO_ASSIGN(out, launch(o, {o.bench, o.model, path, std::to_string(o.runs + 1), std::to_string(o.tokens)}));
  Measurement m;
  m.process = std::chrono::duration<double>(Clock::now() - start).count();
  size_t at = 0;
  while (at < out.out.size()) {
    const size_t end = std::min(out.out.find('\n', at), out.out.size());
    const auto line = std::string_view(out.out).substr(at, end - at);
    at = end == out.out.size() ? end : end + 1;
    if (line.empty())
      continue;
    simdjson::dom::parser p;
    simdjson::dom::element d;
    if (p.parse(line.data(), line.size()).get(d))
      return failure("benchmark returned invalid JSON");
    Sample s;
    uint64_t run = 0;
    std::string_view phase;
    if (d["run"].get(run) || run != m.samples.size() || d["phase"].get(phase) ||
        phase != (run ? "warm" : "first"))
      return failure("invalid benchmark sample phase");
    simdjson::dom::element part;
    if (d["transcription"].get(part))
      return failure("invalid benchmark transcript");
    ZERO_ASSIGN(t, transcript(part));
    s.text = std::move(t);
    double first = 0, decode = 0;
    if (d["startup_ms"].get(s.startup) || d["wall_ms"].get(s.wall) || d["first_ms"].get(first) ||
        d["decode_ms"].get(decode) || !std::isfinite(s.startup) || !std::isfinite(s.wall) ||
        !std::isfinite(first) || !std::isfinite(decode) || s.startup < 0 || s.wall < 0 || first < 0 ||
        decode < 0)
      return failure("invalid benchmark timing");
    simdjson::dom::object object;
    if (d.get(object))
      return failure("invalid benchmark object");
    for (auto field : object)
      if (field.key != "transcription")
        s.text.extra += "," + media::quote(field.key) + ":" + simdjson::minify(field.value);
    if (!m.samples.empty()) {
      const auto &a = m.samples.front().text;
      m.stable &= a.text == s.text.text && a.language == s.text.language && a.exhausted == s.text.exhausted;
    }
    m.samples.push_back(std::move(s));
  }
  if (m.samples.size() != o.runs + 1)
    return failure("benchmark returned wrong number of samples");
  return m;
}
std::vector<std::pair<uint64_t, uint64_t>> intervals(uint64_t total, uint64_t step) {
  std::vector<std::pair<uint64_t, uint64_t>> cuts;
  for (uint64_t i = 0; i < total;) {
    auto end = std::min(total, i + std::min(step, total - i));
    cuts.emplace_back(i, end);
    i = end;
  }
  if (cuts.size() > 1 && cuts.back().second - cuts.back().first < 201) {
    cuts[cuts.size() - 2].second = cuts.back().second;
    cuts.pop_back();
  }
  return cuts;
}
std::string samples_json(const Measurement &m) {
  std::string s = "[";
  for (const auto &sample : m.samples) {
    if (s.size() > 1)
      s += ',';
    s += text_json(sample.text);
  }
  return s + "]";
}
std::string measurement_json(const Measurement &m) {
  return "\"samples\":" + samples_json(m) + ",\"stable\":" + (m.stable ? "true" : "false") +
         ",\"process_seconds\":" + std::to_string(m.process);
}
double median(std::vector<double> v) {
  std::ranges::sort(v);
  const auto n = v.size();
  return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}
[[nodiscard]] Status run(int argc, char **argv) {
  ZERO_ASSIGN(o, options(argc, argv));
  ZERO_ASSIGN(file, audio::WavFile::open(o.audio));
  auto pcm = file.pcm();
  if (pcm.sample_rate != 16000 || (pcm.channels != 1 && pcm.channels != 2))
    return failure("audio must be 16 kHz mono or stereo PCM16 WAV");
  if (pcm.frames < 201 || o.repeat > (UINT32_MAX - 36ull) / (uint64_t(pcm.frames) * pcm.stride))
    return failure("repeated WAV exceeds RIFF limit or input is too short");
  const uint64_t total = uint64_t(pcm.frames) * o.repeat;
  std::string known;
  if (!o.reference.empty()) {
    std::ifstream f(o.reference, std::ios::binary);
    if (!f)
      return failure("cannot read reference", ErrorCode::io);
    known.assign(std::istreambuf_iterator<char>(f), {});
  }
  char name[] = "/tmp/zero-asr-segments-XXXXXX";
  if (!::mkdtemp(name))
    return failure("cannot create temporary directory", ErrorCode::io);
  Temp tmp{name};
  const auto whole = tmp.path + "/continuous.wav";
  ZERO_CHECK(wav(whole, pcm, 0, total));
  std::string records = "[", benches = "[", timings = "[";
  bool exhausted = false, stable = true;
  const auto append = [](std::string &list, const std::string &item) {
    if (list.size() > 1)
      list += ',';
    list += item;
  };
  std::map<double, std::vector<double>> segmented_times, continuous_times;
  std::string continuous_json;
  if (!o.bench.empty()) {
    ZERO_ASSIGN(continuous, benchmark(o, whole));
    stable = continuous.stable;
    for (const auto &x : continuous.samples)
      exhausted |= x.text.exhausted;
    append(benches, "{\"kind\":\"continuous\"," + measurement_json(continuous) + "}");
    for (double seconds : o.seconds) {
      const auto step = uint64_t(std::nearbyint(seconds * 16000));
      std::vector<Cut> cuts;
      const auto spans = intervals(total, step);
      std::string raw_cuts = "[";
      for (size_t i = 0; i < spans.size(); ++i) {
        auto [a, b] = spans[i];
        const auto path = tmp.path + std::format("/segment-{:05}.wav", i);
        ZERO_CHECK(wav(path, pcm, a, b));
        ZERO_ASSIGN(m, benchmark(o, path));
        stable &= m.stable;
        for (const auto &sample : m.samples)
          exhausted |= sample.text.exhausted;
        append(raw_cuts,
               std::format("{{\"offset_frames\":{},\"frames\":{},", a, b - a) + measurement_json(m) + "}");
        cuts.push_back({a, b, std::move(m)});
      }
      raw_cuts += ']';
      append(benches, "{\"kind\":\"segmented\",\"segment_seconds\":" + std::to_string(seconds) +
                          ",\"segments\":" + raw_cuts + "}");
      for (uint64_t run = 0; run < o.runs; ++run) {
        const auto &base = continuous.samples[size_t(run + 1)];
        std::vector<std::string> texts;
        std::string segments = "[", diff = "[";
        double duration = 0;
        for (const auto &cut : cuts) {
          const auto &sample = cut.measurement.samples[size_t(run + 1)];
          texts.push_back(sample.text.text);
          duration += sample.wall;
          auto item = text_json(sample.text);
          item.pop_back();
          item += std::format(",\"offset_frames\":{},\"frames\":{}}}", cut.start, cut.end - cut.start);
          append(segments, item);
          if (sample.text.language != base.text.language)
            append(diff, "{\"offset_frames\":" + std::to_string(cut.start) +
                             ",\"language\":" + media::quote(sample.text.language) +
                             ",\"continuous_language\":" + media::quote(base.text.language) + "}");
        }
        segments += ']';
        diff += ']';
        ZERO_ASSIGN(comparison, asr_sweep::compare(base.text.text, texts));
        std::string record =
            std::format("{{\"run\":{},\"segment_seconds\":{},\"continuous\":", run, seconds) +
            text_json(base.text) + ",\"segments\":" + segments +
            ",\"warm_total_ms\":" + std::to_string(duration) + ",\"language_differences\":" + diff +
            ",\"against_continuous\":" + comparison;
        if (!o.reference.empty()) {
          ZERO_ASSIGN(a, asr_sweep::compare(known, texts));
          ZERO_ASSIGN(b, asr_sweep::compare(known, {base.text.text}));
          record += ",\"against_known\":" + a + ",\"continuous_against_known\":" + b;
        }
        append(records, record + "}");
        segmented_times[seconds].push_back(duration);
        continuous_times[seconds].push_back(base.wall);
      }
    }
  } else {
    for (uint64_t run = 0; run < o.runs; ++run) {
      ZERO_ASSIGN(continuous, transcribe(o, whole));
      exhausted |= continuous.exhausted;
      for (double seconds : o.seconds) {
        const auto step = uint64_t(std::nearbyint(seconds * 16000));
        const auto spans = intervals(total, step);
        const auto start = Clock::now();
        std::vector<std::string> texts;
        std::string segments = "[";
        for (size_t i = 0; i < spans.size(); ++i) {
          auto [a, b] = spans[i];
          const auto path = tmp.path + std::format("/segment-{:05}.wav", i);
          ZERO_CHECK(wav(path, pcm, a, b));
          ZERO_ASSIGN(t, transcribe(o, path));
          exhausted |= t.exhausted;
          texts.push_back(t.text);
          auto item = text_json(t);
          item.pop_back();
          item += std::format(",\"offset_frames\":{},\"frames\":{}}}", a, b - a);
          append(segments, item);
        }
        const double elapsed = std::chrono::duration<double>(Clock::now() - start).count();
        segments += ']';
        ZERO_ASSIGN(comparison, asr_sweep::compare(continuous.text, texts));
        std::string record =
            std::format("{{\"run\":{},\"segment_seconds\":{},\"continuous\":", run, seconds) +
            text_json(continuous) + ",\"segments\":" + segments +
            ",\"wall_seconds\":" + std::format("{}", elapsed) + ",\"against_continuous\":" + comparison;
        if (!o.reference.empty()) {
          ZERO_ASSIGN(a, asr_sweep::compare(known, texts));
          ZERO_ASSIGN(b, asr_sweep::compare(known, {continuous.text}));
          record += ",\"against_known\":" + a + ",\"continuous_against_known\":" + b;
        }
        append(records, record + "}");
        segmented_times[seconds].push_back(elapsed);
        continuous_times[seconds].push_back(continuous.wall);
      }
    }
  }
  records += ']';
  benches += ']';
  std::vector<double> reported;
  for (const auto seconds : o.seconds) {
    if (std::ranges::find(reported, seconds) != reported.end())
      continue;
    reported.push_back(seconds);
    append(timings, std::format("{{\"segment_seconds\":{},\"{}\":{},\"{}\":{}}}", seconds,
                                o.bench.empty() ? "segmented_wall_seconds" : "segmented_warm_ms",
                                median(segmented_times[seconds]),
                                o.bench.empty() ? "continuous_wall_seconds" : "continuous_warm_ms",
                                median(continuous_times[seconds])));
  }
  timings += ']';
  const std::string scope =
      o.bench.empty() ? "per-process wall time includes model load, WAV access and lock wait; segmented wall "
                        "time also includes writing segment WAVs"
                      : "warm wall_ms is transcription time inside each separately loaded process; sum of "
                        "segment samples excludes model startup, lock wait and WAV preparation";
  std::string result =
      "{\"audio\":" + media::quote(o.audio) +
      std::format(
          ",\"sample_rate\":16000,\"channels\":{},\"repeat\":{},\"total_frames\":{},\"audio_seconds\":{},",
          pcm.channels, o.repeat, total, double(total) / 16000) +
      "\"timing_scope\":" + media::quote(scope) +
      ",\"comparison\":\"case-folded Unicode words with punctuation ignored; join edits are alignment-based "
      "candidates\",\"runs\":" +
      records;
  if (!o.bench.empty())
    result += ",\"language_policy\":\"automatic detection for continuous audio and every "
              "segment\",\"benchmarks\":" +
              benches + ",\"stable\":" + (stable ? std::string("true") : "false");
  result += ",\"exhausted\":" + (exhausted ? std::string("true") : "false") +
            ",\"timing_medians\":" + timings + "}";
  std::cout << result << '\n';
  if (exhausted || !stable)
    return failure("transcription exhausted or unstable");
  return {};
}
} // namespace
int main(int argc, char **argv) {
  if (argc == 2 && (std::string_view(argv[1]) == "--help" || std::string_view(argv[1]) == "-h")) {
    std::cout << "usage: asr_segment_sweep --model DIR --audio WAV --seconds N [--zero PATH | --bench PATH] "
                 "[--repeat N] [--runs N] [--reference FILE] [--language NAME] [--max-tokens N] [--gpu-lock "
                 "FILE]\n";
    return 0;
  }
  auto r = run(argc, argv);
  if (!r) {
    std::cerr << "segment sweep: " << r.error().message << '\n';
    return 1;
  }
  return 0;
}
