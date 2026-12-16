#pragma once
// An in-memory GGUF vocabulary for tests, opened through a temporary file.
#include "format/gguf.hpp"

#include <bit>
#include <filesystem>
#include <string>
#include <string_view>
#include <unistd.h>
#include <vector>

namespace zero::fixture {
using Bytes = std::vector<uint8_t>;
enum MetaType : uint32_t { kUint32 = 4, kInt32, kFloat32, kBool, kString, kArray };

template <typename T>
void append_le(Bytes& bytes, T value) {
  for (size_t i = 0; i < sizeof(T); ++i)
    bytes.push_back(static_cast<uint8_t>(value >> (8 * i)));
}

void append_string(Bytes& bytes, std::string_view text) {
  append_le(bytes, uint64_t(text.size()));
  bytes.insert(bytes.end(), text.begin(), text.end());
}

inline std::vector<std::string> byte_vocabulary() {
  std::vector<std::string> vocab;
  uint32_t remapped = 256;
  for (uint32_t byte = 0; byte < 256; ++byte) {
    // GPT-2's byte alphabet keeps visible bytes and remaps the others in byte order.
    const bool visible = (byte >= 33 && byte <= 126) || (byte >= 161 && byte <= 172) || byte >= 174;
    const uint32_t codepoint = visible ? byte : remapped++;
    if (codepoint < 128) vocab.emplace_back(1, char(codepoint));
    else vocab.push_back({char(0xc0 | (codepoint >> 6)), char(0x80 | (codepoint & 63))});
  }
  return vocab;
}

struct Fixture {
  Bytes metadata;
  uint64_t count = 0;

  void key(std::string_view name, MetaType type) {
    append_string(metadata, "tokenizer.ggml." + std::string(name));
    append_le(metadata, uint32_t(type));
    ++count;
  }
  void text(std::string_view name, std::string_view value) {
    key(name, kString);
    append_string(metadata, value);
  }
  void id(std::string_view name, uint32_t value) {
    key(name, kUint32);
    append_le(metadata, value);
  }
  void boolean(std::string_view name, bool value) {
    key(name, kBool);
    metadata.push_back(uint8_t(value));
  }
  void array(std::string_view name, MetaType type, size_t size) {
    key(name, kArray);
    append_le(metadata, uint32_t(type));
    append_le(metadata, uint64_t(size));
  }
  void strings(std::string_view name, const std::vector<std::string>& values) {
    array(name, kString, values.size());
    for (const auto& value : values) append_string(metadata, value);
  }
  template <typename T>
  void numbers(std::string_view name, MetaType type, const std::vector<T>& values) {
    array(name, type, values.size());
    for (const auto value : values) append_le(metadata, std::bit_cast<uint32_t>(value));
  }
  Result<GgufFile> open() const {
    Bytes bytes{'G', 'G', 'U', 'F'};
    append_le(bytes, uint32_t(3));
    append_le(bytes, uint64_t(0));
    append_le(bytes, count);
    bytes.insert(bytes.end(), metadata.begin(), metadata.end());
    while (bytes.size() % 32) bytes.push_back(0);

    std::error_code error;
    const auto directory = std::filesystem::temp_directory_path(error);
    if (error) return failure("could not locate fixture directory: " + error.message(), ErrorCode::io);
    struct TempFile {
      std::string path;
      int fd = mkstemp(path.data());
      ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
    } file{(directory / "zero-tokenizer-XXXXXX").string()};
    if (file.fd < 0 || write(file.fd, bytes.data(), bytes.size()) != static_cast<ssize_t>(bytes.size()))
      return failure("could not write tokenizer GGUF fixture", ErrorCode::io);
    return GgufFile::open(file.path);
  }
};

inline Fixture qwen4_chat() {
  Fixture f;
  f.text("model", "gpt2");
  f.text("pre", "qwen4");
  auto vocab = byte_vocabulary();
  vocab.insert(vocab.end(), {"<|endoftext|>", "<|im_start|>", "<|im_end|>", "<think>", "</think>"});
  f.strings("tokens", vocab);
  std::vector<int32_t> types(256, 1);
  types.resize(vocab.size(), 3);
  f.numbers("token_type", kInt32, types);
  f.id("padding_token_id", 256);
  f.id("eos_token_id", 258);
  f.strings("merges", {});
  return f;
}
}
