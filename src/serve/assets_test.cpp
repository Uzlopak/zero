// Exercise embedded assets over the same HTTP listener as authenticated generation.
#include "core/test_support.hpp"
#include "serve/fake.hpp"
#include "serve/http.hpp"
#include <civetweb.h>
#include <string>

using namespace zero;
using namespace zero::serve;

namespace {
struct Reply {
  int status;
  std::string type, encoding, cache, etag, policy, frame, body;
};
Reply get(uint16_t port, const std::string& path, const std::string& extra = {}, std::string host = "localhost") {
  char error[256]{};
  auto* client = mg_connect_client("127.0.0.1", port, 0, error, sizeof error);
  test_require(client != nullptr, "connect");
  const auto request = "GET " + path + " HTTP/1.1\r\nHost: " + host + "\r\n" + extra + "Connection: close\r\n\r\n";
  test_require(mg_write(client, request.data(), request.size()) == int(request.size()), "write");
  test_require(mg_get_response(client, error, sizeof error, 5000) >= 0, "response");
  const auto header = [&](const char* name) {
    const auto* value = mg_get_header(client, name);
    return std::string(value ? value : "");
  };
  Reply reply{mg_get_response_info(client)->status_code, header("Content-Type"), header("Content-Encoding"),
    header("Cache-Control"), header("ETag"), header("Content-Security-Policy"), header("X-Frame-Options"), {}};
  char block[512];
  for (int n; (n = mg_read(client, block, sizeof block)) > 0;) reply.body.append(block, size_t(n));
  mg_close_connection(client);
  return reply;
}
}
int main() {
  ApiOptions options;
  options.api_key = "private-key";
  ServeApi api(fake_engine(), options);
  auto plain = test_value(HttpServer::start(api, "127.0.0.1", 0));
  test_require(get(plain->port(), "/").status == 404, "default API-only build");
  auto server = test_value(HttpServer::start(api, "127.0.0.1", 0, {serve_asset,{}}));
  const auto port = server->port();
  const auto page = get(port, "/");
  const auto overview = get(port, "/console");
  test_require(overview.status == 200 && overview.type.starts_with("text/html") && overview.body.contains("Statistics"),
               "embedded statistics page");
  test_require(get(plain->port(), "/console").status == 404, "API-only server has no statistics page");
  test_require(page.status == 200 && page.type.starts_with("text/html") && page.cache == "no-cache" &&
      page.body.contains("zero-bootstrap.js") && !page.body.contains("apple-splash") && !page.body.contains("private-key"),
      "public index before authentication");
  test_require(page.frame == "DENY" && page.policy.contains("script-src 'self'") && page.policy.contains("frame-ancestors 'none'"),
      "restricted script sources and embedding");
  test_require(page.policy.contains("connect-src 'self';") && !page.policy.contains("unsafe-eval"), "private by default");
  McpOrigins origins;
  for (const auto* invalid : {"*", "https://*.example", "http://host:0", "http://x:65536", "file:///tmp/x",
       "https://", "https://a@b", "https://a/mcp", "http://x?y", "wss://x#y", "http://x;script-src *",
       "http://x https://b", "http://x\r\nX: y", "https://a..b", "http://[::1]:bad"})
    test_require(!origins.add(invalid), "reject malformed or overly broad MCP sources");
  for (const auto* value : {"http://127.0.0.1:3100", "https://tools.example", "wss://example.test:9443"})
    test_require(bool(origins.add(value)), "valid MCP origin");
  auto configured = test_value(HttpServer::start(api, "127.0.0.1", 0, {serve_asset,origins}));
  const auto chat = get(configured->port(), "/");
  test_require(chat.policy.contains("connect-src 'self' http://127.0.0.1:3100 https://tools.example wss://example.test:9443;") &&
      !chat.policy.contains("unsafe-eval"), "only explicit destinations on chat");
  test_require(get(configured->port(), "/console").policy == overview.policy, "console stays same origin");
  const auto sandbox = get(configured->port(), "/zero-sandbox.html");
  test_require(sandbox.status==200 && sandbox.policy.contains("sandbox allow-scripts;") &&
      sandbox.policy.contains("default-src 'none';") && sandbox.policy.contains("connect-src 'none'") &&
      !sandbox.policy.contains("tools.example") && sandbox.frame=="SAMEORIGIN", "opaque local sandbox only");
  test_require(get(port, "/zero-bootstrap.js").body.contains("document.title"), "external bootstrap");
  const std::string path = "/_app/immutable/test.Ab123456.js";
  const auto js = get(port, path, "Accept-Encoding: br, gzip\r\n");
  test_require(js.status == 200 && js.encoding == "gzip" && js.type.contains("javascript") &&
      js.body.starts_with("\x1f\x8b") && js.cache.contains("immutable") && !js.etag.empty(), "compressed script");
  const auto cached = get(port, path, "If-None-Match: " + js.etag + "\r\nAccept-Encoding: gzip\r\n");
  test_require(cached.status == 304 && cached.body.empty(), "ETag revalidation");
  const auto identity = get(port, path, "Accept-Encoding: gzip;q=0\r\n");
  test_require(identity.encoding.empty() && identity.body.contains("export const value"), "identity fallback");
  for (const auto* route : {"/props","/slots","/queue","/metrics","/v1/models"}) {
    test_require(get(port, route).status == 401, "no public API access");
    test_require(get(port, route, "Authorization: Bearer private-key\r\n").status == 200, "same-origin login");
  }
  test_require(get(port, "/unknown.js").status == 404 && get(port, "/", "", "evil.example").status == 403,
               "no arbitrary files or foreign Host");
  test_require(get(port, "/", "Origin: http://evil.example\r\n").status == 403 &&
      get(port, "/props", "Authorization: Bearer private-key\r\nSec-Fetch-Site: cross-site\r\n").status == 403,
      "cross-site requests denied");
  test_require(get(port, "/props", "Origin: http://localhost\r\nAuthorization: Bearer private-key\r\n").status == 200,
      "same-origin requests allowed");
}
