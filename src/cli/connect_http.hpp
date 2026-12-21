#pragma once
#include "cli/connect_apps.hpp"
#include "core/status.hpp"

#include <string>
#include <string_view>
#include <vector>

namespace zero::cli {
struct ServerInfo {
  std::string model;
  uint32_t context = 0;
  bool vision = false;
};
struct HttpReply {
  int status = 0;
  std::string body;
};
struct CheckResult {
  std::string name, detail;
  bool ok = false;
  double seconds = 0;
};

[[nodiscard]] Result<HttpReply> http_request(std::string_view url, std::string_view key,
                                             std::string_view body = {}, std::string_view content_type = {},
                                             int timeout_seconds = 10);
[[nodiscard]] Result<ServerInfo> query_server(const ConnectTarget& target);
std::vector<CheckResult> run_checks(std::string_view wire, const ConnectTarget& target);
}
