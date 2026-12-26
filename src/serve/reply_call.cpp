#include "serve/reply_call.hpp"
#include "serve/json.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
namespace {
constexpr std::string_view value_close = "</parameter>", value_close_typo = "</parameter=";
static_assert(value_close.size() == value_close_typo.size());

// Where a value ends: at `</parameter>`, or at the `</parameter=` Qwen4 can write in its place. The latter counts
// only before the next parameter or the function's end, so a value that quotes it stays whole.
size_t value_end(std::string_view body) {
  constexpr std::string_view stem = "</parameter";
  for (auto at = body.find(stem); at != std::string_view::npos; at = body.find(stem, at + 1)) {
    auto rest = body.substr(at);
    if (rest.starts_with(value_close)) return at;
    if (!rest.starts_with(value_close_typo)) continue;
    rest.remove_prefix(value_close_typo.size());
    rest.remove_prefix(std::min(rest.find_first_not_of(" \t\r\n"), rest.size()));
    if (rest.starts_with("<parameter=") || rest.starts_with("</function>")) return at;
  }
  return std::string_view::npos;
}
}

Result<ToolCall> parse_tagged_call(std::string_view body, const ToolSchemas& schemas) {
  const auto invalid = [] { return failure("the model generated a malformed tool call", ErrorCode::validation); };
  const auto skip = [&] { body.remove_prefix(std::min(body.find_first_not_of(" \t\r\n"), body.size())); };
  const auto tagged = [&](std::string_view open) -> std::optional<std::string_view> {
    skip();
    const auto close = body.find('>');
    if (!body.starts_with(open) || close == std::string_view::npos) return {};
    const auto name = body.substr(open.size(), close - open.size());
    body.remove_prefix(close + 1);
    return name;
  };
  // A parameter's name ends at `>`. Qwen4 can leave it out: the name then ends at its newline, which stays for
  // the value to drop.
  const auto parameter = [&]() -> std::optional<std::string_view> {
    constexpr std::string_view open = "<parameter=";
    skip();
    const auto end = body.find_first_of(">\n");
    if (!body.starts_with(open) || end == std::string_view::npos) return {};
    const auto name = body.substr(open.size(), end - open.size());
    const bool closed = body[end] == '>';
    if (!closed && name.find_first_of(" \t\r<") != std::string_view::npos) return {};
    body.remove_prefix(end + size_t(closed));
    return name;
  };
  const auto name = tagged("<function=");
  if (!name || name->empty()) return invalid();
  const auto types = schemas.find(*name);
  std::string arguments = "{";
  while (true) {
    skip();
    if (body.starts_with("</function>")) break;
    const auto key = parameter();
    if (!key || key->empty()) return invalid();
    const auto end = value_end(body);
    if (end == std::string_view::npos) return invalid();
    auto value = body.substr(0, end);
    if (value.starts_with('\n')) value.remove_prefix(1);
    if (value.ends_with('\n')) value.remove_suffix(1);
    body.remove_prefix(end + value_close.size());
    std::string encoded = json_quote(value);
    if (types != schemas.end()) {
      const auto type = types->second.find(std::string(*key));
      if (type != types->second.end() && type->second != "string") {
        simdjson::dom::parser parser;
        simdjson::dom::element parsed;
        if (!parser.parse(value.data(), value.size()).get(parsed)) encoded = simdjson::minify(parsed);
      }
    }
    if (arguments.size() > 1) arguments += ',';
    arguments += json_quote(*key) + ":" + encoded;
  }
  body.remove_prefix(std::string_view("</function>").size());
  skip();
  if (!body.empty()) return invalid();
  return ToolCall{std::string(*name), arguments + "}"};
}
}
