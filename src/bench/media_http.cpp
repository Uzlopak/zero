#include "bench/media_http.hpp"
#include "serve/json.hpp"
#include <cmath>
#include <curl/curl.h>
#include <memory>

namespace zero::media {
std::string quote(std::string_view text) {
  return serve::json_quote(text);
}

[[nodiscard]] Result<std::string> origin(std::string_view url) {
  if ((!url.starts_with("http://") && !url.starts_with("https://")) ||
      url.find_first_of("@?#\\ \r\n\t") != url.npos || url.contains('\0'))
    return failure("expected an HTTP(S) server origin or /v1 URL");
  auto start = url.find("://") + 3;
  auto path = url.find('/', start);
  auto host = url.substr(start, path - start);
  if (host.empty() || host.front() == ':')
    return failure("missing host");
  if (path != url.npos) {
    auto suffix = url.substr(path);
    if (suffix != "/" && suffix != "/v1" && suffix != "/v1/")
      return failure("invalid server URL path");
  }
  return std::string(url.substr(0, path));
}

namespace {
size_t receive(char* data, size_t width, size_t count, void* context) {
  auto& result = *static_cast<std::string*>(context);
  const size_t bytes = width * count;
  if (bytes > 64 * 1024 * 1024 - result.size())
    return 0;
  result.append(data, bytes);
  return bytes;
}
} // namespace
[[nodiscard]] Result<Response> request(std::string_view url, std::string_view api_key, double timeout_seconds,
                         std::string_view body, std::string_view content_type) {
  static const auto initialized = curl_global_init(CURL_GLOBAL_DEFAULT);
  if (initialized != CURLE_OK)
    return failure("cannot initialize libcurl");
  if (!std::isfinite(timeout_seconds) || timeout_seconds <= 0 || timeout_seconds > 2147483 ||
      api_key.find_first_of("\r\n") != api_key.npos || api_key.contains('\0') ||
      content_type.find_first_of("\r\n") != content_type.npos || content_type.contains('\0') ||
      url.contains('\0'))
    return failure("invalid request parameters");
  std::unique_ptr<CURL, decltype(&curl_easy_cleanup)> client(curl_easy_init(), curl_easy_cleanup);
  if (!client)
    return failure("cannot create HTTP client");
  std::unique_ptr<curl_slist, decltype(&curl_slist_free_all)> headers(nullptr, curl_slist_free_all);
  auto header = [&](const std::string& value) -> Status {
    auto* list = curl_slist_append(headers.get(), value.c_str());
    if (!list)
      return failure("cannot allocate HTTP header");
    headers.release();
    headers.reset(list);
    return {};
  };
  if (!api_key.empty())
    ZERO_CHECK(header("Authorization: Bearer " + std::string(api_key)));
  if (!content_type.empty())
    ZERO_CHECK(header("Content-Type: " + std::string(content_type)));
  ZERO_CHECK(header("Expect:"));
  Response reply{};
  auto set = [&](CURLoption option, auto value) {
    return curl_easy_setopt(client.get(), option, value) == CURLE_OK;
  };
  const std::string endpoint(url);
  if (!set(CURLOPT_URL, endpoint.c_str()) || !set(CURLOPT_PROTOCOLS_STR, "http,https") ||
      !set(CURLOPT_NOSIGNAL, 1L) || !set(CURLOPT_PROXY, "") || !set(CURLOPT_HTTPHEADER, headers.get()) ||
      !set(CURLOPT_TIMEOUT_MS, static_cast<long>(std::ceil(timeout_seconds * 1000))) ||
      !set(CURLOPT_WRITEFUNCTION, receive) || !set(CURLOPT_WRITEDATA, &reply.body) ||
      (!content_type.empty() && (!set(CURLOPT_POSTFIELDSIZE_LARGE, static_cast<curl_off_t>(body.size())) ||
                                 !set(CURLOPT_POSTFIELDS, body.empty() ? "" : body.data()))))
    return failure("cannot configure HTTP client");
  auto rc = curl_easy_perform(client.get());
  if (rc != CURLE_OK)
    return failure(curl_easy_strerror(rc), ErrorCode::io);
  long status = 0;
  if (curl_easy_getinfo(client.get(), CURLINFO_RESPONSE_CODE, &status) != CURLE_OK)
    return failure("missing HTTP status");
  reply.status = static_cast<int>(status);
  return reply;
}
} // namespace zero::media
