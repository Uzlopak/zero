#include "serve/assets.hpp"
#include "serve/http.hpp"

#include <algorithm>
#include <charconv>
#include <civetweb.h>
#include <string>
#include <zlib.h>

namespace zero::serve {
namespace {
std::string_view mime(std::string_view path) {
  if (path.ends_with(".html")) return "text/html; charset=utf-8";
  if (path.ends_with(".js") || path.ends_with(".mjs")) return "text/javascript; charset=utf-8";
  if (path.ends_with(".css")) return "text/css; charset=utf-8";
  if (path.ends_with(".json")) return "application/json";
  if (path.ends_with(".webmanifest")) return "application/manifest+json";
  if (path.ends_with(".wasm")) return "application/wasm";
  if (path.ends_with(".woff2")) return "font/woff2";
  if (path.ends_with(".ico")) return "image/x-icon";
  if (path.ends_with(".png")) return "image/png";
  if (path.ends_with(".svg")) return "image/svg+xml";
  return "application/octet-stream";
}

std::string_view trim(std::string_view s) {
  const auto begin = s.find_first_not_of(" \t");
  if (begin == s.npos) return {};
  return s.substr(begin, s.find_last_not_of(" \t") + 1 - begin);
}

bool gzip_ok(std::string_view list) {
  while (!list.empty()) {
    const auto comma = list.find(',');
    const auto item = trim(list.substr(0, comma));
    const auto sep = item.find(';');
    if (trim(item.substr(0, sep)) == "gzip") {
      if (sep == item.npos) return true;
      auto param = trim(item.substr(sep + 1));
      if (!param.starts_with("q=")) return false;
      double quality = 0;
      const auto end = param.data() + param.size();
      const auto result = std::from_chars(param.data() + 2, end, quality);
      return result.ec == std::errc{} && result.ptr == end && quality > 0 && quality <= 1;
    }
    if (comma == list.npos) break;
    list.remove_prefix(comma + 1);
  }
  return false;
}

bool unpack(const Asset& asset, std::string& output) {
  output.resize(asset.size + 1);
  z_stream stream{};
  stream.next_in = reinterpret_cast<Bytef*>(const_cast<char*>(asset.gzip.data()));
  stream.avail_in = uInt(asset.gzip.size());
  stream.next_out = reinterpret_cast<Bytef*>(output.data());
  stream.avail_out = uInt(output.size());
  if (inflateInit2(&stream, 16 + MAX_WBITS) != Z_OK) return false;
  const bool ok = inflate(&stream, Z_FINISH) == Z_STREAM_END && stream.total_out == asset.size;
  inflateEnd(&stream);
  output.resize(asset.size);
  return ok;
}
}

int serve_asset(mg_connection* connection, std::string_view path, const McpOrigins& origins) {
  if (path == "/") path = "/index.html";
  if (path == "/console") path = "/console/index.html";
  const auto assets = embedded_assets();
  const auto found = std::ranges::find(assets, path, &Asset::path);
  if (found == assets.end()) return 0;
  const auto header = [&](const char* name) -> std::string_view {
    const char* value = mg_get_header(connection, name);
    return value ? value : "";
  };
  const bool compressed = gzip_ok(header("Accept-Encoding"));
  const std::string tag = "\"" + std::string(found->digest) + (compressed ? "-gz\"" : "\"");
  const bool cached = header("If-None-Match") == tag || header("If-None-Match") == "*";
  std::string unpacked;
  if (!cached && !compressed && !unpack(*found, unpacked)) {
    mg_send_http_error(connection, 500, "embedded asset unavailable");
    return 500;
  }
  const auto body = compressed ? found->gzip : std::string_view(unpacked);
  std::string headers = cached ? "HTTP/1.1 304 Not Modified\r\n" : "HTTP/1.1 200 OK\r\n";
  headers += "Content-Type: " + std::string(mime(path)) + "\r\nETag: " + tag +
      "\r\nVary: Accept-Encoding\r\nConnection: close\r\nX-Content-Type-Options: nosniff\r\n"
      "Cross-Origin-Resource-Policy: same-origin\r\n";
  if (path == "/zero-sandbox.html") {
    // Opaque origin even on direct navigation. Only its disposable worker evaluates code.
    headers += "X-Frame-Options: SAMEORIGIN\r\n"
      "Content-Security-Policy: sandbox allow-scripts; default-src 'none'; connect-src 'none'; "
      "script-src 'unsafe-inline' 'unsafe-eval'; worker-src blob:; frame-ancestors 'self'; base-uri 'none'; form-action 'none'\r\n";
  } else {
    headers += "X-Frame-Options: DENY\r\n"
      "Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; "
      "img-src 'self' data: blob:; font-src 'self' data:; worker-src 'self' blob:; connect-src 'self'";
    if (path == "/index.html") headers += origins.sources();
    headers += "; frame-ancestors 'none'; base-uri 'none'; object-src 'none'; form-action 'self'\r\n";
  }
  headers += path.starts_with("/_app/immutable/") ? "Cache-Control: public, max-age=31536000, immutable\r\n"
                                                 : "Cache-Control: no-cache\r\n";
  if (compressed) headers += "Content-Encoding: gzip\r\n";
  if (!cached) headers += "Content-Length: " + std::to_string(body.size()) + "\r\n";
  headers += "\r\n";
  if (mg_write(connection, headers.data(), headers.size()) == int(headers.size()) && !cached)
    mg_write(connection, body.data(), body.size());
  return cached ? 304 : 200;
}
}
