#include "audio/wav.hpp"
#include "bench/media_http.hpp"
#include "bench/vision_http_cache_util.hpp"
#include <algorithm>
#include <array>
#include <barrier>
#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <map>
#include <numeric>
#include <optional>
#include <simdjson.h>
#include <sstream>
#include <thread>

namespace {
using namespace zero;
using media::quote;
using Clock = std::chrono::steady_clock;
struct Options {
  std::string url, wav, image, key, text = "Reply with the single word hello.",
                                    image_prompt = "Describe this image in one short sentence.";
  uint32_t runs = 5, warmups = 1, timeout = 600, tokens = 64;
};
[[nodiscard]] Result<Options> options(int argc, char** argv) {
  Options o;
  for (int i = 1; i < argc; ++i) {
    std::string_view flag = argv[i];
    if (flag == "--help") {
      std::cout
          << "usage: asr_http_concurrency --url URL --wav FILE --image FILE [--api-key KEY] [--runs N] "
             "[--warmups N] [--timeout N] [--max-tokens N] [--text-prompt TEXT] [--image-prompt TEXT]\n";
      return o;
    }
    if (i + 1 >= argc)
      return failure("missing option value");
    std::string value = argv[++i];
    if (flag == "--url")
      o.url = value;
    else if (flag == "--wav")
      o.wav = value;
    else if (flag == "--image")
      o.image = value;
    else if (flag == "--api-key")
      o.key = value;
    else if (flag == "--text-prompt")
      o.text = value;
    else if (flag == "--image-prompt")
      o.image_prompt = value;
    else if (flag == "--runs" || flag == "--warmups" || flag == "--timeout" || flag == "--max-tokens") {
      ZERO_ASSIGN(n, parse_number<uint32_t>(value, flag));
      if (!n && flag != "--warmups")
        return failure("option must be positive");
      if (flag == "--runs")
        o.runs = n;
      else if (flag == "--warmups")
        o.warmups = n;
      else if (flag == "--timeout")
        o.timeout = n;
      else
        o.tokens = n;
    } else
      return failure("unknown option: " + std::string(flag));
  }
  if (o.url.empty() || o.wav.empty() || o.image.empty())
    return failure("--url, --wav and --image are required");
  return o;
}
struct Spec {
  std::string path, body, type;
};
struct Inputs {
  double seconds;
  std::array<Spec, 3> specs;
};
[[nodiscard]] Result<Inputs> prepare(const Options& o) {
  ZERO_ASSIGN(bytes, bench_media::read(o.wav));
  ZERO_ASSIGN(wav, audio::parse_wav(std::span(reinterpret_cast<const uint8_t*>(bytes.data()), bytes.size()),
                                    UINT32_MAX));
  if (wav.sample_rate != 16000 || wav.frames < 201)
    return failure("WAV must be 16 kHz PCM16 mono or stereo with at least 201 frames");
  constexpr std::string_view boundary = "zero-asr-benchmark-boundary-7fbe8201";
  if (bytes.find(boundary) != std::string::npos)
    return failure("WAV contains the multipart boundary");
  std::string audio =
      "--" + std::string(boundary) +
      "\r\nContent-Disposition: form-data; name=\"model\"\r\n\r\nqwen3-asr\r\n--" + std::string(boundary) +
      "\r\nContent-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\nContent-Type: "
      "audio/wav\r\n\r\n" +
      bytes + "\r\n--" + std::string(boundary) + "--\r\n";
  if (audio.size() > 8 * 1024 * 1024)
    return failure("multipart audio request exceeds the server 8 MiB limit");
  auto dot = o.image.find_last_of('.');
  std::string ext = dot == std::string::npos ? "" : o.image.substr(dot);
  std::transform(ext.begin(), ext.end(), ext.begin(), [](unsigned char c) { return char(std::tolower(c)); });
  std::string mime = ext == ".png"                     ? "image/png"
                     : ext == ".jpg" || ext == ".jpeg" ? "image/jpeg"
                     : ext == ".webp"                  ? "image/webp"
                     : ext == ".gif"                   ? "image/gif"
                                                       : "";
  if (mime.empty())
    return failure("image must be PNG, JPEG, WebP or GIF");
  ZERO_ASSIGN(image, bench_media::read(o.image));
  std::string common = "{\"temperature\":0,\"seed\":42,\"max_tokens\":" + std::to_string(o.tokens) +
                       ",\"messages\":[{\"role\":\"user\",\"content\":";
  std::string text = common + quote(o.text) + "}]}";
  std::string vision = common + "[{\"type\":\"image_url\",\"image_url\":{\"url\":" +
                       quote("data:" + mime + ";base64," + bench_media::base64(image)) +
                       "}},{\"type\":\"text\",\"text\":" + quote(o.image_prompt) + "}]}]}";
  return Inputs{double(wav.frames) / 16000.,
                {{{"/v1/audio/transcriptions", std::move(audio),
                   "multipart/form-data; boundary=" + std::string(boundary)},
                  {"/v1/chat/completions", std::move(text), "application/json"},
                  {"/v1/chat/completions", std::move(vision), "application/json"}}}};
}
struct Identity {
  std::string text, language;
  bool operator==(const Identity&) const = default;
};
struct Reply {
  double start = 0, end = 0;
  Identity identity;
  std::optional<int64_t> tokens;
  std::optional<std::string> id;
  std::optional<double> queue;
  std::string evidence;
};
struct Wave {
  double seconds = 0;
  std::map<int, Reply> replies;
};
constexpr std::array<std::string_view, 3> names = {"audio", "text", "image"};
[[nodiscard]] Result<Reply> send(const Options& o, const std::string& base, int kind, const Spec& spec,
                   std::barrier<>& gate) {
  gate.arrive_and_wait();
  const auto t = Clock::now();
  ZERO_ASSIGN(response, media::request(base + spec.path, o.key, o.timeout, spec.body, spec.type));
  const auto end = Clock::now();
  if (response.status != 200)
    return failure(std::string(names[size_t(kind)]) + ": HTTP " + std::to_string(response.status) + ": " +
                   response.body.substr(0, 1024));
  simdjson::dom::parser parser;
  simdjson::dom::element doc;
  std::string_view text, language, finish;
  if (parser.parse(response.body).get(doc) || !doc.is_object())
    return failure("invalid response JSON");
  Reply r;
  r.start = std::chrono::duration<double>(t.time_since_epoch()).count();
  r.end = std::chrono::duration<double>(end.time_since_epoch()).count();
  if (kind == 0) {
    bool exhausted = true;
    if (doc["exhausted"].get(exhausted) || exhausted)
      return failure("audio: transcription exhausted or missing exhausted flag");
    if (doc["text"].get(text) || doc["language"].get(language) ||
        text.find_first_not_of(" \t\r\n") == text.npos)
      return failure("audio: expected a nonempty transcript and language");
    r.identity = {std::string(text), std::string(language)};
  } else {
    if (doc.at_pointer("/choices/0/message/content").get(text) ||
        doc.at_pointer("/choices/0/finish_reason").get(finish) || finish != "stop" ||
        text.find_first_not_of(" \t\r\n") == text.npos)
      return failure(std::string(names[size_t(kind)]) + ": empty or incomplete chat response");
    r.identity.text = text;
    std::string_view id;
    if (!doc["id"].get(id) && !id.empty())
      r.id = std::string(id);
  }
  int64_t tokens = 0;
  if (!doc.at_pointer("/usage/completion_tokens").get(tokens) && tokens >= 0)
    r.tokens = tokens;
  return r;
}
void evidence(Reply& r, int kind, const std::optional<std::string>& history) {
  if (!kind) {
    r.evidence = "not_available_for_audio";
    return;
  }
  if (!r.id) {
    r.evidence = "missing_response_id";
    return;
  }
  if (!history) {
    r.evidence = "history_unavailable";
    return;
  }
  simdjson::dom::parser p;
  simdjson::dom::element root;
  simdjson::dom::array rows;
  if (p.parse(*history).get(root) || root.get(rows)) {
    r.evidence = "history_unavailable";
    return;
  }
  size_t matches = 0;
  double ms = 0;
  bool valid = false;
  for (auto item : rows) {
    std::string_view id;
    if (item["request_id"].get(id) || id != *r.id)
      continue;
    ++matches;
    double x = 0;
    valid = !item["queue_ms"].get(x) && std::isfinite(x) && x >= 0;
    if (valid)
      ms = x;
  }
  if (matches != 1) {
    r.evidence = matches ? "ambiguous_match" : "no_match";
    return;
  }
  if (!valid) {
    r.evidence = "invalid_queue_ms";
    return;
  }
  r.queue = ms / 1000.;
  r.evidence = "matched";
}
[[nodiscard]] Result<Wave> run_wave(const Options& o, const std::string& base, const Inputs& inputs,
                      std::span<const int> kinds, std::map<int, Identity>& references) {
  std::barrier gate(static_cast<ptrdiff_t>(kinds.size()));
  std::vector<Result<Reply>> results(kinds.size());
  std::vector<std::jthread> threads;
  for (size_t i = 0; i < kinds.size(); ++i)
    threads.emplace_back(
        [&, i] { results[i] = send(o, base, kinds[i], inputs.specs[size_t(kinds[i])], gate); });
  threads.clear();
  Wave w;
  double first = INFINITY, last = 0;
  bool needs_history = false;
  for (size_t i = 0; i < kinds.size(); ++i) {
    if (!results[i])
      return std::unexpected(std::move(results[i].error()));
    Reply r = std::move(*results[i]);
    auto old = references.find(kinds[i]);
    if (old != references.end() && !(old->second == r.identity))
      return failure(std::string(names[size_t(kinds[i])]) + ": response differs from isolated reference");
    references.try_emplace(kinds[i], r.identity);
    first = std::min(first, r.start);
    last = std::max(last, r.end);
    needs_history |= r.id.has_value();
    w.replies.emplace(kinds[i], std::move(r));
  }
  w.seconds = last - first;
  if (w.seconds <= 0)
    return failure("invalid wave duration");
  std::optional<std::string> history;
  if (needs_history) {
    auto res = media::request(base + "/requests", o.key, std::min(o.timeout, 5u));
    if (res && res->status == 200)
      history = std::move(res->body);
  }
  for (auto& [kind, reply] : w.replies)
    evidence(reply, kind, history);
  return w;
}
std::string num(std::optional<double> x) {
  if (!x)
    return "null";
  std::ostringstream s;
  s << std::setprecision(17) << *x;
  return s.str();
}
std::string wave_json(const Wave& w) {
  std::string out = "{\"seconds\":" + num(w.seconds) + ",\"requests\":{";
  bool first = true;
  for (const auto& [kind, r] : w.replies) {
    if (!first)
      out += ',';
    first = false;
    out += quote(names[size_t(kind)]) + ":{\"latency_seconds\":" + num(r.end - r.start) +
           ",\"completion_tokens\":" + (r.tokens ? std::to_string(*r.tokens) : "null") +
           ",\"request_id\":" + (r.id ? quote(*r.id) : "null") + ",\"queue_seconds\":" + num(r.queue) +
           ",\"queue_evidence\":" + quote(r.evidence) + "}";
  }
  return out + "}}";
}
std::string summary(const std::vector<Wave>& waves, std::span<const int> kinds, double seconds) {
  double total = 0;
  for (auto& w : waves)
    total += w.seconds;
  std::string out = "{\"waves\":[";
  for (size_t i = 0; i < waves.size(); ++i) {
    if (i)
      out += ',';
    out += wave_json(waves[i]);
  }
  out += "],\"requests_per_second\":" + num(double(waves.size() * kinds.size()) / total) + ",\"by_kind\":{";
  for (size_t k = 0; k < kinds.size(); ++k) {
    if (k)
      out += ',';
    int kind = kinds[k];
    std::vector<double> latencies;
    double sum = 0, qsum = 0;
    size_t qcount = 0;
    int64_t tokens = 0;
    bool all = true;
    for (auto& w : waves) {
      auto it = w.replies.find(kind);
      if (it == w.replies.end())
        continue;
      auto& r = it->second;
      double t = r.end - r.start;
      latencies.push_back(t);
      sum += t;
      if (r.queue) {
        qsum += *r.queue;
        ++qcount;
      }
      if (r.tokens)
        tokens += *r.tokens;
      else
        all = false;
    }
    std::sort(latencies.begin(), latencies.end());
    size_t n = latencies.size(), p = (95 * n + 99) / 100 - 1;
    double median = (latencies[(n - 1) / 2] + latencies[n / 2]) / 2;
    out += quote(names[size_t(kind)]) + ":{\"mean_latency_seconds\":" + num(sum / double(n)) +
           ",\"median_latency_seconds\":" + num(median) + ",\"p95_latency_seconds\":" + num(latencies[p]) +
           ",\"requests_per_second\":" + num(double(n) / total) +
           ",\"queue_measurements\":" + std::to_string(qcount) +
           ",\"mean_queue_seconds\":" + num(qcount ? std::optional(qsum / double(qcount)) : std::nullopt);
    if (kind == 0)
      out += ",\"audio_seconds_per_wall_second\":" + num(double(n) * seconds / total) +
             ",\"mean_real_time_factor\":" + num(sum / double(n) / seconds);
    else
      out += ",\"completion_tokens_per_wall_second\":" +
             num(all ? std::optional(double(tokens) / total) : std::nullopt);
    out += '}';
  }
  return out + "}}";
}
[[nodiscard]] Status run(const Options& o) {
  ZERO_ASSIGN(base, media::origin(o.url));
  ZERO_ASSIGN(in, prepare(o));
  std::map<int, Identity> refs;
  std::array<std::vector<Wave>, 3> isolated;
  std::vector<Wave> mixed;
  for (int k = 0; k < 3; ++k) {
    std::array one{k};
    for (uint32_t n = 0; n < o.warmups; ++n) {
      ZERO_ASSIGN(w, run_wave(o, base, in, one, refs));
      (void)w;
    }
    for (uint32_t n = 0; n < o.runs; ++n) {
      ZERO_ASSIGN(w, run_wave(o, base, in, one, refs));
      isolated[size_t(k)].push_back(std::move(w));
    }
  }
  constexpr std::array all{0, 1, 2};
  for (uint32_t n = 0; n < o.warmups; ++n) {
    ZERO_ASSIGN(w, run_wave(o, base, in, all, refs));
    (void)w;
  }
  for (uint32_t n = 0; n < o.runs; ++n) {
    ZERO_ASSIGN(w, run_wave(o, base, in, all, refs));
    mixed.push_back(std::move(w));
  }
  std::string out = "{\"audio_seconds\":" + num(in.seconds) + ",\"runs\":" + std::to_string(o.runs) +
                    ",\"warmups\":" + std::to_string(o.warmups) + ",\"isolated\":{";
  for (int k = 0; k < 3; ++k) {
    if (k)
      out += ',';
    std::array one{k};
    out += quote(names[size_t(k)]) + ":" + summary(isolated[size_t(k)], one, in.seconds);
  }
  out += "},\"mixed\":" + summary(mixed, all, in.seconds) +
         ",\"validation\":{\"transcript\":" + quote(refs.find(0)->second.text) +
         ",\"language\":" + quote(refs.find(0)->second.language) +
         ",\"text\":" + quote(refs.find(1)->second.text) + ",\"image\":" + quote(refs.find(2)->second.text) +
         "},\"timing_note\":\"Client wall time includes network, server queueing and execution. Queue "
         "measurements are matched from /requests after each wave; standalone audio has no queue metric.\"}";
  std::cout << out << '\n';
  if (!std::cout)
    return failure("cannot write results", ErrorCode::io);
  return {};
}
} // namespace
int main(int argc, char** argv) {
  auto o = options(argc, argv);
  if (!o) {
    std::cerr << "http_concurrency: " << o.error().message << '\n';
    return 1;
  }
  if (o->url.empty())
    return 0;
  auto s = run(*o);
  if (!s) {
    std::cerr << "http_concurrency: " << s.error().message << '\n';
    return 1;
  }
  return 0;
}
