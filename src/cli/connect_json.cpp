#include "cli/connect_json.hpp"

#include <simdjson.h>

#include <charconv>
#include <cmath>
#include <format>

namespace zero::cli {
namespace {
constexpr size_t max_depth = 64;

std::string quote(std::string_view text) {
  constexpr std::string_view hex = "0123456789abcdef";
  std::string out = "\"";
  for (const char c : text) {
    const auto byte = static_cast<unsigned char>(c);
    if (byte == '"' || byte == '\\') (out += '\\') += char(byte);
    else if (byte == '\n') out += "\\n";
    else if (byte == '\r') out += "\\r";
    else if (byte == '\t') out += "\\t";
    else if (byte == '\b') out += "\\b";
    else if (byte == '\f') out += "\\f";
    else if (byte < 0x20) ((out += "\\u00") += hex[byte >> 4]) += hex[byte & 15];
    else out += char(byte);
  }
  return out += '"';
}

[[nodiscard]] Result<Json> from_element(simdjson::dom::element element, size_t depth) {
  if (depth > max_depth) return failure("JSON is nested too deeply", ErrorCode::validation);
  Json value;
  switch (element.type()) {
    case simdjson::dom::element_type::NULL_VALUE:
      value.kind = JsonKind::null_value;
      return value;
    case simdjson::dom::element_type::BOOL: {
      bool boolean = false;
      if (element.get_bool().get(boolean)) return failure("invalid JSON boolean", ErrorCode::validation);
      value.kind = JsonKind::boolean;
      value.boolean = boolean;
      return value;
    }
    case simdjson::dom::element_type::INT64: {
      int64_t number = 0;
      if (element.get_int64().get(number)) return failure("invalid JSON integer", ErrorCode::validation);
      value.kind = JsonKind::integer;
      value.integer = number;
      return value;
    }
    case simdjson::dom::element_type::UINT64: {
      uint64_t number = 0;
      if (element.get_uint64().get(number) || number > uint64_t(INT64_MAX))
        return failure("JSON integer is out of range", ErrorCode::validation);
      value.kind = JsonKind::integer;
      value.integer = int64_t(number);
      return value;
    }
    case simdjson::dom::element_type::DOUBLE: {
      double number = 0;
      if (element.get_double().get(number) || !std::isfinite(number))
        return failure("invalid JSON number", ErrorCode::validation);
      value.kind = JsonKind::real;
      value.real = number;
      return value;
    }
    case simdjson::dom::element_type::STRING: {
      std::string_view text;
      if (element.get_string().get(text)) return failure("invalid JSON string", ErrorCode::validation);
      value.kind = JsonKind::string;
      value.string = std::string(text);
      return value;
    }
    case simdjson::dom::element_type::ARRAY: {
      simdjson::dom::array elements;
      if (element.get_array().get(elements)) return failure("invalid JSON array", ErrorCode::validation);
      value.kind = JsonKind::array;
      for (const auto child : elements) {
        ZERO_ASSIGN(item, from_element(child, depth + 1));
        value.array.push_back(std::move(item));
      }
      return value;
    }
    case simdjson::dom::element_type::OBJECT: {
      simdjson::dom::object fields;
      if (element.get_object().get(fields)) return failure("invalid JSON object", ErrorCode::validation);
      value.kind = JsonKind::object;
      for (const auto field : fields) {
        ZERO_ASSIGN(item, from_element(field.value, depth + 1));
        value.object.emplace_back(std::string(field.key), std::move(item));
      }
      return value;
    }
    default:
      return failure("unsupported JSON value", ErrorCode::validation);
  }
}

void write_indent(std::string& out, size_t depth) {
  out.append(depth * 2, ' ');
}

void write_json(const Json& value, size_t depth, std::string& out) {
  switch (value.kind) {
    case JsonKind::null_value:
      out += "null";
      return;
    case JsonKind::boolean:
      out += value.boolean ? "true" : "false";
      return;
    case JsonKind::integer:
      out += std::to_string(value.integer);
      return;
    case JsonKind::real:
      out += std::format("{}", value.real);
      return;
    case JsonKind::string:
      out += quote(value.string);
      return;
    case JsonKind::array:
      if (value.array.empty()) {
        out += "[]";
        return;
      }
      out += "[\n";
      for (size_t i = 0; i < value.array.size(); ++i) {
        write_indent(out, depth + 1);
        write_json(value.array[i], depth + 1, out);
        out += i + 1 == value.array.size() ? "\n" : ",\n";
      }
      write_indent(out, depth);
      out += ']';
      return;
    case JsonKind::object:
      if (value.object.empty()) {
        out += "{}";
        return;
      }
      out += "{\n";
      for (size_t i = 0; i < value.object.size(); ++i) {
        write_indent(out, depth + 1);
        out += quote(value.object[i].first);
        out += ": ";
        write_json(value.object[i].second, depth + 1, out);
        out += i + 1 == value.object.size() ? "\n" : ",\n";
      }
      write_indent(out, depth);
      out += '}';
      return;
  }
}

Json merge_value(const Json& old_value, const Json& new_value) {
  if (old_value.kind != JsonKind::object || new_value.kind != JsonKind::object) return new_value;
  Json merged = old_value;
  for (const auto& [key, value] : new_value.object) {
    bool replaced = false;
    for (auto& [existing_key, existing_value] : merged.object) {
      if (existing_key != key) continue;
      existing_value = merge_value(existing_value, value);
      replaced = true;
      break;
    }
    if (!replaced) merged.object.emplace_back(key, value);
  }
  return merged;
}
}

Result<Json> parse_json(std::string_view text) {
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  if (const auto error = parser.parse(text).get(root); error)
    return failure("invalid JSON: " + std::string(simdjson::error_message(error)), ErrorCode::validation);
  return from_element(root, 0);
}

std::string serialize_json(const Json& value) {
  std::string out;
  write_json(value, 0, out);
  return out;
}

Result<std::string> merge_json_text(std::string_view old_text, std::string_view new_text) {
  ZERO_ASSIGN(old_value, parse_json(old_text));
  ZERO_ASSIGN(new_value, parse_json(new_text));
  return serialize_json(merge_value(old_value, new_value)) + "\n";
}

std::string json_string(std::string_view text) {
  return quote(text);
}
}
