#pragma once
#include "serve/api.hpp"

struct mg_context;
struct mg_connection;

namespace zero::serve {
// Optional embedded assets. Zero means no exact path match.
using AssetHandler = int (*)(mg_connection*, std::string_view);
int serve_asset(mg_connection*, std::string_view);

// The API on civetweb's threaded HTTP server.
class HttpServer {
 public:
  // Port 0 picks a free port. The API must outlive the server.
  [[nodiscard]] static Result<std::unique_ptr<HttpServer>> start(ServeApi&, const std::string& host, uint16_t port,
                                                                 AssetHandler assets = nullptr);
  ~HttpServer();  // stops accepting and joins the request threads
  HttpServer(const HttpServer&) = delete;
  HttpServer& operator=(const HttpServer&) = delete;
  uint16_t port() const { return port_; }
 private:
  explicit HttpServer(ServeApi& api) : api_(api) {}
  ServeApi& api_;
  AssetHandler assets_ = nullptr;
  mg_context* context_ = nullptr;
  uint16_t port_ = 0;
};
}
