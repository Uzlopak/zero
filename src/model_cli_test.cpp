#include "model_cli.hpp"

#include "gguf.hpp"
#include "model_runner.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <array>
#include <filesystem>
#include <iostream>
#include <limits>
#include "test_support.hpp"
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
  test_require(passed, description);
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
    std::string path;
    int fd = -1;
    TempFile() {
      std::error_code error;
      const auto directory = std::filesystem::temp_directory_path(error);
      check(!error, "could not find temporary directory");
      path = (directory / "zero-model-cli-XXXXXX").string();
      fd = mkstemp(path.data());
    }
    ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
  } file;
  check(file.fd >= 0 && write(file.fd, bytes.data(), bytes.size()) == ssize_t(bytes.size()),
        "could not write model CLI metadata fixture");
  return test_value(GgufFile::open(file.path));
}

void test_chat() {
  const auto file = fixture();
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  constexpr std::string_view input = "  Grüß <|end_message|>\n";
  Ids expected{system, text};
  for (char byte : std::string_view("Thinking effort level: 0")) expected.push_back(static_cast<unsigned char>(byte));
  expected.insert(expected.end(), {end, user, text});
  for (char byte : input) expected.push_back(static_cast<unsigned char>(byte));
  expected.push_back(end);
  check(test_value(chat.prompt(input)) == expected, "Inkling prompt must preserve text and use explicit control IDs");
  check(test_value(tokenizer.decode(test_value(chat.prompt("", 0.2)))) ==
            "<|message_system|><|content_text|>Thinking effort level: 0.2<|end_message|>"
            "<|message_user|><|content_text|><|end_message|>", "Inkling renders empty text and custom effort");
  check(chat.is_stop(stop) && chat.is_stop(alternate_eot) && !chat.is_stop(end),
        "EOS and EOT stop generation while end_message only closes content");

  const auto named = fixture(true);
  const auto named_tokenizer = test_value(Tokenizer::create(named));
  check(!chat.prompt(input, -0.1) && !chat.prompt(input, 1.0) &&
        !chat.prompt(input, std::numeric_limits<double>::quiet_NaN()), "invalid effort was accepted");
  auto named_chat = test_value(InklingChat::create(named, named_tokenizer));
  check(test_value(named_chat.prompt(input)) == expected, "named GGUF chat template");
  const auto unsupported = fixture(false, false);
  const auto unsupported_tokenizer = test_value(Tokenizer::create(unsupported));
  check(!InklingChat::create(unsupported, unsupported_tokenizer), "unsupported template was accepted");
}

void test_turns() {
  const auto file = fixture();
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  check(chat.end_id() == end && chat.stop_id() == stop, "chat exposes its closing controls");
  auto history = test_value(chat.turn("Hallo", "Sei kurz.", true));
  check(test_value(chat.push('H')) == "H", "a new turn streams its answer text");
  history.insert(history.end(), {'H', 'i', end, stop});
  check(test_value(chat.push(0xc3)).empty(), "split scalar is held");
  // A follow-up repeats neither the system text nor the effort preamble.
  const auto next = test_value(chat.turn("Und <|end_message|>?", "Sei kurz.", false));
  check(test_value(chat.push('J')) == "J", "a new turn drops an unfinished scalar");
  history.insert(history.end(), next.begin(), next.end());
  Ids expected{system, text};
  const auto bytes = [&](std::string_view value) {
    for (char byte : value) expected.push_back(static_cast<unsigned char>(byte));
  };
  const auto controls = [&](std::initializer_list<int32_t> ids) { expected.insert(expected.end(), ids); };
  bytes("Sei kurz."); controls({end, system, text}); bytes("Thinking effort level: 0");
  controls({end, user, text}); bytes("Hallo"); controls({end, model, text}); bytes("Hi");
  controls({end, stop, user, text}); bytes("Und <|end_message|>?"); controls({end, model, text});
  check(history == expected, "multi-turn history follows the template with literal user controls");
  const auto bare = test_value(chat.turn("Hallo", std::nullopt, true));
  auto single = test_value(chat.prompt("Hallo"));
  single.insert(single.end(), {model, text});
  check(bare == single, "a first turn without system text matches the single-shot answer prompt");
}

