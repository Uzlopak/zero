#include "text/inkling_chat_test_fixture.hpp"
#include "core/test_support.hpp"

#include <filesystem>
#include <unistd.h>

namespace zero::inkling_chat_test {
struct Bytes : std::vector<uint8_t> {
  void number(uint64_t value, size_t width = 4) {
    for (size_t i = 0; i < width; ++i) push_back(uint8_t(value >> (8 * i)));
  }
  void string(std::string_view value) {
    number(value.size(), 8);
    insert(end(), value.begin(), value.end());
  }
  void key(std::string_view name, uint32_t type) { string(name); number(type); }
  void field(std::string_view name, std::string_view value) { key(name, 8); string(value); }
  void field(std::string_view name, uint32_t value) { key(name, 4); number(value); }
  void array(std::string_view name, uint32_t type, size_t length) {
    key(name, 9); number(type); number(length, 8);
  }
};

GgufFile fixture(bool named, std::string_view source,
                 std::string_view architecture,
                 std::initializer_list<std::string_view> other_sources, std::string_view tool_template) {
  Bytes bytes;
  bytes.insert(bytes.end(), {'G', 'G', 'U', 'F'});
  bytes.number(3);
  bytes.number(0, 8);
  bytes.number((named ? 9u : 8u) + unsigned(!architecture.empty()) + 1 + unsigned(!tool_template.empty()), 8);
  if (!architecture.empty()) bytes.field("general.architecture", architecture);
  bytes.field("tokenizer.ggml.model", "gpt2");
  bytes.field("tokenizer.ggml.pre", "inkling2");
  bytes.field("tokenizer.ggml.eos_token_id", stop);
  bytes.field("tokenizer.ggml.eot_token_id", alternate_eot);
  bytes.field("tokenizer.ggml.mask_token_id", invoke + 1);
  bytes.array("tokenizer.ggml.merges", 8, 0);
  bytes.array("tokenizer.ggml.tokens", 8, invoke + 2);
  unsigned escaped = 256;
  for (unsigned byte = 0; byte < 256; ++byte) {
    const bool visible = (byte > 32 && byte < 127) || (byte >= 161 && byte != 173);
    const auto cp = visible ? byte : escaped++;
    bytes.string(cp < 128 ? std::string(1, char(cp)) :
                 std::string{char(0xc0 | (cp >> 6)), char(0x80 | (cp & 63))});
  }
  for (auto spelling : {"<|message_user|>", "<|message_model|>", "<|message_system|>",
                        "<|content_text|>", "<|content_thinking|>", "<|end_message|>",
                        "<|content_model_end_sampling|>", "<|eot|>", "<|message_tool|>",
                        "<|content_invoke_tool_json|>", "[MASK]"})
    bytes.string(spelling);
  bytes.array("tokenizer.ggml.token_type", 5, invoke + 2);
  for (int32_t i = 0; i <= invoke + 1; ++i) bytes.number(i < user ? 1 : 3);
  if (!tool_template.empty()) bytes.field("tokenizer.chat_template.tool_use", tool_template);
  if (named) {
    bytes.array("tokenizer.chat_templates", 8, 1 + other_sources.size());
    bytes.string("chat");
    for (auto other : other_sources) bytes.string(other);
  }
  bytes.field(named ? "tokenizer.chat_template.chat" : "tokenizer.chat_template",
              source);

  struct TempFile {
    std::string path;
    int fd = -1;
    TempFile() {
      std::error_code error;
      const auto directory = std::filesystem::temp_directory_path(error);
      test_require(!error, "could not find temporary directory");
      path = (directory / "zero-model-cli-XXXXXX").string();
      fd = mkstemp(path.data());
    }
    ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
  } file;
  test_require(file.fd >= 0 && write(file.fd, bytes.data(), bytes.size()) == ssize_t(bytes.size()),
        "could not write model CLI metadata fixture");
  return test_value(GgufFile::open(file.path));
}
}
