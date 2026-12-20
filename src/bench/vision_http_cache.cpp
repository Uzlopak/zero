#include "bench/media_http.hpp"
#include "bench/vision_http_cache_util.hpp"
#include <algorithm>
#include <array>
#include <barrier>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <map>
#include <openssl/sha.h>
#include <optional>
#include <simdjson.h>
#include <sstream>
#include <sys/random.h>
#include <thread>
#include <zlib.h>

namespace {
using namespace zero;
using media::quote;
using Clock = std::chrono::steady_clock;
struct Options {
  std::string url = "http://127.0.0.1:8080", a, b, expected = "red blue red", key;
  uint32_t rounds = 3, concurrency = 3, tokens = 16;
  double timeout = 300;
};
[[nodiscard]] Result<Options> options(int argc, char** argv) {
  Options o;
  if (const char* key = std::getenv("ZERO_API_KEY"))
    o.key = key;
  for (int i = 1; i < argc; ++i) {
    std::string_view flag = argv[i];
    if (flag == "--help") {
      std::cout << "usage: vision_http_cache --image-a FILE --image-b FILE [--url URL] [--rounds N] "
                   "[--concurrency N] [--max-tokens N] [--timeout S] [--expected TEXT]\n";
      return o;
    }
    if (i + 1 >= argc)
      return failure("missing option value");
    std::string value = argv[++i];
    if (flag == "--url")
      o.url = value;
    else if (flag == "--image-a")
      o.a = value;
    else if (flag == "--image-b")
      o.b = value;
    else if (flag == "--expected")
      o.expected = value;
    else if (flag == "--timeout") {
      ZERO_ASSIGN(n, parse_number<double>(value, flag));
      if (!std::isfinite(n) || n <= 0)
        return failure("invalid timeout");
      o.timeout = n;
    } else if (flag == "--rounds" || flag == "--concurrency" || flag == "--max-tokens") {
      ZERO_ASSIGN(n, parse_number<uint32_t>(value, flag));
      if (!n)
        return failure("option must be positive");
      if (flag == "--rounds")
        o.rounds = n;
      else if (flag == "--concurrency")
        o.concurrency = n;
      else
        o.tokens = n;
    } else
      return failure("unknown option: " + std::string(flag));
  }
  if (o.a.empty() || o.b.empty() || o.rounds > 1000 || o.concurrency > 32)
    return failure("images, rounds and concurrency are invalid");
  return o;
}
uint32_t be32(std::string_view x, size_t i) {
  return (uint32_t(uint8_t(x[i])) << 24) | (uint32_t(uint8_t(x[i + 1])) << 16) |
         (uint32_t(uint8_t(x[i + 2])) << 8) | uint32_t(uint8_t(x[i + 3]));
}
void put32(std::string& out, uint32_t x) {
  for (int shift : {24, 16, 8, 0})
    out.push_back(char((x >> shift) & 255));
}
[[nodiscard]] Result<std::string> variant(std::string_view png, std::string_view identity) {
  if (!png.starts_with(std::string_view("\x89PNG\r\n\x1a\n", 8)))
    return failure("images must be PNG files");
  size_t pos = 8;
  while (pos < png.size()) {
    if (png.size() - pos < 12)
      return failure("truncated PNG chunk");
    uint32_t len = be32(png, pos);
    if (size_t(len) > png.size() - pos - 12)
      return failure("truncated PNG chunk data");
    size_t end = pos + 12 + len;
    auto kind = png.substr(pos + 4, 4);
    auto content = png.substr(pos + 4, size_t(len) + 4);
    if (uint32_t(crc32(0, reinterpret_cast<const Bytef*>(content.data()), uInt(content.size()))) !=
        be32(png, pos + 8 + len))
      return failure("invalid PNG chunk CRC");
    if (kind == "IEND") {
      if (len || end != png.size())
        return failure("invalid PNG end chunk");
      std::string payload("zero-benchmark\0", 15);
      payload += identity;
      std::string chunk;
      put32(chunk, uint32_t(payload.size()));
      chunk += "tEXt";
      chunk += payload;
      put32(chunk,
            uint32_t(crc32(0, reinterpret_cast<const Bytef*>(chunk.data() + 4), uInt(chunk.size() - 4))));
      return std::string(png.substr(0, pos)) + chunk + std::string(png.substr(pos));
    }
    pos = end;
  }
  return failure("PNG has no end chunk");
}
std::string hash(std::string_view bytes) {
  unsigned char out[SHA256_DIGEST_LENGTH];
  SHA256(reinterpret_cast<const unsigned char*>(bytes.data()), bytes.size(), out);
  constexpr char hex[] = "0123456789abcdef";
  std::string s;
  for (auto c : out) {
    s += hex[c >> 4];
    s += hex[c & 15];
  }
  return s;
}
[[nodiscard]] Result<std::string> nonce() {
  std::array<uint8_t, 16> b{};
  auto n = getrandom(b.data(), b.size(), 0);
  if (n != ssize_t(b.size()))
    return failure("cannot generate image identities");
  constexpr char hex[] = "0123456789abcdef";
  std::string s;
  for (auto c : b) {
    s += hex[c >> 4];
    s += hex[c & 15];
  }
  return s;
}
std::string body(std::string_view a, std::string_view b, std::string_view prompt, uint32_t tokens) {
  auto image = [](std::string_view bytes) {
    return "{\"type\":\"image_url\",\"image_url\":{\"url\":" +
           quote("data:image/png;base64," + bench_media::base64(bytes)) + "}}";
  };
  return "{\"temperature\":0,\"seed\":42,\"max_tokens\":" + std::to_string(tokens) +
         ",\"messages\":[{\"role\":\"user\",\"content\":[{\"type\":\"text\",\"text\":" + quote(prompt) +
         "}," + image(a) + "," + image(b) + "," + image(a) + "]}]}";
}
std::string normalized(std::string_view s) {
  std::string out;
  bool word = false;
  for (char byte : s) {
    auto c = static_cast<unsigned char>(byte);
    if (c >= 'A' && c <= 'Z')
      c = static_cast<unsigned char>(c + 32);
    if (c >= 'a' && c <= 'z') {
      if (!word && !out.empty())
        out += ' ';
      out += char(c);
      word = true;
    } else
      word = false;
  }
  return out;
}
std::string number(double v) {
  std::ostringstream s;
  s << std::setprecision(17) << v;
  return s.str();
}
struct Sample {
  uint32_t round = 0, worker = 0;
  std::string kind, id, text, usage, timings, images[3];
  uint64_t start = 0, end = 0;
  std::optional<int64_t> prefix;
  std::optional<double> queue, wait;
};
[[nodiscard]] Result<Sample> call(const Options& o, const std::string& base, std::string_view payload,
                    std::barrier<>* gate = nullptr) {
  if (gate)
    gate->arrive_and_wait();
  auto start = Clock::now();
  ZERO_ASSIGN(resp,
              media::request(base + "/v1/chat/completions", o.key, o.timeout, payload, "application/json"));
  auto end = Clock::now();
  if (resp.status != 200)
    return failure("HTTP " + std::to_string(resp.status));
  simdjson::dom::parser p;
  simdjson::dom::element doc, usage, timings;
  std::string_view id, text;
  int64_t tokens = 0;
  if (p.parse(resp.body).get(doc) || doc["id"].get(id) ||
      doc.at_pointer("/choices/0/message/content").get(text) || doc["usage"].get(usage) ||
      usage["completion_tokens"].get(tokens) || tokens <= 0)
    return failure("malformed completion response");
  if (normalized(text) != o.expected)
    return failure("unexpected answer " + quote(text) + ", expected " + quote(o.expected));
  Sample s;
  s.id = id;
  s.text = text;
  s.usage = simdjson::minify(usage);
  s.start = uint64_t(std::chrono::duration_cast<std::chrono::nanoseconds>(start.time_since_epoch()).count());
  s.end = uint64_t(std::chrono::duration_cast<std::chrono::nanoseconds>(end.time_since_epoch()).count());
  if (!doc["timings"].get(timings)) {
    s.timings = simdjson::minify(timings);
    int64_t n = 0;
    if (!timings["cache_n"].get(n) && n >= 0)
      s.prefix = n;
  } else
    s.timings = "{}";
  if (s.end <= s.start)
    return failure("invalid request timestamps");
  return s;
}
std::string sample_json(const Sample& s) {
  return "{\"id\":" + quote(s.id) + ",\"answer\":" + quote(s.text) +
         ",\"latency_ms\":" + number(double(s.end - s.start) / 1e6) +
         ",\"started_ns\":" + std::to_string(s.start) + ",\"finished_ns\":" + std::to_string(s.end) +
         ",\"usage\":" + s.usage + ",\"server_timings\":" + s.timings +
         ",\"prefix_cached_tokens\":" + (s.prefix ? std::to_string(*s.prefix) : "null") + "}";
}
void history(const Options& o, const std::string& base, std::vector<Sample>& rows) {
  auto response = media::request(base + "/requests", o.key, o.timeout);
  if (!response || response->status != 200)
    return;
  simdjson::dom::parser p;
  simdjson::dom::element root;
  simdjson::dom::array entries;
  if (p.parse(response->body).get(root) || root.get(entries))
    return;
  for (auto item : entries) {
    std::string_view id;
    if (item["request_id"].get(id))
      continue;
    for (auto& row : rows)
      if (row.id == id) {
        double value = 0;
        if (!item["queue_ms"].get(value) && std::isfinite(value))
          row.queue = value;
        if (!item["wait_ms"].get(value) && std::isfinite(value))
          row.wait = value;
      }
  }
}
struct Wave {
  uint64_t start = UINT64_MAX, end = 0;
  int maximum = 0;
  double wall = 0, rate = 0;
};
Wave wave(const std::vector<Sample>& rows) {
  Wave w;
  std::vector<std::pair<uint64_t, int>> events;
  for (auto& s : rows) {
    w.start = std::min(w.start, s.start);
    w.end = std::max(w.end, s.end);
    events.emplace_back(s.start, 1);
    events.emplace_back(s.end, -1);
  }
  std::sort(events.begin(), events.end());
  int current = 0;
  for (auto [time, d] : events) {
    (void)time;
    current += d;
    w.maximum = std::max(w.maximum, current);
  }
  w.wall = double(w.end - w.start) / 1e6;
  w.rate = double(rows.size()) * 1e9 / double(w.end - w.start);
  return w;
}
double median(std::vector<double> x) {
  std::sort(x.begin(), x.end());
  return (x[(x.size() - 1) / 2] + x[x.size() / 2]) / 2;
}
std::string opt(std::optional<double> x) {
  return x ? number(*x) : "null";
}
[[nodiscard]] Status run(const Options& o) {
  ZERO_ASSIGN(base, media::origin(o.url));
  ZERO_ASSIGN(props, media::request(base + "/props", o.key, o.timeout));
  simdjson::dom::parser parser;
  simdjson::dom::element doc;
  bool vision = false;
  int64_t slots = 0;
  if (props.status != 200 || parser.parse(props.body).get(doc) ||
      doc.at_pointer("/modalities/vision").get(vision) || !vision)
    return failure("server does not advertise vision");
  if (doc["total_slots"].get(slots) || slots < 1)
    return failure("server does not advertise a valid slot count");
  if (int64_t(o.concurrency) <= slots)
    return failure("concurrency must exceed server slots to exercise queueing");
  ZERO_ASSIGN(a, bench_media::read(o.a));
  ZERO_ASSIGN(b, bench_media::read(o.b));
  if (a == b)
    return failure("images A and B must be different");
  ZERO_ASSIGN(id, nonce());
  ZERO_ASSIGN(wa, variant(a, id + "-warm-a"));
  ZERO_ASSIGN(wb, variant(b, id + "-warm-b"));
  const std::string prompt = "Name the colors of the three pictures in order. Use only three words.";
  ZERO_ASSIGN(prime, call(o, base, body(wa, wb, prompt, o.tokens)));
  std::cout
      << "{\"type\":\"setup\",\"slots\":" << slots << ",\"concurrency\":" << o.concurrency
      << ",\"rounds\":" << o.rounds << ",\"prime\":" << sample_json(prime)
      << ",\"projection_cache_observation\":null,\"note\":\"HTTP does not expose projection-cache hits or "
         "misses; cache states are expectations. Request-specific text precedes images to limit prefix "
         "reuse. Prefix cache and queue timings are separate server observations; queue_ms excludes image "
         "preparation. Wave times and overlap use client-side request intervals.\"}\n";
  std::array<std::vector<Sample>, 2> all;
  std::vector<double> pair_savings, wave_savings, rate_deltas;
  size_t comparable = 0, equal = 0;
  for (uint32_t round = 0; round < o.rounds; ++round) {
    std::array<std::vector<Sample>, 2> groups;
    std::array<Wave, 2> ws;
    for (int order = 0; order < 2; ++order) {
      int kind = (round % 2 == 0 ? order : 1 - order);
      const char* label = kind ? "cached" : "fresh";
      if (kind) {
        ZERO_ASSIGN(refresh, call(o, base, body(wa, wb, prompt, o.tokens)));
        std::cout << "{\"type\":\"prime\",\"round\":" << round << ",\"result\":" << sample_json(refresh)
                  << "}\n";
      }
      std::vector<std::string> payloads, ah, bh;
      for (uint32_t i = 0; i < o.concurrency; ++i) {
        std::string x = wa, y = wb;
        if (!kind) {
          std::string tag = id + "-" + std::to_string(round) + "-" + std::to_string(i);
          ZERO_ASSIGN(aa, variant(a, tag + "-a"));
          ZERO_ASSIGN(bb, variant(b, tag + "-b"));
          x = std::move(aa);
          y = std::move(bb);
        }
        ah.push_back(hash(x));
        bh.push_back(hash(y));
        std::ostringstream text;
        text << "Request " << std::setfill('0') << std::setw(4) << round << "-" << std::setw(4) << i << ". "
             << prompt;
        payloads.push_back(body(x, y, text.str(), o.tokens));
      }
      std::barrier gate(static_cast<ptrdiff_t>(o.concurrency));
      std::vector<Result<Sample>> results(o.concurrency);
      std::vector<std::jthread> threads;
      for (uint32_t i = 0; i < o.concurrency; ++i)
        threads.emplace_back([&, i] { results[i] = call(o, base, payloads[i], &gate); });
      threads.clear();
      for (uint32_t i = 0; i < o.concurrency; ++i) {
        if (!results[i])
          return std::unexpected(std::move(results[i].error()));
        auto s = std::move(*results[i]);
        s.round = round;
        s.worker = i;
        s.kind = label;
        s.images[0] = ah[i];
        s.images[1] = bh[i];
        s.images[2] = ah[i];
        groups[size_t(kind)].push_back(std::move(s));
      }
      history(o, base, groups[size_t(kind)]);
      ws[size_t(kind)] = wave(groups[size_t(kind)]);
      for (auto& s : groups[size_t(kind)]) {
        auto json = sample_json(s);
        json.erase(0, 1);
        std::cout << "{\"type\":\"sample\",\"round\":" << round << ",\"case\":" << quote(label)
                  << ",\"worker\":" << s.worker << ",\"images\":[" << quote(s.images[0]) << ","
                  << quote(s.images[1]) << "," << quote(s.images[2])
                  << "],\"expected_projection_state\":" << quote(kind ? "primed" : "miss")
                  << ",\"projection_cache_observation\":null,\"queue_ms\":" << opt(s.queue)
                  << ",\"server_wait_ms\":" << opt(s.wait) << "," << json << "\n";
        all[size_t(kind)].push_back(s);
      }
      const auto& w = ws[size_t(kind)];
      std::cout << "{\"type\":\"wave\",\"round\":" << round << ",\"case\":" << quote(label)
                << ",\"requests\":" << o.concurrency << ",\"started_ns\":" << w.start
                << ",\"finished_ns\":" << w.end << ",\"wall_ms\":" << number(w.wall)
                << ",\"max_simultaneous_requests\":" << w.maximum
                << ",\"requests_per_second\":" << number(w.rate) << "}\n";
    }
    auto& f = ws[0];
    auto& c = ws[1];
    double saving = f.wall - c.wall, delta = c.rate - f.rate;
    wave_savings.push_back(saving);
    rate_deltas.push_back(delta);
    std::cout << "{\"type\":\"wave_pair\",\"round\":" << round << ",\"fresh_wall_ms\":" << number(f.wall)
              << ",\"cached_wall_ms\":" << number(c.wall) << ",\"wall_saving_ms\":" << number(saving)
              << ",\"fresh_requests_per_second\":" << number(f.rate)
              << ",\"cached_requests_per_second\":" << number(c.rate)
              << ",\"requests_per_second_delta\":" << number(delta) << "}\n";
    for (uint32_t i = 0; i < o.concurrency; ++i) {
      auto& x = groups[0][i];
      auto& y = groups[1][i];
      double fl = double(x.end - x.start) / 1e6, cl = double(y.end - y.start) / 1e6;
      pair_savings.push_back(fl - cl);
      std::string eq = "null";
      if (x.prefix && y.prefix) {
        ++comparable;
        if (*x.prefix == *y.prefix) {
          ++equal;
          eq = "true";
        } else
          eq = "false";
      }
      std::cout << "{\"type\":\"pair\",\"round\":" << round << ",\"worker\":" << i
                << ",\"fresh_latency_ms\":" << number(fl) << ",\"cached_latency_ms\":" << number(cl)
                << ",\"latency_saving_ms\":" << number(fl - cl)
                << ",\"fresh_prefix_cached_tokens\":" << (x.prefix ? std::to_string(*x.prefix) : "null")
                << ",\"cached_prefix_cached_tokens\":" << (y.prefix ? std::to_string(*y.prefix) : "null")
                << ",\"prefix_equal\":" << eq << "}\n";
    }
  }
  for (size_t k = 0; k < 2; ++k) {
    auto& rows = all[k];
    std::vector<double> latencies;
    size_t prefixes = 0, positive = 0, queues = 0;
    bool queued = false;
    std::optional<double> maxqueue;
    for (auto& s : rows) {
      latencies.push_back(double(s.end - s.start) / 1e6);
      if (s.prefix) {
        ++prefixes;
        if (*s.prefix > 0)
          ++positive;
      }
      if (s.queue) {
        ++queues;
        queued |= *s.queue > 0;
        if (!maxqueue || *s.queue > *maxqueue)
          maxqueue = s.queue;
      }
    }
    std::cout << "{\"type\":\"summary\",\"case\":" << quote(k ? "cached" : "fresh")
              << ",\"n\":" << rows.size() << ",\"median_latency_ms\":" << number(median(latencies))
              << ",\"prefix_cache_positive_samples\":" << positive << ",\"prefix_cache_samples\":" << prefixes
              << ",\"queue_observed\":" << (queues ? (queued ? "true" : "false") : "null")
              << ",\"queue_samples\":" << queues << ",\"max_queue_ms\":" << opt(maxqueue) << "}\n";
  }
  std::cout << "{\"type\":\"paired_summary\",\"n\":" << pair_savings.size()
            << ",\"median_latency_saving_ms\":" << number(median(pair_savings))
            << ",\"median_wave_wall_saving_ms\":" << number(median(wave_savings))
            << ",\"median_requests_per_second_delta\":" << number(median(rate_deltas))
            << ",\"prefix_comparable_pairs\":" << comparable << ",\"prefix_equal_pairs\":" << equal
            << ",\"prefix_missing_pairs\":" << pair_savings.size() - comparable << "}\n";
  if (!std::cout)
    return failure("cannot write benchmark output", ErrorCode::io);
  return {};
}
} // namespace
int main(int argc, char** argv) {
  auto o = options(argc, argv);
  if (!o) {
    std::cerr << "http_cache: " << o.error().message << '\n';
    return 1;
  }
  if (o->a.empty())
    return 0;
  auto s = run(*o);
  if (!s) {
    std::cerr << "http_cache: " << s.error().message << '\n';
    return 1;
  }
  return 0;
}
