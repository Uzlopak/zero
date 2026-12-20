#include "bench/media_http.hpp"
#include "core/file_read.hpp"
#include <algorithm>
#include <cmath>
#include <ctime>
#include <filesystem>
#include <format>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <openssl/sha.h>
#include <set>
#include <simdjson.h>
#include <sstream>

namespace {
using namespace zero;
using media::quote;
using namespace simdjson::dom;

bool unique_keys(element e) {
  if (e.is_object()) {
    std::set<std::string_view> keys;
    object obj;
    if (e.get(obj))
      return false;
    for (auto [key, value] : obj)
      if (!keys.insert(key).second || !unique_keys(value))
        return false;
  } else if (e.is_array()) {
    array items;
    if (e.get(items))
      return false;
    for (auto value : items)
      if (!unique_keys(value))
        return false;
  }
  return true;
}
bool digits(std::string_view s) {
  return !s.empty() && s.find_first_not_of("0123456789") == s.npos;
}
bool test_name(std::string_view s) {
  if (s.starts_with("pp") || s.starts_with("tg"))
    return digits(s.substr(2));
  auto comma = s.find(',');
  return s.starts_with("pg") && comma != s.npos && digits(s.substr(2, comma - 2)) &&
         digits(s.substr(comma + 1));
}
[[nodiscard]] Result<std::string> report(const std::string& path) {
  std::ifstream in(path, std::ios::binary);
  ZERO_ASSIGN(data, read_text(in, path));
  parser p;
  element root;
  int64_t schema, slots;
  bool profiling;
  std::string_view model, name, arch;
  array results;
  if (p.parse(data).get(root) || !unique_keys(root) || root["schema_version"].get(schema) || schema != 1 ||
      root["model"].get(model) || model.empty() || root["model_name"].get(name) ||
      root["architecture"].get(arch) || arch != "qwen4exp" || root["results"].get(results) || !results.size())
    return failure("invalid zero bench report");
  std::string lower(name);
  for (auto& c : lower)
    if (c >= 'A' && c <= 'Z')
      c = char(c + 32);
  if (!lower.contains("qwen4-35b-a3b"))
    return failure("expected Qwen4-35B-A3B");
  std::string tests;
  for (auto result : results) {
    std::string_view test;
    array samples;
    if (result["test"].get(test) || !test_name(test) || result["samples"].get(samples) || !samples.size())
      return failure("expected measured zero bench results");
    for (auto sample : samples)
      for (auto field : {"seconds", "tokens_per_second"}) {
        double value;
        if (sample[field].get(value) || !std::isfinite(value) || value <= 0)
          return failure("invalid sample");
      }
    if (!tests.empty())
      tests += ',';
    tests += quote(test);
  }
  auto runtime = root["runtime"];
  element file;
  if (runtime["max_expert_cache_slots_per_layer"].get(slots) || slots ||
      runtime["expert_cache_file"].get(file) || !file.is_null() || runtime["profiling"].get(profiling) ||
      profiling)
    return failure("expected resident experts with profiling disabled");
  unsigned char digest[SHA256_DIGEST_LENGTH];
  SHA256(reinterpret_cast<const unsigned char*>(data.data()), data.size(), digest);
  std::string sha;
  for (auto byte : digest)
    sha += std::format("{:02x}", byte);
  std::error_code ec;
  auto absolute = std::filesystem::canonical(path, ec);
  if (ec)
    return failure("cannot resolve report path");
  return R"({"path":)" + quote(absolute.string()) + R"(,"sha256":)" + quote(sha) + R"(,"model":)" +
         quote(model) + R"(,"model_name":)" + quote(name) + R"(,"architecture":)" + quote(arch) +
         R"(,"tests":[)" + tests +
         R"(],"runtime":{"max_expert_cache_slots_per_layer":0,"expert_cache_file":null,"profiling":false}})";
}

// Compare exact decimal values so a rounded 10240.0000000000001 cannot pass.
bool exact_metric(std::string_view value, bool loaded) {
  if (value.starts_with('-') && loaded)
    return false;
  if (value.starts_with('+') || value.starts_with('-'))
    value.remove_prefix(1);
  auto e = value.find_first_of("eE");
  int exponent = 0;
  if (e != value.npos) {
    auto part = value.substr(e + 1);
    if (part.starts_with('+')) {
      part.remove_prefix(1);
      if (!digits(part)) return false;
    }
    auto n = parse_number<int>(part, "exponent");
    if (!n)
      return false;
    exponent = *n;
    value = value.substr(0, e);
  }
  std::string text(value);
  auto dot = text.find('.');
  if (dot == text.npos)
    dot = text.size();
  else
    text.erase(dot, 1);
  if (!digits(text))
    return false;
  auto first = text.find_first_not_of('0');
  if (!loaded)
    return first == text.npos;
  return first != text.npos && int64_t(dot) - int64_t(first) + exponent == 5 &&
         text.substr(first, text.find_last_not_of('0') - first + 1) == "1024";
}

[[nodiscard]] Status metrics(const std::string& text) {
  std::istringstream input(text);
  std::set<std::string> seen;
  for (std::string line; std::getline(input, line);) {
    std::istringstream fields(line);
    std::string key, value, extra;
    if (!(fields >> key))
      continue;
    for (const std::string name : {"zero_experts_loaded", "zero_expert_cache_loads_total"}) {
      if (key != name && !key.starts_with(name + "{"))
        continue;
      if (name != key || !seen.insert(key).second || !(fields >> value) || fields >> extra ||
          !exact_metric(value, key == "zero_experts_loaded"))
        return failure("invalid or ambiguous metric " + name);
    }
  }
  if (seen.size() != 2)
    return failure("missing expert metrics");
  return {};
}
[[nodiscard]] Status check(int argc, char** argv) {
  std::string path, url, key;
  double timeout = 10;
  for (int i = 1; i < argc; i += 2) {
    if (i + 1 == argc)
      return failure("missing flag value");
    std::string_view flag(argv[i]);
    if (flag == "--bench-json")
      path = argv[i + 1];
    else if (flag == "--url")
      url = argv[i + 1];
    else if (flag == "--api-key")
      key = argv[i + 1];
    else if (flag == "--timeout") {
      ZERO_ASSIGN(n, parse_number<double>(argv[i + 1], flag));
      if (!(n > 0 && n <= 300))
        return failure("timeout must be in (0, 300]");
      timeout = n;
    } else
      return failure("unexpected flag");
  }
  ZERO_ASSIGN(bench, report(path));
  ZERO_ASSIGN(base, media::origin(url));
  const auto endpoint = base + "/metrics";
  ZERO_ASSIGN(reply, media::request(endpoint, key, timeout));
  if (reply.status != 200)
    return failure("metrics HTTP " + std::to_string(reply.status));
  ZERO_CHECK(metrics(reply.body));
  const auto now = std::time(nullptr);
  std::tm utc{};
  gmtime_r(&now, &utc);
  std::cout
      << R"({"passed": true,"checked_at_utc":")" << std::put_time(&utc, "%FT%TZ") << R"(","bench":)" << bench
      << R"(,"metrics_url":)" << quote(endpoint)
      << R"(,"metrics":{"zero_experts_loaded":10240,"zero_expert_cache_loads_total":0},)"
      << R"("scope":"Bench JSON and server metrics are separate evidence. Model identity and continued residency are unverified."})"
      << '\n';
  return {};
}
} // namespace
int main(int argc, char** argv) {
  auto result = check(argc, argv);
  if (result)
    return 0;
  std::cerr << result.error().message << '\n';
  std::cout << R"({"passed": false,"error":)" << zero::media::quote(result.error().message) << "}\n";
  return 1;
}
