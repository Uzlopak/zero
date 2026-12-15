#include "serve/metrics.hpp"
#include "serve/json.hpp"

#include <format>
#include <vector>

namespace zero::serve {
std::string Metrics::requests_json() const {
  // Release the metrics lock before formatting so polling never holds up a
  // completing request for the duration of a full history serialization.
  std::vector<Recent> rows;
  {
    const std::lock_guard lock(mutex_);
    rows.assign(recent_.begin(), recent_.end());
  }
  std::string result = "[";
  for (const auto& row : rows) {
    if (result.size() > 1) result += ',';
    result += std::format(R"({{"request_id":{},"finish_reason":{},"finished_ms":{},)"
                          R"("prompt_tokens":{},"cached_tokens":{},"completion_tokens":{},)"
                          R"("prefill_tps":{:.3f},"decode_tps":{:.3f},"wait_ms":{:.3f},"duration_ms":{:.3f}}})",
                          json_quote(row.id), json_quote(row.reason), row.finished_ms,
                          row.prompt, row.cached, row.generated, row.prefill, row.decode, row.wait_ms, row.duration_ms);
  }
  return result + "]";
}
}