void test_stream() {
  const auto file = fixture();
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  auto expected = test_value(chat.prompt("Guten Tag"));
  expected.insert(expected.end(), {model, text});
  check(test_value(chat.begin_answer("Guten Tag")) == expected && test_value(chat.push('D')) == "D",
        "answer continuation starts a model text segment and streams its first token");
  check(!chat.push(int32_t(tokenizer.size())), "out-of-range streamed token was accepted");
  for (const int32_t token : Ids{model, thinking, 'h', 'i', end, model, text})
    check(test_value(chat.push(token)).empty(), "hidden content and controls must stay out of stdout");
  check(test_value(chat.push('A')) == "A" && test_value(chat.push(0xc3)).empty() && test_value(chat.push(0xbc)) == "ü",
        "split two-byte sequence must stream as one scalar");
  check(test_value(chat.push(0xf0)).empty() && test_value(chat.push(0x9f)).empty() && test_value(chat.push(0x98)).empty() &&
        test_value(chat.push(0x80)) == "😀", "split four-byte sequence must stream as one scalar");
  check(test_value(chat.push(0xed)).empty() && test_value(chat.push('!')) == "�!", "invalid UTF-8 is replaced before flushing");
  check(test_value(chat.push(0xe2)).empty() && test_value(chat.push(end)) == "�" && test_value(chat.push('x')).empty() &&
        test_value(chat.push(stop)).empty(), "closing content flushes an incomplete scalar and suppresses trailing text");
  check(test_value(chat.push(model)).empty() && test_value(chat.push(text)).empty() && test_value(chat.push(0xe2)).empty() &&
        test_value(chat.finish()) == "�" && test_value(chat.finish()).empty(), "truncated generation finishes with valid UTF-8");
}

void test_sampling() {
  std::mt19937_64 first(73), second(73);
  const std::array logits{1000.0f, 1000.0f, 990.0f, -std::numeric_limits<float>::infinity()};
  check(!sample({}, std::nullopt, first), "empty sample logits were accepted");
  check(!sample(logits, 0.0, first), "invalid top-p was accepted");
  check(test_value(sample(logits, std::nullopt, first)) == 0, "greedy resolves ties to the first ID");
  check(test_value(sample(logits, 0.49, first)) == 0, "nucleus keeps the top token when it crosses the threshold");
  first.seed(73);
  std::array<bool, 2> seen{};
  for (int i = 0; i < 32; ++i) {
    const auto token = test_value(sample(logits, 0.9, first));
    check(token >= 0 && token < 2, "top-p samples only from the smallest qualifying nucleus");
    check(token == test_value(sample(logits, 0.9, second)), "identical seeds reproduce top-p draws");
    seen[size_t(token)] = true;
  }
  check(std::ranges::all_of(seen, [](bool value) { return value; }), "top-p samples both retained tokens");
  check(test_value(sample(std::array{-std::numeric_limits<float>::infinity(), -1000.0f}, 1.0, first)) == 1,
        "full-distribution sampling skips masked logits");
}

void test_kernel_totals() {
  using model_cli_detail::kernel_totals;
  check(kernel_totals(ModelProfile{}).empty(), "empty profile has no kernel totals");
  const ModelProfile profile{{{"qkv", 1.0, 0}, {"depth_mix", 2.5, 0}, {"qkv", 2.0, 0},
                              {"clip", 2.5, 0}}, 8.0};
  const auto totals = kernel_totals(profile);
  check(totals.size() == 3, "kernel totals merge repeated names");
  check(totals[0].name == "qkv" && totals[0].gpu_ms == 3.0 && totals[0].dispatches == 2,
        "slowest kernel sums time and dispatch count");
  check(totals[1].name == "clip" && totals[2].name == "depth_mix",
        "equal kernel times order by name");
}
}

// Option errors exit 2 before any model file is opened.
void test_speculator_options() {
  const auto run = [](std::vector<std::string> arguments) {
    arguments.insert(arguments.begin(), "zero");
    std::vector<char*> argv;
    for (auto& argument : arguments) argv.push_back(argument.data());
    return run_model_cli(int(argv.size()), argv.data());
  };
  const std::vector<std::string> base{"--gguf", "/zero-absent.gguf", "--prompt", "x", "--max-tokens", "4"};
  for (const std::vector<std::string>& extra : std::vector<std::vector<std::string>>{
           {"--mtp"}, {"--mtp", ""}, {"--mtp", "w", "--mtp", "w"}, {"--mtp", "w", "--ngram-draft"},
           {"--no-speculative", "--mtp", "w"}, {"--mtp", "w", "--top-p", "0.5"},
           {"--mtp", "w", "--expert-prefill"}, {"--mtp", "w", "--draft-tokens", "8"},
           {"--mtp", "w", "--draft-tokens", "0"}, {"--mtp-drafts", "3"},
           {"--mtp", "w", "--mtp-drafts", "0"}, {"--mtp", "w", "--mtp-drafts", "8"},
           {"--mtp", "w", "--mtp-drafts", "3", "--draft-tokens", "3"}}) {
    auto arguments = base;
    arguments.insert(arguments.end(), extra.begin(), extra.end());
    test_require(run(arguments) == 2, "invalid speculator options accepted: " + extra.back());
  }
  // A valid combination gets as far as opening the absent model.
  auto valid = base;
  valid.insert(valid.end(), {"--mtp", "/zero-absent.safetensors", "--draft-tokens", "7"});
  test_require(run(valid) == 1, "valid speculator options rejected");
  auto short_draft = base;
  short_draft.insert(short_draft.end(), {"--mtp", "/zero-absent.safetensors", "--mtp-drafts", "3"});
  test_require(run(short_draft) == 1, "--mtp-drafts rejected");
}

bool run_model_cli_tests() {
  test_speculator_options();
  test_kernel_totals();
  test_chat();
  test_stream();
  test_turns();
  test_sampling();
  return true;
}
}
