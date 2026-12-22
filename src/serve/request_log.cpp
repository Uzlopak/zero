#include "serve/request_log.hpp"

#include <algorithm>
#include <format>

namespace zero::serve {
std::string finished_line(std::string_view id, std::string_view reason, const Generation& g, double first_ms,
                          double total) {
  const uint32_t read = g.prompt_tokens - std::min(g.cached_tokens, g.prompt_tokens);
  const uint32_t steps = g.completion_tokens ? g.completion_tokens - 1 : 0;
  auto line = std::format("{}  {}  {} tokens  prefill {:.0f} tok/s  decode {:.1f} tok/s  first {:.0f} ms  total {:.1f} s",
      id, reason, g.completion_tokens, g.prompt_ms > 0 ? read * 1000.0 / g.prompt_ms : 0.0,
      g.predicted_ms > 0 ? steps * 1000.0 / g.predicted_ms : 0.0, first_ms, total);
  if (g.drafts.proposed) line += std::format("  drafts {}/{}", g.drafts.accepted, g.drafts.proposed);
  return line;
}

bool LoggedResponder::send(int status, std::string_view type, std::string_view body) {
  if (log_ && !logged_ && status >= 400) {
    // The error body's message says why; it is the server's own wording.
    constexpr std::string_view key = "\"message\":\"";
    std::string_view why = body;
    if (const auto at = body.find(key); at != std::string_view::npos) {
      why.remove_prefix(at + key.size());
      size_t end = 0;
      while (end < why.size() && why[end] != '"') end += why[end] == '\\' ? 2U : 1U;
      why = why.substr(0, std::min(end, why.size()));
    }
    log_(std::format("{} {} {}: {}", status, call_.method, call_.path, why.substr(0, 200)));
  }
  return out_.send(status, type, body);
}
}
