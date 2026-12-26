#include "format/gguf.hpp"
#include "format/gguf_parse.hpp"

#include <algorithm>
#include <charconv>
#include <iostream>

namespace zero {
namespace {
// Text from the file: its control characters (C0, DEL, and C1 as UTF-8) are written as JSON escapes, so that they do
// not reach the terminal. Quotes and backslashes are escaped inside a quoted value.
void write_text(std::ostream& out, std::string_view value, bool quoted) {
  constexpr char hex[] = "0123456789abcdef";
  if (quoted) out.put('"');
  for (size_t i = 0; i < value.size(); ++i) {
    auto c = static_cast<unsigned char>(value[i]);
    const bool c1 = c == 0xc2 && i + 1 < value.size() && (static_cast<unsigned char>(value[i+1]) & 0xe0) == 0x80;
    if (c1) c = static_cast<unsigned char>(value[++i]);
    if (quoted && (c == '"' || c == '\\')) out << '\\' << char(c);
    else if (c == '\n') out << "\\n";
    else if (c == '\r') out << "\\r";
    else if (c == '\t') out << "\\t";
    else if (c < 0x20 || c == 0x7f || c1) out << "\\u00" << hex[c >> 4] << hex[c & 0xf];
    else out.put(static_cast<char>(c));
  }
  if (quoted) out.put('"');
}

template <typename T>
Status write_number(std::ostream& out, T value) {
  char buffer[32];
  const auto result = std::to_chars(buffer, buffer + sizeof(buffer), value);
  if (result.ec != std::errc{}) return failure("cannot format GGUF number",ErrorCode::internal);
  out.write(buffer, result.ptr - buffer);
  if (!out) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
}

Status write_value(std::ostream& out, const GgufMetadata& m) {
  switch (m.type) {
    case GgufMetadata::String: write_text(out, m.text, true); break;
    case GgufMetadata::Array: {
      out.put('[');
      GgufReader payload{m.array_bytes};
      for (size_t i = 0; i < m.array_size; ++i) {
        if (i != 0) out.put(',');
        if (m.array_type == GgufMetadata::String) {
          if (i >= m.strings.size()) return failure("invalid GGUF string array",ErrorCode::validation);
          write_text(out,m.strings[i],true);
        } else {
          ZERO_ASSIGN(value,read_gguf_value(payload,m.array_type));
          ZERO_CHECK(write_value(out,value));
        }
      }
      out.put(']');
      break;
    }
    case GgufMetadata::F32: ZERO_CHECK(write_number(out,static_cast<float>(m.real))); break;
    case GgufMetadata::F64: ZERO_CHECK(write_number(out,m.real)); break;
    case GgufMetadata::Bool: out << (m.boolean ? "true" : "false"); break;
    case GgufMetadata::I8: case GgufMetadata::I16: case GgufMetadata::I32: case GgufMetadata::I64:
      ZERO_CHECK(write_number(out,m.signed_integer));
      break;
    default: ZERO_CHECK(write_number(out,m.integer)); break;
  }
  if (!out) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
}

bool inspected_key(std::string_view key) {
  return key.starts_with("qwen4exp.") || key.starts_with("tokenizer.ggml.") || key == "tokenizer.chat_template" ||
         key == "general.architecture";
}

bool inspected_tensor(std::string_view name) {
  constexpr std::string_view prefixes[] = {
      "token_embd.", "position_embd.", "output_norm.", "output.",
      "blk.0.", "blk.1.", "blk.6.", "blk.17.",
  };
  return std::ranges::any_of(prefixes, [&](auto prefix) { return name.starts_with(prefix); });
}
}  // namespace

Status inspect_gguf(const std::string& path) {
  ZERO_ASSIGN(f,GgufFile::open(path,false));
  std::cout << "GGUF version=" << f.version() << " tensors=" << f.tensor_count()
            << " metadata=" << f.metadata_count() << " alignment=" << f.alignment()
            << " data_offset=" << f.data_offset() << '\n';
  using Entry = std::pair<const std::string, GgufMetadata>;
  std::vector<const Entry*> entries;
  for (const auto& entry : f.metadata())
    if (inspected_key(entry.first)) entries.push_back(&entry);
  std::ranges::sort(entries, {}, [](const Entry* entry) { return std::string_view(entry->first); });
  for (const auto* entry : entries) {
    const auto& [key, value] = *entry;
    std::cout << "metadata ";
    write_text(std::cout,key,false);
    std::cout << " type=" << value.type << " value=";
    ZERO_CHECK(write_value(std::cout,value));
    std::cout.put('\n');
  }
  for (const auto& t : f.tensors()) {
    if (!inspected_tensor(t.name)) continue;
    write_text(std::cout,t.name,false);
    std::cout << " shape=";
    for (size_t i = 0; i < t.shape.size(); ++i) std::cout << (i ? "x" : "") << t.shape[i];
    std::cout << " offset=" << t.byte_offset << " bytes=" << t.byte_size
              << " type=" << gguf_type_name(t.type) << " raw_type=" << t.raw_type
              << " aligned=" << (t.byte_offset % f.alignment() == 0)
              << " relative_offset=" << t.relative_offset << '\n';
  }
  if (!std::cout) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
}
}  // namespace zero
