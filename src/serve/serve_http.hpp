#pragma once
#include "serve/serve_api.hpp"

struct mg_context;

namespace zero::serve {
// The API on civetweb's threaded HTTP server.
class HttpServer {
 public:
  // Port 0 picks a free port. The API must outlive the server.
  [[nodiscard]] static Result<std::unique_ptr<HttpServer>> start(ServeApi&, const std::string& host, uint16_t port);
  ~HttpServer();  // stops accepting and joins the request threads
  HttpServer(const HttpServer&) = delete;
  HttpServer& operator=(const HttpServer&) = delete;
  uint16_t port() const { return port_; }
 private:
  explicit HttpServer(ServeApi& api) : api_(api) {}
  ServeApi& api_;
  mg_context* context_ = nullptr;
  uint16_t port_ = 0;
};
}
