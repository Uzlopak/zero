#include "serve/http.hpp"
#include "serve/civetweb_peer.h"

#include <civetweb.h>
#include <algorithm>

namespace zero::serve {
namespace {

class Connection : public Responder {
 public:
  Connection(mg_connection* connection, const AssetHandler& assets) : connection_(connection), assets_(assets) {}
  bool asset(std::string_view path) override {
    if (!assets_.render) return false;
    status_ = assets_.render(connection_, path, assets_.origins);
    return status_ != 0;
  }
  bool send(int status, std::string_view type, std::string_view body) override {
    status_ = status;
    return write(header(status, type) + "Content-Length: " + std::to_string(body.size()) + "\r\n\r\n") && write(body);
  }
  bool begin_stream() override {
    status_ = 200;
    return write(header(200, "text/event-stream") + "Cache-Control: no-cache\r\nTransfer-Encoding: chunked\r\n\r\n");
  }
  bool event(std::string_view data) override {
    return named_event({},data);
  }
  bool named_event(std::string_view name, std::string_view data) override {
    std::string block;
    if (!name.empty()) block = "event: " + std::string(name) + "\n";
    block += "data: " + std::string(data) + "\n\n";
    return mg_send_chunk(connection_, block.data(), unsigned(block.size())) > 0;
  }
  void end_stream() override { mg_send_chunk(connection_, "", 0); }
  bool alive() override { return !zero_mg_peer_closed(connection_); }
  int status() const { return status_; }

 private:
  std::string header(int status, std::string_view type) const {
    return "HTTP/1.1 " + std::to_string(status) + " " + mg_get_response_code_text(connection_, status) +
           "\r\nContent-Type: " + std::string(type) + "\r\nX-Content-Type-Options: nosniff\r\nConnection: close\r\n";
  }
  bool write(std::string_view data) {
    return data.empty() || mg_write(connection_, data.data(), data.size()) == int(data.size());
  }
  mg_connection* connection_;
  const AssetHandler& assets_;
  int status_ = 500;
};

int handle(mg_connection* connection, const HttpServer::Handler& api, const AssetHandler& assets) {
  const mg_request_info* info = mg_get_request_info(connection);
  const auto header = [&](const char* name) {
    const char* value = mg_get_header(connection, name);
    return std::string(value ? value : "");
  };
  Connection out(connection, assets);
  HttpCall call{info->request_method, info->local_uri ? info->local_uri : "", header("Authorization"),
                header("Content-Type"), header("Host"), {}};
  if (call.path.starts_with("/slots/") && info->query_string) call.path+="?"+std::string(info->query_string);
  if (call.authorization.empty() && (call.path=="/v1/messages" || call.path=="/v1/messages/count_tokens")) {
    const auto key=header("x-api-key");
    if (!key.empty()) call.authorization="Bearer "+key;
  }
  const auto site = header("Sec-Fetch-Site");
  const auto origin = header("Origin");
  if ((!site.empty() && site != "same-origin" && site != "none") ||
      (!origin.empty() && origin != "http://" + call.host && origin != "https://" + call.host)) {
    out.send(403, "application/json", R"({"error":{"message":"cross-origin request denied"}})");
    return out.status();
  }
  const size_t limit = call.path.starts_with("/v1/images/") ? image_body_limit : http_body_limit;
  char block[16384];
  int n = 0;
  while ((n = mg_read(connection, block, sizeof block)) > 0) {
    if (call.body.size() + size_t(n) > limit) {
      out.send(413, "application/json", R"({"error":{"message":"request too large","type":"invalid_request_error"}})");
      return out.status();
    }
    call.body.append(block, size_t(n));
  }
  // A client that stopped sending, or a failed read, leaves part of a body: not a request to act on.
  if (n < 0 || (info->content_length >= 0 && call.body.size() < size_t(info->content_length))) {
    out.send(400, "application/json", R"({"error":{"message":"incomplete request body","type":"invalid_request_error"}})");
    return out.status();
  }
  api(call, out);
  return out.status();
}
}

Result<std::unique_ptr<HttpServer>> HttpServer::listen(Handler api,size_t sequences,const std::string& host, uint16_t port,
                                                      AssetHandler assets) {
  std::unique_ptr<HttpServer> server(new HttpServer(std::move(api)));
  mg_init_library(0);
  const bool v6 = host.find(':') != std::string::npos;
  const std::string address = (v6 && !host.starts_with('[') ? "[" + host + "]" : host) + ":" + std::to_string(port);
  const auto threads=std::to_string(std::max<size_t>(8,sequences+4));
  const char* options[] = {"listening_ports", address.c_str(), "num_threads", threads.c_str(), "request_timeout_ms", "60000",
                           "enable_keep_alive", "no", "tcp_nodelay", "1", nullptr};
  mg_callbacks callbacks{};
  mg_init_data init{};
  init.callbacks = &callbacks;
  init.configuration_options = options;
  char text[256]{};
  mg_error_data error{};
  error.text = text;
  error.text_buffer_size = sizeof text;
  server->context_ = mg_start2(&init, &error);
  if (!server->context_) return failure("cannot listen on " + address + ": " + text, ErrorCode::io);
  server->assets_ = std::move(assets);
  mg_set_request_handler(server->context_, "/", [](mg_connection* connection, void* data) {
    auto& owner = *static_cast<HttpServer*>(data);
    return handle(connection, owner.api_, owner.assets_);
  }, server.get());
  mg_server_port bound{};
  if (mg_get_server_ports(server->context_, 1, &bound) != 1) return failure("cannot read the bound port", ErrorCode::io);
  server->port_ = uint16_t(bound.port);
  return server;
}

HttpServer::~HttpServer() {
  if (context_) mg_stop(context_);
  mg_exit_library();
}
}
