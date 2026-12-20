#pragma once
#include "core/status.hpp"

namespace zero::media {
struct Response {
  int status;
  std::string body;
};
[[nodiscard]] Result<Response> request(std::string_view url, std::string_view api_key, double timeout_seconds,
                                       std::string_view body = {}, std::string_view content_type = {});
[[nodiscard]] Result<std::string> origin(std::string_view url);
std::string quote(std::string_view text);
} // namespace zero::media
