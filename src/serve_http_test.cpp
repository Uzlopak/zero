// Loopback round trips through civetweb with the fake engine.
#include "serve_fake.hpp"
#include "serve_http.hpp"
#include "test_support.hpp"

#include <civetweb.h>

namespace {
using namespace zero;
using namespace zero::serve;

std::pair<int, std::string> exchange(uint16_t port, const std::string& request) {
  char error[256]{};
  mg_connection* c = mg_connect_client("127.0.0.1", port, 0, error, sizeof error);
  test_require(c != nullptr, "connect");
  test_require(mg_write(c, request.data(), request.size()) == int(request.size()), "write");
  test_require(mg_get_response(c, error, sizeof error, 5000) >= 0, "response");
  const int status = mg_get_response_info(c)->status_code;
  std::string body;
  char block[512];
  for (int n; (n = mg_read(c, block, sizeof block)) > 0;) body.append(block, size_t(n));
  mg_close_connection(c);
  return {status, body};
}

std::string post(const std::string& body) {
  return "POST /v1/chat/completions HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\n"
         "Content-Length: " + std::to_string(body.size()) + "\r\nConnection: close\r\n\r\n" + body;
}
}

int main() {
  ServeApi api(fake_engine(), {});
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  test_require(server->port() != 0, "port");
  auto [status, body] = exchange(server->port(), "GET /health HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n");
  test_require(status == 200 && body.find("ok") != std::string::npos, "health");
  std::tie(status, body) = exchange(server->port(), post(R"({"messages":[{"role":"user","content":"over http"}]})"));
  test_require(status == 200 && body.find("\"over http\"") != std::string::npos, "chat");
  std::tie(status, body) = exchange(server->port(), post(R"({"messages":[{"role":"user","content":"hi"}],"stream":true})"));
  test_require(status == 200 && body.starts_with("data: {") && body.ends_with("data: [DONE]\n\n"), "stream framing");
  std::tie(status, body) = exchange(server->port(), post("{"));
  test_require(status == 400, "error status");
  test_require(!HttpServer::start(api, "127.0.0.1", server->port()), "a taken port is an error");
  std::cout << "serve http tests passed\n";
}
