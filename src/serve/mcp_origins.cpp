#include "serve/mcp_origins.hpp"
#include <charconv>
#include <cstdint>

namespace zero::serve {
namespace {
bool hostname(std::string_view host) {
  constexpr std::string_view allowed="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-";
  if (host.empty() || host.size()>253 || host.back()=='.') return false;
  while (!host.empty()) {
    const auto dot=host.find('.');
    const auto label=host.substr(0,dot);
    if (label.empty() || label.size()>63 || label.front()=='-' || label.back()=='-' ||
        label.find_first_not_of(allowed)!=label.npos) return false;
    if (dot==host.npos) break;
    host.remove_prefix(dot+1);
  }
  return true;
}
}

Status McpOrigins::add(std::string_view origin) {
  const auto separator=origin.find("://");
  const auto scheme=origin.substr(0,separator);
  if (separator==origin.npos || (scheme!="http" && scheme!="https" && scheme!="ws" && scheme!="wss"))
    return failure("--mcp-origin requires an HTTP(S) or WebSocket origin");
  const auto authority=origin.substr(separator+3);
  const auto colon=authority.find(':');
  if (!hostname(authority.substr(0,colon)))
    return failure("--mcp-origin expects a hostname or IPv4 address without a path or credentials");
  if (colon!=authority.npos) {
    const auto port=authority.substr(colon+1);
    uint16_t number=0;
    const auto end=port.data()+port.size();
    const auto parsed=std::from_chars(port.data(),end,number);
    if (parsed.ec!=std::errc{} || parsed.ptr!=end || !number)
      return failure("--mcp-origin requires a port from 1 to 65535 when specified");
  }
  if (sources_.size()+origin.size()+1>4096) return failure("--mcp-origin list exceeds 4096 bytes");
  sources_+=' ';
  sources_+=origin;
  return {};
}
}
