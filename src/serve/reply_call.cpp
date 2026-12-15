#include "serve/reply_call.hpp"
#include "serve/json.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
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
  const auto name = tagged("<function=");
  if (!name || name->empty()) return invalid();
  const auto types = schemas.find(*name);
  std::string arguments = "{";
  while (true) {
    skip();
    if (body.starts_with("</function>")) break;
    const auto key = tagged("<parameter=");
    if (!key || key->empty()) return invalid();
    const auto end = body.find("</parameter>");
    if (end == std::string_view::npos) return invalid();
    auto value = body.substr(0, end);
    if (value.starts_with('\n')) value.remove_prefix(1);
    if (value.ends_with('\n')) value.remove_suffix(1);
    body.remove_prefix(end + std::string_view("</parameter>").size());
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
