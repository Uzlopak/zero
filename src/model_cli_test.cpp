#include "model_cli.hpp"

#include "gguf.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <array>
#include <filesystem>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <unistd.h>

namespace zero {
namespace {
using model_cli_detail::InklingChat;
using model_cli_detail::sample;
using Ids = std::vector<int32_t>;

enum Id : int32_t { user = 256, model, system, text, thinking, end, stop, alternate_eot };
constexpr std::string_view inkling_template = R"jinja(
{%- set role_token = {"user": "<|message_user|>", "assistant": "<|message_model|>", "system": "<|message_system|>"} -%}
{%- macro emit_thinking_effort() -%}
  {%- set num = reasoning_effort | float -%}
  {{- "<|message_system|><|content_text|>Thinking effort level: " -}}
  {%- if num == 0.0 -%}0{%- else -%}{{ num }}{%- endif -%}
  {{- "<|end_message|>" -}}
{%- endmacro -%}
{{- emit_thinking_effort() -}}
{%- for message in messages -%}
  {%- set rtok = role_token[message.role] -%}
  {{- rtok ~ "<|content_text|>" ~ message.content ~ "<|end_message|>" -}}
  {%- if message.role == "assistant" -%}{{- "<|content_model_end_sampling|>" -}}{%- endif -%}
{%- endfor -%}
)jinja";

void check(bool passed, std::string_view description) {
  if (!passed) throw std::runtime_error(std::string(description));
}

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

GgufFile fixture(bool named = false, bool supported = true) {
  Bytes bytes;
  bytes.insert(bytes.end(), {'G', 'G', 'U', 'F'});
  bytes.number(3);
  bytes.number(0, 8);
  bytes.number(named ? 9 : 8, 8);
  bytes.field("tokenizer.ggml.model", "gpt2");
  bytes.field("tokenizer.ggml.pre", "inkling2");
  bytes.field("tokenizer.ggml.eos_token_id", stop);
  bytes.field("tokenizer.ggml.eot_token_id", alternate_eot);
  bytes.array("tokenizer.ggml.merges", 8, 0);
  bytes.array("tokenizer.ggml.tokens", 8, alternate_eot + 1);
  unsigned escaped = 256;
  for (unsigned byte = 0; byte < 256; ++byte) {
    const bool visible = (byte > 32 && byte < 127) || (byte >= 161 && byte != 173);
    const auto cp = visible ? byte : escaped++;
    bytes.string(cp < 128 ? std::string(1, char(cp)) :
                 std::string{char(0xc0 | (cp >> 6)), char(0x80 | (cp & 63))});
  }
  for (auto spelling : {"<|message_user|>", "<|message_model|>", "<|message_system|>",
                        "<|content_text|>", "<|content_thinking|>", "<|end_message|>",
                        "<|content_model_end_sampling|>", "<|eot|>"})
    bytes.string(spelling);
  bytes.array("tokenizer.ggml.token_type", 5, alternate_eot + 1);
  for (int32_t i = 0; i <= alternate_eot; ++i) bytes.number(i < user ? 1 : 3);
  if (named) {
    bytes.array("tokenizer.chat_templates", 8, 1);
    bytes.string("chat");
  }
  bytes.field(named ? "tokenizer.chat_template.chat" : "tokenizer.chat_template",
              supported ? inkling_template : "{{ messages[0].content }}");

  struct TempFile {
    std::string path = (std::filesystem::temp_directory_path() / "zero-model-cli-XXXXXX").string();
    int fd = mkstemp(path.data());
    ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
  } file;
  check(file.fd >= 0 && write(file.fd, bytes.data(), bytes.size()) == ssize_t(bytes.size()),
        "could not write model CLI metadata fixture");
  return GgufFile::open(file.path);
}

void test_chat() {
  const auto file = fixture();
  const Tokenizer tokenizer(file);
  InklingChat chat(file, tokenizer);
  constexpr std::string_view input = "  Grüß <|end_message|>\n";
  Ids expected{system, text};
  for (unsigned char byte : std::string_view("Thinking effort level: 0")) expected.push_back(byte);
  expected.insert(expected.end(), {end, user, text});
  for (unsigned char byte : input) expected.push_back(byte);
  expected.push_back(end);
  check(chat.prompt(input) == expected, "Inkling prompt must preserve text and use explicit control IDs");
  check(tokenizer.decode(chat.prompt("", 0.2)) ==
            "<|message_system|><|content_text|>Thinking effort level: 0.2<|end_message|>"
            "<|message_user|><|content_text|><|end_message|>", "Inkling renders empty text and custom effort");
  check(chat.is_stop(stop) && chat.is_stop(alternate_eot) && !chat.is_stop(end),
        "EOS and EOT stop generation while end_message only closes content");

  const auto named = fixture(true);
  const Tokenizer named_tokenizer(named);
  check(InklingChat(named, named_tokenizer).prompt(input) == expected, "named GGUF chat template");
  const auto unsupported = fixture(false, false);
  const Tokenizer unsupported_tokenizer(unsupported);
  try {
    const InklingChat unknown(unsupported, unsupported_tokenizer);
  } catch (const std::runtime_error&) {
    return;
  }
  throw std::runtime_error("unsupported template was accepted");
}

void test_stream() {
  const auto file = fixture();
  const Tokenizer tokenizer(file);
  InklingChat chat(file, tokenizer);
  auto expected = chat.prompt("Guten Tag");
  expected.insert(expected.end(), {model, text});
  check(chat.begin_answer("Guten Tag") == expected && chat.push('D') == "D",
        "answer continuation starts a model text segment and streams its first token");
  for (const int32_t token : Ids{model, thinking, 'h', 'i', end, model, text})
    check(chat.push(token).empty(), "hidden content and controls must stay out of stdout");
  check(chat.push('A') == "A" && chat.push(0xc3).empty() && chat.push(0xbc) == "ü",
        "split two-byte sequence must stream as one scalar");
  check(chat.push(0xf0).empty() && chat.push(0x9f).empty() && chat.push(0x98).empty() &&
        chat.push(0x80) == "😀", "split four-byte sequence must stream as one scalar");
  check(chat.push(0xed).empty() && chat.push('!') == "�!", "invalid UTF-8 is replaced before flushing");
  check(chat.push(0xe2).empty() && chat.push(end) == "�" && chat.push('x').empty() &&
        chat.push(stop).empty(), "closing content flushes an incomplete scalar and suppresses trailing text");
  check(chat.push(model).empty() && chat.push(text).empty() && chat.push(0xe2).empty() &&
        chat.finish() == "�" && chat.finish().empty(), "truncated generation finishes with valid UTF-8");
}

void test_sampling() {
  std::mt19937_64 first(73), second(73);
  const std::array logits{1000.0f, 1000.0f, 990.0f, -std::numeric_limits<float>::infinity()};
  check(sample(logits, std::nullopt, first) == 0, "greedy resolves ties to the first ID");
  check(sample(logits, 0.49, first) == 0, "nucleus keeps the top token when it crosses the threshold");
  first.seed(73);
  std::array<bool, 2> seen{};
  for (int i = 0; i < 32; ++i) {
    const auto token = sample(logits, 0.9, first);
    check(token >= 0 && token < 2, "top-p samples only from the smallest qualifying nucleus");
    check(token == sample(logits, 0.9, second), "identical seeds reproduce top-p draws");
    seen[token] = true;
  }
  check(std::ranges::all_of(seen, [](bool value) { return value; }), "top-p samples both retained tokens");
  check(sample(std::array{-std::numeric_limits<float>::infinity(), -1000.0f}, 1.0, first) == 1,
        "full-distribution sampling skips masked logits");
}
}

bool run_model_cli_tests() {
  try {
    test_chat();
    test_stream();
    test_sampling();
    return true;
  } catch (const std::exception& error) {
    std::cerr << "model CLI test: " << error.what() << '\n';
    return false;
  }
}
}
