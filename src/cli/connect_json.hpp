#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace zero::cli {
// A small JSON value tree for merging an existing OpenCode config without discarding its other providers or keys.
enum class JsonKind { null_value, boolean, integer, real, string, array, object };
struct Json {
  JsonKind kind = JsonKind::null_value;
  bool boolean = false;
  int64_t integer = 0;
  double real = 0;
  std::string string;
  std::vector<Json> array;
  std::vector<std::pair<std::string, Json>> object;
};

[[nodiscard]] Result<Json> parse_json(std::string_view text);
std::string serialize_json(const Json& value);
[[nodiscard]] Result<std::string> merge_json_text(std::string_view old_text, std::string_view new_text);
std::string json_string(std::string_view text);
}
