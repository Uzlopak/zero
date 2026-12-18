#pragma once
#include "serve/json.hpp"
#include "serve/json_document.hpp"

#include <simdjson.h>
#include <initializer_list>
#include <algorithm>

namespace zero::serve::protocol {
using Element=simdjson::dom::element;
using Array=simdjson::dom::array;
using Object=simdjson::dom::object;

inline std::optional<Element> field(Element value,std::string_view key) {
  Element part;
  if (value[key].get(part) || part.is_null()) return {};
  return part;
}
inline std::string_view text(Element value, std::string_view key) {
  std::string_view result;
  return value[key].get(result) ? std::string_view{} : result;
}

[[nodiscard]] inline Status check_keys(Element value,std::initializer_list<std::string_view> allowed) {
  Object fields;
  if (value.get(fields)) return failure("expected an object");
  for (auto [key,item]:fields)
    if (!item.is_null() && !std::ranges::contains(allowed,key)) return failure("unsupported field: "+std::string(key));
  return {};
}
inline void append(std::string& list, const std::string& item) {
  if (!list.empty()) list+=',';
  list+=item;
}
[[nodiscard]] Result<std::string> history(Element root, bool messages);
[[nodiscard]] Result<std::string> translate(std::string_view body, bool messages, bool counting);
}
