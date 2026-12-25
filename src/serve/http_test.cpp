// Loopback round trips through civetweb with the fake engine.
#include "serve/fake.hpp"
#include "serve/http.hpp"
#include "serve/stop_server.hpp"
#include "core/test_support.hpp"

#include <civetweb.h>

#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>

#include <atomic>
#include <chrono>
#include <iostream>
#include <thread>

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

// What the server answers a client that stops sending: `request` and then the end of the stream.
std::string cut_short(uint16_t port, const std::string& request) {
  const int fd = ::socket(AF_INET, SOCK_STREAM, 0);
  sockaddr_in to{};
  to.sin_family = AF_INET;
  to.sin_port = htons(port);
  to.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
  test_require(fd >= 0 && ::connect(fd, reinterpret_cast<const sockaddr*>(&to), sizeof to) == 0, "connect");
  test_require(::send(fd, request.data(), request.size(), 0) == ssize_t(request.size()), "write");
  ::shutdown(fd, SHUT_WR);
  std::string reply;
  char block[512];
  for (ssize_t n; (n = ::recv(fd, block, sizeof block, 0)) > 0;) reply.append(block, size_t(n));
  ::close(fd);
  return reply;
}

std::string post(const std::string& body) {
  return "POST /v1/chat/completions HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\n"
         "Content-Length: " + std::to_string(body.size()) + "\r\nConnection: close\r\n\r\n" + body;
}

// The fake model, slowed so that a client can leave while it works.
struct SlowModel : ServeModel {
  std::unique_ptr<ServeModel> inner;
  std::atomic<int>& calls;
  SlowModel(std::unique_ptr<ServeModel> model, std::atomic<int>& count) : inner(std::move(model)), calls(count) {}
  void work() const {
    ++calls;
    std::this_thread::sleep_for(std::chrono::milliseconds(10));
  }
  Status configure(const SamplingParams& p) override { return inner->configure(p); }
  Status feed(std::span<const uint32_t> t, size_t following) override { work(); return inner->feed(t, following); }
  Result<int32_t> select(std::span<const uint32_t> t) override { work(); return inner->select(t); }
  Status rewind(uint32_t position) override { return inner->rewind(position); }
  size_t prefill_chunk() const override { return chunk; }
  size_t chunk = 1 << 20;
};

// Sends a non-streaming request, leaves once the model has started, and
// returns the model calls made in all.
int abandoned(size_t chunk) {
  std::atomic<int> calls{0};
  auto engine = fake_engine();
  auto slow = std::make_unique<SlowModel>(std::move(engine.model), calls);
  slow->chunk = chunk;
  engine.model = std::move(slow);
  ServeApi api(std::move(engine), {});
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  char error[256]{};
  mg_connection* c = mg_connect_client("127.0.0.1", server->port(), 0, error, sizeof error);
  test_require(c != nullptr, "connect");
  const auto request = post(R"({"messages":[{"role":"user","content":")" + std::string(1000, 'a') + R"("}]})");
  test_require(mg_write(c, request.data(), request.size()) == int(request.size()), "write");
  while (calls < 5) std::this_thread::sleep_for(std::chrono::milliseconds(1));
  mg_close_connection(c);
  std::this_thread::sleep_for(std::chrono::milliseconds(500));
  const int seen = calls;
  std::this_thread::sleep_for(std::chrono::milliseconds(200));
  test_require(calls == seen, "the model stops after the client leaves");
  api.cancel();
  return seen;
}

// A model whose GPU is reset while it reads the prompt.
struct LostModel : ServeModel {
  std::unique_ptr<ServeModel> inner;
  explicit LostModel(std::unique_ptr<ServeModel> model) : inner(std::move(model)) {}
  static Status lost() { return failure("the GPU was reset", ErrorCode::level_zero); }
  Status configure(const SamplingParams& p) override { return inner->configure(p); }
  Status feed(std::span<const uint32_t>, size_t) override { return lost(); }
  Result<int32_t> select(std::span<const uint32_t> t) override { return inner->select(t); }
  Status rewind(uint32_t position) override { return inner->rewind(position); }
};
struct Stopping {
  ServeApi& api;
  int cancelled = 0, saved = 0;
  void cancel() { ++cancelled; api.cancel(); }
  Status save_cache() { ++saved; return api.save_cache(); }
};

void stops(bool lost) {
  auto engine = fake_engine();
  if (lost) engine.model = std::make_unique<LostModel>(std::move(engine.model));
  ServeApi api(std::move(engine), {});
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0));
  const auto [status, body] = exchange(server->port(), post(R"({"messages":[{"role":"user","content":"hi"}]})"));
  test_require(lost ? status == 500 && body.contains("the GPU was reset") : status == 200, "the request learns of the reset");
  Stopping stopping{api};
  const auto ended = stop_server(stopping, std::move(server), lost ? LostModel::lost() : Status{});
  test_require(bool(ended) != lost && (!lost || ended.error().message == "the GPU was reset"), "the reset is the server's result");
  test_require(stopping.cancelled == 1, "open requests end");
  test_require(stopping.saved == (lost ? 0 : 1), "only state from a working GPU is saved");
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
  // Uploaded pictures make picture requests larger than any other: only those routes take more than 8 MiB.
  const std::string large(9u << 20, ' ');
  auto upload = post(large);
  upload.replace(upload.find("/v1/chat/completions"), 20, "/v1/images/generations");
  test_require(exchange(server->port(), upload).first != 413, "three pictures fit in one request");
  auto oversize = post(std::string((8u << 20) + 1, ' '));
  test_require(exchange(server->port(), oversize).first == 413, "other requests stay at 8 MiB");
  // Half a body is not a request, even when the half parses.
  const std::string half = R"({"messages":[{"role":"user","content":"hi"}]})";
  auto longer = post(half);
  longer.replace(longer.find("Content-Length: "), 16 + std::to_string(half.size()).size(),
                 "Content-Length: " + std::to_string(half.size() + 100));
  test_require(cut_short(server->port(), longer).starts_with("HTTP/1.1 400"), "a truncated body was processed");
  test_require(bool(HttpServer::start(api, "[::1]", 0)), "a bracketed IPv6 address was refused");
  test_require(!HttpServer::start(api, "127.0.0.1", server->port()), "a taken port is an error");
  test_require(abandoned(1 << 20) < 200, "during generation");
  test_require(abandoned(4) < 200, "during the prompt");
  stops(false);
  stops(true);
  std::cout << "serve http tests passed\n";
}
