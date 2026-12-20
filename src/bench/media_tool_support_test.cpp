#include "bench/media_http.hpp"
#include "bench/media_process.hpp"
#include "core/test_support.hpp"
#include "serve/http.hpp"
#include <simdjson.h>
#include <atomic>
#include <csignal>
#include <cstdlib>
#include <iostream>
#include <limits>

namespace {
using namespace zero;
using namespace zero::serve;
struct Server {
  std::atomic<unsigned> calls{0};
  size_t sequence_count() const { return 1; }
  void handle(const HttpCall& request, Responder& response) {
    ++calls;
    if (request.path == "/v1/status") {
      test_require(request.method == "GET" && request.authorization == "Bearer secret",
                   "GET method and authorization");
      (void)response.send(429, "text/plain", "busy");
    } else if (request.path == "/v1/echo") {
      test_require(request.method == "POST" && request.authorization == "Bearer secret" &&
                       request.content_type == "application/octet-stream",
                   "POST method and headers");
      (void)response.send(201, "application/octet-stream", request.body);
    } else {
      (void)response.send(404, "text/plain", "missing");
    }
  }
};
int child(int argc, char** argv) {
  if (argc != 4 || std::string_view(argv[1]) != "child") return 2;
  if (std::string_view(argv[2]) == "signal") {
    std::raise(SIGTERM);
    return 3;
  }
  const auto* inherited = std::getenv("ZERO_MEDIA_SUPPORT_INHERITED");
  const auto* override = std::getenv("ZERO_MEDIA_SUPPORT_OVERRIDE");
  if (!inherited || !override) return 4;
  std::cout << argv[2] << '\n' << argv[3] << '\n' << inherited << '\n' << override;
  std::cerr << "child stderr";
  return 7;
}
void processes(const char* executable) {
  test_require(::setenv("ZERO_MEDIA_SUPPORT_INHERITED", "inherited value", 1) == 0 &&
                   ::setenv("ZERO_MEDIA_SUPPORT_OVERRIDE", "original", 1) == 0,
               "set child environment");
  const std::string literal = R"(literal ; $(touch /not/a/command) $HOME * 'quoted')";
  auto result = test_value(media::run({executable, "child", literal, "two words\nnext"},
                                      {{"ZERO_MEDIA_SUPPORT_OVERRIDE", "overridden"}}));
  test_require(result.code == 7 && result.err == "child stderr" &&
                   result.out == literal + "\ntwo words\nnext\ninherited value\noverridden",
               "argv is literal, environment inherited and overridden, output and exit captured");
  test_require(std::string_view(std::getenv("ZERO_MEDIA_SUPPORT_OVERRIDE")) == "original",
               "child override does not modify parent");
  result = test_value(media::run({executable, "child", "plain", "input"}));
  test_require(result.code == 7 && result.out == "plain\ninput\ninherited value\noriginal",
               "environment inherited without overrides");
  result = test_value(media::run({executable, "child", "signal", "ignored"}));
  test_require(result.code == 128 + SIGTERM, "signal termination reported");
  test_require(!media::run({}) && !media::run({""}) &&
                   !media::run({"/definitely/nonexistent/zero-media-executable"}),
               "missing executable rejected");
  test_require(::unsetenv("ZERO_MEDIA_SUPPORT_INHERITED") == 0 && ::unsetenv("ZERO_MEDIA_SUPPORT_OVERRIDE") == 0,
               "clear child environment");
}
void origins() {
  for (auto suffix : {"", "/", "/v1", "/v1/"})
    test_require(test_value(media::origin(std::string("http://localhost:1234") + suffix)) ==
                     "http://localhost:1234",
                 "accepted origin normalization");
  test_require(test_value(media::origin("https://[::1]:8080/v1/")) == "https://[::1]:8080", "HTTPS IPv6 origin");
  for (auto url : {"http://user:pass@localhost/v1", "http://localhost/v1?q=1", "http://localhost/v2",
                   "http://localhost/ v1", "http://localhost/\tv1", "http://localhost/v1#part", "ftp://localhost",
                   "http://", "http://:1234", "http://localhost\\v1"})
    test_require(!media::origin(url), "invalid origin rejected");
  std::string embedded("http://localhost\0/v1", 20);
  test_require(!media::origin(embedded), "NUL origin rejected");
}
void http() {
  Server api;
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  const auto base = "http://127.0.0.1:" + std::to_string(server->port());
  auto reply = test_value(media::request(base + "/v1/status", "secret", 5));
  test_require(reply.status == 429 && reply.body == "busy", "HTTP error status and body preserved");
  const std::string binary("a\0b", 3);
  reply = test_value(media::request(base + "/v1/echo", "secret", 5, binary, "application/octet-stream"));
  test_require(reply.status == 201 && reply.body == binary, "HTTP POST preserves binary body");
  reply = test_value(media::request(base + "/v1/echo", "secret", 5, {}, "application/octet-stream"));
  test_require(reply.status == 201 && reply.body.empty(), "content type selects POST for an empty body");
  reply = test_value(media::request(base + "/v1/status", "secret", 5, "ignored"));
  test_require(reply.status == 429 && reply.body == "busy", "empty content type selects GET");
  const auto calls = api.calls.load();
  for (double timeout :
       {0., -1., std::numeric_limits<double>::infinity(), std::numeric_limits<double>::quiet_NaN(), 2147484.})
    test_require(!media::request(base + "/v1/status", "secret", timeout), "invalid timeout rejected");
  test_require(!media::request(base + "/v1/status", "secret\r\nX-Evil: value", 5) &&
                   !media::request(base + "/v1/status", std::string_view("key\0extra", 9), 5) &&
                   !media::request(base + "/v1/echo", "secret", 5, "x", "text/plain\nX-Evil: value") &&
                   !media::request(base + std::string("\0/extra", 7), "secret", 5),
               "header and URL injection rejected");
  test_require(api.calls.load() == calls, "invalid requests never reach server");
}
void escaping() {
  constexpr char bytes[] = "quote\" slash\\ line\n tab\t nul\0 utf8 \xe4\xbd\xa0";
  const std::string text(bytes, sizeof(bytes) - 1);
  const auto encoded = media::quote(text);
  simdjson::dom::parser parser;
  simdjson::dom::element value;
  std::string_view decoded;
  test_require(!parser.parse(encoded).get(value) && !value.get(decoded) && decoded == text,
               "JSON string escaping round trips quotes, controls, NUL and UTF-8");
  test_require(encoded.starts_with('"') && encoded.ends_with('"') && encoded.find("\\u0000") != encoded.npos,
               "JSON string includes quotes and escaped NUL");
}
} // namespace
int main(int argc, char** argv) {
  if (argc > 1) return child(argc, argv);
  processes(argv[0]);
  origins();
  http();
  escaping();
}
