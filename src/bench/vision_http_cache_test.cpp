#include "bench/media_test.hpp"
#include "core/test_support.hpp"
#include "serve/http.hpp"
#include <simdjson.h>
#include <array>
#include <algorithm>
#include <cmath>
#include <map>
#include <fstream>
#include <iterator>
#include <mutex>
#include <set>
#include <sstream>
#include <vector>

namespace {
using namespace zero;
using namespace zero::serve;
struct Server {
  std::mutex mutex;
  std::vector<std::array<std::string, 3>> seen;
  std::vector<std::string> prompts;
  bool wrong = false;
  size_t sequence_count() const { return 2; }
  void handle(const HttpCall& call, Responder& out) {
    if (call.path == "/props") {
      (void)out.send(200, "application/json", R"({"modalities":{"vision":true},"total_slots":2})");
      return;
    }
    if (call.path == "/requests") {
      std::lock_guard lock(mutex);
      std::string body = "[";
      for (size_t i = 0; i < seen.size(); ++i)
        body += (i ? "," : "") + std::string("{\"request_id\":\"chatcmpl-") + std::to_string(i) +
                "\",\"queue_ms\":4.5,\"wait_ms\":8}";
      (void)out.send(200, "application/json", body + "]");
      return;
    }
    if (call.path != "/v1/chat/completions") {
      (void)out.send(404, "application/json", "{}");
      return;
    }
    simdjson::dom::parser parser;
    simdjson::dom::element doc;
    simdjson::dom::array content;
    if (parser.parse(call.body).get(doc) || doc.at_pointer("/messages/0/content").get(content)) {
      test_require(false, "request JSON");
      return;
    }
    std::string_view first_type, prompt;
    test_require(!doc.at_pointer("/messages/0/content/0/type").get(first_type) && first_type == "text" &&
                     !doc.at_pointer("/messages/0/content/0/text").get(prompt),
                 "request text precedes all images");
    std::array<std::string, 3> images;
    size_t n = 0;
    for (auto part : content) {
      std::string_view kind;
      test_require(!part["type"].get(kind), "content type");
      if (kind == "image_url") {
        std::string_view url;
        test_require(n < 3 && !part["image_url"]["url"].get(url), "image URL");
        images[n++] = url;
      }
    }
    test_require(n == 3, "three images");
    size_t id;
    bool bad, primed;
    {
      std::lock_guard lock(mutex);
      id = seen.size();
      primed = !seen.empty() && images[0] == seen[0][0];
      seen.push_back(std::move(images));
      prompts.emplace_back(prompt);
      bad = wrong;
    }
    const auto worker = prompt.starts_with("Request ") ? prompt.substr(13, 4) : "prime";
    std::string timings = worker == "0001" && !primed
                              ? "{}"
                              : "{\"cache_n\":" + std::to_string(worker == "0002" ? (primed ? 3 : 2) : 0) + "}";
    const std::string body =
        "{\"id\":\"chatcmpl-" + std::to_string(id) + "\",\"choices\":[{\"message\":{\"content\":\"" +
        (bad ? "wrong" : "red blue red") +
        "\"}}],\"usage\":{\"prompt_tokens\":30,\"completion_tokens\":3},\"timings\":" + timings + "}";
    (void)out.send(200, "application/json", body);
  }
};
std::string decode(std::string_view url) {
  constexpr std::string_view alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  const auto comma = url.find(',');
  test_require(comma != url.npos, "data URL");
  std::string out;
  unsigned bits = 0;
  int pending = 0;
  for (char c : url.substr(comma + 1)) {
    if (c == '=') break;
    const auto n = alphabet.find(c);
    test_require(n != alphabet.npos, "base64");
    bits = (bits << 6) | unsigned(n);
    pending += 6;
    if (pending >= 8) {
      pending -= 8;
      out.push_back(char((bits >> pending) & 255));
    }
  }
  return out;
}
std::string original_png(std::string data) {
  test_require(data.size() >= 8, "PNG signature");
  std::string result = data.substr(0, 8);
  for (size_t at = 8; at < data.size();) {
    test_require(data.size() - at >= 12, "PNG chunk header");
    const auto* p = reinterpret_cast<const unsigned char*>(data.data() + at);
    size_t n = (size_t(p[0]) << 24) | (size_t(p[1]) << 16) | (size_t(p[2]) << 8) | size_t(p[3]);
    test_require(n <= data.size() - at - 12, "PNG chunk length");
    const auto chunk = std::string_view(data).substr(at, n + 12);
    if (chunk.substr(4, 4) != "tEXt" || !chunk.substr(8, n).starts_with(std::string_view("zero-benchmark\0", 15)))
      result += chunk;
    at += n + 12;
  }
  return result;
}
std::string read(const char* path) {
  std::ifstream in(path, std::ios::binary);
  test_require(bool(in), "open PNG fixture");
  return {std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>()};
}
} // namespace
int main() {
  Server api;
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  const auto invoke = [&] {
    return media_test::run({MEDIA_TOOL_PATH, "--url", "http://127.0.0.1:" + std::to_string(server->port()),
                            "--image-a", "tests/vision/red.png", "--image-b", "tests/vision/blue.png", "--rounds",
                            "2", "--concurrency", "3", "--max-tokens", "8"});
  };
  auto result = invoke();
  test_require(result.code == 0, result.err);
  std::istringstream lines(result.out);
  std::string line;
  struct Sample {
    uint64_t start, finish;
    double latency;
  };
  using Key = std::pair<int64_t, int64_t>;
  std::map<Key, Sample> fresh_samples, cached_samples;
  struct Wave {
    uint64_t start, finish;
    int64_t maximum;
    double rate;
  };
  std::map<std::pair<int64_t, std::string>, Wave> waves;
  unsigned samples = 0, pairs = 0, wave_pairs = 0, paired_summaries = 0;
  std::vector<double> savings, wave_savings, rate_deltas;
  bool queued = false;
  std::set<std::string> fresh, cached;
  while (std::getline(lines, line)) {
    simdjson::dom::parser parser;
    simdjson::dom::element row;
    std::string_view type;
    test_require(!parser.parse(line).get(row) && !row["type"].get(type), "output JSONL");
    if (type == "summary") {
      bool observed = false;
      int64_t positive = 0, count = 0;
      std::string_view kind;
      test_require(!row["case"].get(kind) && !row["queue_observed"].get(observed) &&
                       !row["prefix_cache_positive_samples"].get(positive) &&
                       !row["prefix_cache_samples"].get(count) && positive == 2 &&
                       count == (kind == "fresh" ? 4 : 6),
                   "queue and prefix evidence");
      queued |= observed;
    } else if (type == "wave") {
      int64_t round = 0, count = 0, maximum = 0;
      uint64_t start = 0, finish = 0;
      double wall = 0, rate = 0;
      std::string_view kind;
      test_require(!row["round"].get(round) && !row["case"].get(kind) && !row["requests"].get(count) &&
                       !row["started_ns"].get(start) && !row["finished_ns"].get(finish) &&
                       !row["wall_ms"].get(wall) && !row["max_simultaneous_requests"].get(maximum) &&
                       !row["requests_per_second"].get(rate) && count == 3,
                   "wave fields");
      test_require(waves.emplace(std::pair{round, std::string(kind)}, Wave{start, finish, maximum, rate}).second,
                   "unique wave key");
      test_require(std::abs(wall - double(finish - start) / 1e6) < 1e-6, "wave wall time");
    } else if (type == "pair") {
      ++pairs;
      int64_t round = 0, worker = 0;
      double f = 0, c = 0, saving = 0;
      test_require(!row["round"].get(round) && !row["worker"].get(worker) && !row["fresh_latency_ms"].get(f) &&
                       !row["cached_latency_ms"].get(c) && !row["latency_saving_ms"].get(saving),
                   "pair fields");
      auto key = Key{round, worker};
      auto fi = fresh_samples.find(key), ci = cached_samples.find(key);
      test_require(fi != fresh_samples.end() && ci != cached_samples.end(), "pair references existing samples");
      test_require(std::abs(f - fi->second.latency) < 1e-6 && std::abs(c - ci->second.latency) < 1e-6 &&
                       std::abs(saving - (f - c)) < 1e-6,
                   "correctly paired latencies");
      savings.push_back(saving);
      int64_t cached_prefix = 0;
      test_require(!row["cached_prefix_cached_tokens"].get(cached_prefix) &&
                       cached_prefix == (worker == 2 ? 3 : 0),
                   "cached prefix value");
      if (worker == 1)
        test_require(row["prefix_equal"].is_null() && row["fresh_prefix_cached_tokens"].is_null(),
                     "missing prefix remains unknown");
      else {
        bool equal = false;
        int64_t fresh_prefix = 0;
        test_require(!row["prefix_equal"].get(equal) && equal == (worker == 0) &&
                         !row["fresh_prefix_cached_tokens"].get(fresh_prefix) &&
                         fresh_prefix == (worker == 2 ? 2 : 0),
                     "observed prefix equality");
      }
    } else if (type == "wave_pair") {
      ++wave_pairs;
      int64_t round = 0;
      double fresh_wall = 0, cached_wall = 0, saving = 0, fresh_rate = 0, cached_rate = 0, delta = 0;
      test_require(!row["round"].get(round) && !row["fresh_wall_ms"].get(fresh_wall) &&
                       !row["cached_wall_ms"].get(cached_wall) && !row["wall_saving_ms"].get(saving) &&
                       !row["fresh_requests_per_second"].get(fresh_rate) &&
                       !row["cached_requests_per_second"].get(cached_rate) &&
                       !row["requests_per_second_delta"].get(delta),
                   "wave pair fields");
      wave_savings.push_back(saving);
      rate_deltas.push_back(delta);
      auto fi = waves.find({round, "fresh"}), ci = waves.find({round, "cached"});
      test_require(fi != waves.end() && ci != waves.end(), "wave pair references existing waves");
      const auto& f = fi->second;
      const auto& c = ci->second;
      test_require(std::abs(fresh_wall - double(f.finish - f.start) / 1e6) < 1e-6 &&
                       std::abs(cached_wall - double(c.finish - c.start) / 1e6) < 1e-6 &&
                       std::abs(saving - (fresh_wall - cached_wall)) < 1e-6 &&
                       std::abs(fresh_rate - f.rate) < 1e-6 && std::abs(cached_rate - c.rate) < 1e-6 &&
                       std::abs(delta - (cached_rate - fresh_rate)) < 1e-6,
                   "wave pairing");
    } else if (type == "paired_summary") {
      ++paired_summaries;
      int64_t total = 0, comparable = 0, equal = 0, missing = 0;
      test_require(!row["n"].get(total) && !row["prefix_comparable_pairs"].get(comparable) &&
                       !row["prefix_equal_pairs"].get(equal) && !row["prefix_missing_pairs"].get(missing) &&
                       total == 6 && comparable == 4 && equal == 2 && missing == 2,
                   "paired prefix summary");
      double latency = 0, wave = 0, rate = 0;
      test_require(!row["median_latency_saving_ms"].get(latency) && !row["median_wave_wall_saving_ms"].get(wave) &&
                       !row["median_requests_per_second_delta"].get(rate),
                   "paired medians");
      const auto median = [](std::vector<double> values) {
        std::sort(values.begin(), values.end());
        return (values[values.size() / 2 - 1] + values[values.size() / 2]) / 2;
      };
      test_require(savings.size() == 6 && wave_savings.size() == 2 && rate_deltas.size() == 2 &&
                       std::abs(latency - median(savings)) < 1e-6 &&
                       std::abs(wave - median(wave_savings)) < 1e-6 && std::abs(rate - median(rate_deltas)) < 1e-6,
                   "paired median calculations");
    }
    if (type != "sample") continue;
    ++samples;
    std::string_view kind, hash;
    int64_t round = 0, worker = 0;
    uint64_t start = 0, finish = 0;
    double queue = 0, latency = 0;
    test_require(!row["case"].get(kind) && !row.at_pointer("/images/0").get(hash) && !row["round"].get(round) &&
                     !row["worker"].get(worker) && !row["started_ns"].get(start) &&
                     !row["finished_ns"].get(finish) && !row["latency_ms"].get(latency),
                 "sample case, timing and identity");
    test_require(row["projection_cache_observation"].is_null(), "no invented projection observation");
    test_require(!row["queue_ms"].get(queue) && queue == 4.5 && finish >= start && latency >= 0,
                 "observed timings");
    auto& table = kind == "fresh" ? fresh_samples : cached_samples;
    test_require(table.emplace(Key{round, worker}, Sample{start, finish, latency}).second, "unique sample key");
    (kind == "fresh" ? fresh : cached).insert(std::string(hash));
  }
  test_require(samples == 12 && pairs == 6 && wave_pairs == 2 && paired_summaries == 1 && waves.size() == 4 &&
                   queued && fresh.size() == 6 && cached.size() == 1,
               "paired wave evidence");
  for (const auto& [key, wave] : waves) {
    std::vector<std::pair<uint64_t, int>> events;
    const auto& table = key.second == "fresh" ? fresh_samples : cached_samples;
    uint64_t start = UINT64_MAX, finish = 0;
    for (int worker = 0; worker < 3; ++worker) {
      auto item = table.find({key.first, worker});
      test_require(item != table.end(), "wave references existing sample");
      const auto& sample = item->second;
      start = std::min(start, sample.start);
      finish = std::max(finish, sample.finish);
      events.emplace_back(sample.start, 1);
      events.emplace_back(sample.finish, -1);
    }
    std::sort(events.begin(), events.end());
    int active = 0, maximum = 0;
    for (auto [time, delta] : events) {
      (void)time;
      active += delta;
      maximum = std::max(maximum, active);
    }
    test_require(wave.start == start && wave.finish == finish && wave.maximum == maximum &&
                     std::abs(wave.rate - 3e9 / double(finish - start)) < 1e-6,
                 "wave overlap and throughput from sample timestamps");
  }
  {
    std::lock_guard lock(api.mutex);
    test_require(api.seen.size() == 15, "two waves and priming");
    for (const auto& images : api.seen)
      test_require(images[0] == images[2] && images[0] != images[1], "duplicate image identity");
    std::set<std::string> worker_prompts;
    for (const auto& prompt : api.prompts)
      if (prompt.starts_with("Request ")) worker_prompts.insert(prompt);
    test_require(worker_prompts.size() == 6, "paired requests use distinct per-worker prefixes");
    test_require(original_png(decode(api.seen[0][0])) == read("tests/vision/red.png") &&
                     original_png(decode(api.seen[0][1])) == read("tests/vision/blue.png"),
                 "only PNG metadata changed");
    api.wrong = true;
  }
  result = invoke();
  test_require(result.code != 0 && result.err.contains("unexpected answer"), "wrong answer rejected");
  media_test::TempDir tmp;
  auto corrupt = read("tests/vision/red.png");
  test_require(corrupt.size() > 20, "PNG fixture length");
  corrupt[20] ^= 1;
  media_test::write(tmp.path + "/corrupt.png", corrupt);
  const auto invalid = [&](std::string_view a, std::string_view b, const char* concurrency) {
    return media_test::run({MEDIA_TOOL_PATH, "--url", "http://127.0.0.1:" + std::to_string(server->port()),
                            "--image-a", std::string(a), "--image-b", std::string(b), "--rounds", "1",
                            "--concurrency", concurrency});
  };
  result = invalid(tmp.path + "/corrupt.png", "tests/vision/blue.png", "3");
  test_require(result.code != 0 && result.err.contains("CRC"), "PNG CRC rejected");
  result = invalid("tests/vision/red.png", "tests/vision/red.png", "3");
  test_require(result.code != 0 && result.err.contains("different"), "identical images rejected");
  result = invalid("tests/vision/red.png", "tests/vision/blue.png", "2");
  test_require(result.code != 0 && result.err.contains("exceed"), "insufficient concurrency rejected");
}
