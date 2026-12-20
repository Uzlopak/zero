#include "bench/media_test.hpp"
#include "core/test_support.hpp"
#include "serve/http.hpp"
#include <simdjson.h>
#include <atomic>
#include <mutex>
#include <string>
#include <vector>

namespace {
using namespace zero;
using namespace zero::serve;
using namespace zero::media_test;
constexpr auto prefix =
    R"({"schema_version":1,"model":"/models/qwen.gguf","model_name":"Qwen4-35B-A3B","architecture":"qwen4exp","results":[{"test":"pp32","samples":[{"seconds":1,"tokens_per_second":32}]}],"runtime":)";
constexpr auto valid = R"({"profiling":false,"max_expert_cache_slots_per_layer":0,"expert_cache_file":null})";
constexpr auto good = "# TYPE zero_experts_loaded gauge\nzero_experts_loaded 10240\n# TYPE "
                      "zero_expert_cache_loads_total counter\nzero_expert_cache_loads_total 0\n";
struct Server {
  std::string metrics = good, auth;
  std::atomic<int> status{200};
  std::mutex mutex;
  void set_metrics(std::string value) {
    std::lock_guard lock(mutex);
    metrics = std::move(value);
  }
  std::string get_auth() {
    std::lock_guard lock(mutex);
    return auth;
  }
  size_t sequence_count() const { return 2; }
  void handle(const HttpCall& call, Responder& out) {
    std::lock_guard lock(mutex);
    auth = call.authorization;
    out.send(call.path == "/metrics" ? status.load() : 404, "text/plain", metrics);
  }
};
} // namespace
int main() {
  using namespace zero;
  using namespace zero::media_test;
  TempDir tmp;
  const auto path = tmp.path + "/bench.json";
  Server api;
  auto server = test_value(serve::HttpServer::start(api, "127.0.0.1", 0));
  const std::string url = "http://127.0.0.1:" + std::to_string(server->port()) + "/v1";
  const auto bench = [&](std::string_view runtime) {
    write(path, std::string(prefix) + std::string(runtime) + "}");
  };
  const auto check = [&] {
    return run({MEDIA_TOOL_PATH, "--bench-json", path, "--url", url, "--api-key",
                "secret"});
  };
  bench(valid);
  auto ok = check();
  test_require(ok.code == 0, ok.err);
  test_require(api.get_auth() == "Bearer secret", "preflight sends authorization");
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  test_require(!parser.parse(ok.out).get(root), "preflight returns JSON");
  bool passed = false;
  uint64_t loaded = 0, loads = 1;
  std::string_view sha;
  test_require(!root["passed"].get(passed) && passed &&
                   !root.at_pointer("/metrics/zero_experts_loaded").get(loaded) && loaded == 10240 &&
                   !root.at_pointer("/metrics/zero_expert_cache_loads_total").get(loads) && !loads &&
                   !root.at_pointer("/bench/sha256").get(sha) && sha.size() == 64,
               "valid residency evidence");
  for (const auto* runtime :
       {R"({"profiling":true,"max_expert_cache_slots_per_layer":0,"expert_cache_file":null})",
        R"({"profiling":false,"max_expert_cache_slots_per_layer":0})",
        R"({"profiling":false,"max_expert_cache_slots_per_layer":false,"expert_cache_file":null})",
        R"({"profiling":false,"max_expert_cache_slots_per_layer":1,"expert_cache_file":null})",
        R"({"profiling":false,"max_expert_cache_slots_per_layer":0,"expert_cache_file":"weights"})"}) {
    bench(runtime);
    test_require(check().code != 0, "invalid runtime rejected");
  }
  for (
      const auto* content :
      {R"({"runtime":{}})", R"({"runtime":{},"runtime":{}})",
       R"({"schema_version":1,"model":"x","model_name":"Other","architecture":"qwen4exp","results":[]})",
       R"({"schema_version":1,"model":"x","model_name":"Qwen4-35B-A3B","architecture":"other","results":[]})",
       R"({"schema_version":1,"model":"x","model_name":"Qwen4-35B-A3B","architecture":"qwen4exp","results":[]})",
       R"({"schema_version":1,"model":"x","model_name":"Qwen4-35B-A3B","architecture":"qwen4exp","results":[{"test":"pp32","samples":[]}]})"}) {
    write(path, content);
    test_require(check().code != 0, "invalid bench rejected");
  }
  bench(valid);
  auto oversized = std::string(prefix) + valid + "}";
  const auto number = oversized.find("\"seconds\":1");
  test_require(number != std::string::npos, "sample fixture");
  oversized.replace(number, std::string("\"seconds\":1").size(), "\"seconds\":" + std::string(400, '9'));
  write(path, oversized);
  auto overflow = check();
  test_require(overflow.code != 0 && overflow.out.contains("\"passed\": false"),
               "oversized sample fails with JSON evidence");
  bench(valid);
  api.set_metrics("zero_experts_loaded 1.024e+4\nzero_expert_cache_loads_total -0.0\n");
  test_require(check().code == 0, "exact exponent and decimal metrics");
  for (const auto* metrics :
       {"", "zero_experts_loaded 10239\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded 10240\nzero_expert_cache_loads_total 1\n",
        "zero_experts_loaded 10240\nzero_experts_loaded 10240\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded{model=\"other\"} 10240\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded NaN\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded 10240.0000000000001\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded 10240\nzero_expert_cache_loads_total 1e-500\n",
        "zero_experts_loaded 10240\nzero_expert_cache_loads_total 0e+-1\n",
        "zero_experts_loaded 10_240\nzero_expert_cache_loads_total 0\n",
        "zero_experts_loaded 10240\nzero_expert_cache_loads_total 0_0\n"}) {
    api.set_metrics(metrics);
    test_require(check().code != 0, "invalid metrics rejected");
  }
  api.set_metrics(good);
  api.status = 503;
  test_require(check().code != 0, "HTTP failure rejected");
}
