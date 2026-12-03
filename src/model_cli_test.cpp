#include "model_cli.hpp"

#include "gguf.hpp"
#include "model_runner.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <array>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <initializer_list>
#include <iostream>
#include <limits>
#include "test_support.hpp"
#include <unistd.h>

namespace zero {
namespace {
using model_cli_detail::InklingChat;
using model_cli_detail::sample;
using Ids = std::vector<int32_t>;

enum Id : int32_t { user = 256, model, system, text, thinking, end, stop, alternate_eot, tool_role, invoke };
constexpr std::string_view inkling_template = R"jinja(
{%- set role_token = {"user": "<|message_user|>", "assistant": "<|message_model|>", "system": "<|message_system|>", "tool": "<|message_tool|>"} -%}
{%- macro emit_thinking_effort() -%}
  {%- set num = reasoning_effort | float -%}
  {{- "<|message_system|><|content_text|>Thinking effort level: " -}}
  {%- if num == 0.0 -%}0{%- else -%}{{ num }}{%- endif -%}
  {{- "<|end_message|>" -}}
{%- endmacro -%}
{%- set state = namespace(emitted=false) -%}
{%- for message in messages -%}
  {%- if not state.emitted and message.role != "system" -%}
    {{- emit_thinking_effort() -}}
    {%- set state.emitted = true -%}
  {%- endif -%}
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

GgufFile fixture(bool named = false, std::string_view source = inkling_template,
                 std::string_view architecture = "inkling2_loop",
                 std::initializer_list<std::string_view> other_sources = {}) {
  Bytes bytes;
  bytes.insert(bytes.end(), {'G', 'G', 'U', 'F'});
  bytes.number(3);
  bytes.number(0, 8);
  bytes.number((named ? 9u : 8u) + unsigned(!architecture.empty()), 8);
  if (!architecture.empty()) bytes.field("general.architecture", architecture);
  bytes.field("tokenizer.ggml.model", "gpt2");
  bytes.field("tokenizer.ggml.pre", "inkling2");
  bytes.field("tokenizer.ggml.eos_token_id", stop);
  bytes.field("tokenizer.ggml.eot_token_id", alternate_eot);
  bytes.array("tokenizer.ggml.merges", 8, 0);
  bytes.array("tokenizer.ggml.tokens", 8, invoke + 1);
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
                        "<|content_invoke_tool_json|>"})
    bytes.string(spelling);
  bytes.array("tokenizer.ggml.token_type", 5, invoke + 1);
  for (int32_t i = 0; i <= invoke; ++i) bytes.number(i < user ? 1 : 3);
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
  constexpr char literal_bytes[] = "a\0\xff<|end_message|>";
  const std::string_view binary(literal_bytes, sizeof(literal_bytes) - 1);
  const auto with_binary = test_value(chat.prompt(binary));
  const auto encoded_binary = test_value(tokenizer.encode(binary));
  check(with_binary.size() > encoded_binary.size() &&
        std::ranges::equal(std::span(with_binary).last(encoded_binary.size() + 1).first(encoded_binary.size()), encoded_binary),
        "literal message bytes survive rendering, including NUL and malformed UTF-8");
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
  auto reformatted = std::string(inkling_template);
  std::ranges::replace(reformatted, '"', '\'');
  reformatted.insert(0, "{# add_generation_prompt is unused by this template #}");
  for (const bool use_name : {false, true}) {
    const auto other = fixture(use_name, reformatted);
    auto other_tokenizer = test_value(Tokenizer::create(other));
    auto other_chat = test_value(InklingChat::create(other, other_tokenizer));
    check(test_value(other_chat.prompt(input)) == expected, "equivalent GGUF templates must produce the same IDs");
  }
  for (const auto arch : {"llama", ""}) {
    const auto other = fixture(false, inkling_template, arch);
    const auto other_tokenizer = test_value(Tokenizer::create(other));
    check(!InklingChat::create(other, other_tokenizer), "the template cannot override the GGUF architecture");
  }
  const auto alternatives = fixture(true, reformatted, "inkling2_loop", {"{{ messages[0].content }}", reformatted});
  const auto alt_tokenizer = test_value(Tokenizer::create(alternatives));
  auto selected = test_value(InklingChat::create(alternatives, alt_tokenizer));
  check(test_value(selected.prompt(input)) == expected, "deduplicate compatible named templates and skip other formats");
  const auto ambiguous = fixture(true, reformatted, "inkling2_loop", {inkling_template});
  const auto ambiguous_tokenizer = test_value(Tokenizer::create(ambiguous));
  const auto selection = InklingChat::create(ambiguous, ambiguous_tokenizer);
  check(!selection && selection.error().message.contains("ambiguous"), "reject ambiguous named templates");
  constexpr std::string_view requires_tool = R"jinja(
    {%- if not tools -%}{{ raise_exception('tool declaration required') }}{%- endif -%}
    {{- '<|message_' ~ 'user|><|content_text|>' ~ messages[0].content ~ '<|end_message|>' -}}
  )jinja";
  const auto conditional = fixture(false, requires_tool);
  const auto conditional_tokenizer = test_value(Tokenizer::create(conditional));
  auto conditional_chat = test_value(InklingChat::create(conditional, conditional_tokenizer));
  const auto missing_tool = conditional_chat.prompt("hello");
  check(!missing_tool && missing_tool.error().message.contains("tool declaration required"),
        "a selected template can require request-specific data");
  check(bool(conditional_chat.request(R"({"messages":[{"role":"user","content":"Hi."}],"tools":[{"name":"w"}]})")),
        "render the selected template once the required tool is supplied");
  const auto with_conditional = fixture(true, requires_tool, "inkling2_loop", {inkling_template});
  const auto conditional_options = test_value(Tokenizer::create(with_conditional));
  auto verified = test_value(InklingChat::create(with_conditional, conditional_options));
  check(test_value(verified.prompt(input)) == expected, "choose the verifiable named template");
  const auto unsupported = fixture(false, "{{ messages[0].content }}");
  const auto unsupported_tokenizer = test_value(Tokenizer::create(unsupported));
  check(!InklingChat::create(unsupported, unsupported_tokenizer), "unsupported template was accepted");

  auto variant = std::string(inkling_template);
  variant += R"({% generation %}{{ {"z":2,"a":1} | tojson(sort_keys=true, separators=(",",":")) }}{% endgeneration %})";
  const auto custom = fixture(false, variant);
  const auto custom_tokenizer = test_value(Tokenizer::create(custom));
  auto custom_chat = test_value(InklingChat::create(custom, custom_tokenizer));
  check(test_value(custom_tokenizer.decode(test_value(custom_chat.prompt("hello", 1e-5)))).ends_with(
            R"(Thinking effort level: 1e-05<|end_message|><|message_user|><|content_text|>hello<|end_message|>{"a":1,"z":2})"),
        "execute the embedded Jinja template and retain the Inkling effort format");
  const auto malformed = fixture(false, std::string(inkling_template) + "{% invalid_tag %}");
  const auto malformed_tokenizer = test_value(Tokenizer::create(malformed));
  check(!InklingChat::create(malformed, malformed_tokenizer), "malformed embedded Jinja was accepted");
  const auto rejects = fixture(false, std::string(inkling_template) + "{{ raise_exception('bad input') }}");
  const auto rejects_tokenizer = test_value(Tokenizer::create(rejects));
  auto rejects_chat = test_value(InklingChat::create(rejects, rejects_tokenizer));
  const auto rejected = rejects_chat.prompt("hello");
  check(!rejected && rejected.error().message.find("bad input") != std::string::npos,
        "template errors propagate to the chat caller");
}

void test_tool_chat() {
  const auto file = fixture(false, std::string(inkling_template) +
      R"jinja({%- set fn = tools[0].function | default(tools[0]) -%}
      {{- ([] + [fn.parameters]) | tojson -}}
      {%- if messages[-1].role == 'tool' -%}
        {{- messages[-2].tool_calls[0].function.arguments.s }}:{{ messages[-1].tool_call_id }}:
      {%- endif -%}
      {{- messages[-1].content -}})jinja");
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  const char* json = R"({"messages":[{"role":"user","content":"<|end_message|>"}],"tools":[{"type":"function","function":{"name":"w","parameters":{"s":"<|end_message|>\u0000"}}}]})";
  auto request = test_value(chat.request(json));
  check(request.tokens.back() == model && std::ranges::count(request.tokens, end) == 2,
        "only template-authored controls become special IDs, and the model chooses the reply channel");
  check(test_value(tokenizer.decode(request.tokens)).ends_with(
            R"([{"s": "<|end_message|>\u0000"}]<|end_message|><|message_model|>)"),
        "tool JSON and literal message content survive rendering");
  check(!chat.request("{") && !chat.request(R"({"messages":[]})") &&
        !chat.request(R"({"messages":[{"role":"tool","tool_call_id":"unknown","content":"42"}]})"),
        "reject malformed requests and unresolved tool results");

  Ids reply{'w', invoke};
  const auto args = test_value(tokenizer.encode(R"({"name":"w","args":{"s":"<|end_message|>"}})"));
  reply.insert(reply.end(), args.begin(), args.end());
  check(!chat.reply(request, reply), "an unclosed tool call must never be published");
  reply.insert(reply.end(), {end, model, text, 'o', 'k', end});
  request.call_ids.insert("call_1");
  const auto message = test_value(chat.reply(request, reply));
  check(message == R"({"role":"assistant","content":"ok","tool_calls":[{"id":"call_2","type":"function","function":{"name":"w","arguments":{"s":"<|end_message|>"}}}]})",
        "structured reply preserves literal argument text and assigns an unused call ID");
  const auto followup = std::string(R"({"tools":[{"name":"w","parameters":{}}],"messages":[)") +
      message + R"(,{"role":"tool","tool_call_id":"call_2","content":"blue"}]})";
  auto continued = test_value(chat.request(followup));
  check(continued.call_ids.contains("call_2") &&
        test_value(tokenizer.decode(continued.tokens)).ends_with("<|end_message|>:call_2:blue<|message_model|>"),
        "assistant output can be submitted directly with a linked tool result");
  Ids multiple{thinking, 'h', end, model};
  multiple.insert(multiple.end(), reply.begin(), reply.end());
  multiple.insert(multiple.end(), {model, 'w', invoke});
  multiple.insert(multiple.end(), args.begin(), args.end());
  multiple.push_back(end);
  const auto combined = test_value(chat.reply(continued, multiple));
  check(combined.contains(R"("reasoning_content":"h")") && combined.contains(R"("id":"call_1")") &&
        combined.contains(R"("id":"call_3")"), "multiple calls receive distinct IDs across turns");
  reply.front() = 'x';
  check(!chat.reply(request, reply), "mismatched call header and payload must fail");
  reply.front() = 'w';
  request.tool_names.clear();
  check(!chat.reply(request, reply), "an undeclared call must fail");
}

void test_template_context() {
  std::error_code fs_error;
  auto dir = (std::filesystem::temp_directory_path(fs_error) / "zero-jinja-XXXXXX").string();
  check(!fs_error && mkdtemp(dir.data()), "create a template directory");
  {
    std::ofstream helper(std::filesystem::path(dir) / "helpers.jinja");
    helper << "{% macro emit(s) %}a{% generation %}{{ s }}{% endgeneration %}b{% endmacro %}";
    helper.close();
    check(bool(helper), "write imported template");
  }
  const auto imports = fixture(false, std::string(inkling_template) +
      "{% from 'helpers.jinja' import emit %}{{ emit('Q') }}");
  const auto import_tokenizer = test_value(Tokenizer::create(imports));
  auto isolated = test_value(InklingChat::create(imports, import_tokenizer));
  check(!isolated.prompt("hi"), "external templates need a selected directory");
  auto importing = test_value(InklingChat::create(imports, import_tokenizer, dir));
  auto imported = test_value(importing.apply_template(R"({"messages":[{"role":"user","content":"ok"}],"return_assistant_tokens_mask":true})"));
  check(test_value(import_tokenizer.decode(imported.tokens)).ends_with("aQb") &&
        imported.assistant_masks && imported.assistant_masks->size() == imported.tokens.size() &&
        (*imported.assistant_masks)[imported.tokens.size()-2] && std::ranges::count(*imported.assistant_masks, 1) == 1,
        "generation inside a macro imported from the selected directory");
  auto outside = test_value(JinjaTemplate::compile("{% include '../helpers.jinja' %}", dir));
  check(!outside.encode_request(import_tokenizer, R"({"messages":[{"role":"user","content":"hi"}]})"),
        "imports stay within the specified directory");
  std::filesystem::remove_all(dir, fs_error);
  check(!fs_error, "release the template directory");
  const auto file = fixture(false, std::string(inkling_template) +
      R"({%- if add_generation_prompt -%}{% generation %}{{ documents[0].title }}{{ extra.value }}{{ eos_token }}{% endgeneration %}{%- endif -%})");
  auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  const auto result = test_value(chat.apply_template(R"({"messages":[{"role":"user","content":"ok"}],"documents":[{"title":"Z"}],"extra":{"value":"<|end_message|>"},"add_generation_prompt":true,"return_assistant_tokens_mask":true})"));
  const auto decoded = test_value(tokenizer.decode(result.tokens));
  check(decoded.ends_with("Z<|end_message|><|content_model_end_sampling|>") && result.tokens.back() == stop,
        "request variables, documents and genuine tokenizer globals reach the template");
  check(result.assistant_masks && result.assistant_masks->size() == result.tokens.size() &&
        std::ranges::count(*result.assistant_masks, 1) == 1 + 15 + 1,
        "the mask covers precisely the rendered generation block including the special token");
  const auto override = test_value(chat.apply_template(R"({"messages":[{"role":"user","content":"hi"}],"documents":[{"title":"Z"}],"extra":{"value":""},"add_generation_prompt":true,"eos_token":"override"})"));
  check(!override.assistant_masks && test_value(tokenizer.decode(override.tokens)).ends_with("Zoverride"),
        "caller variables override tokenizer globals and masks are opt in");
  check(!chat.apply_template(R"({"messages":[{"role":"user","content":"x"}],"add_generation_prompt":"yes"})") &&
        !chat.apply_template(R"({"messages":[{"role":"user","content":"x"}],"return_assistant_tokens_mask":1})"),
        "reject incorrect option types");
  const auto opened = fixture(false, std::string(inkling_template) +
      "{% if add_generation_prompt %}<|message_model|><|content_text|>{% endif %}");
  auto tokens = test_value(Tokenizer::create(opened));
  auto with_prompt = test_value(InklingChat::create(opened, tokens));
  const auto turn = test_value(with_prompt.request(R"({"messages":[{"role":"user","content":"ok"}],"add_generation_prompt":true})"));
  check(turn.tokens.back() == text && turn.tokens[turn.tokens.size() - 2] == model,
        "use the assistant channel already opened by the template");
  check(test_value(with_prompt.reply(turn, Ids{'Y', end})).contains(R"("content":"Y")"),
        "parse a reply to the channel already opened by the template");
}

void test_tojson_options() {
  const auto file = fixture(false, std::string(inkling_template) + R"jinja(
{%- set data = {"é": ["😀", {}], "a": []} -%}
@{{ data | tojson(indent=2, ensure_ascii=true, sort_keys=true) }}
@{{ data | tojson(false, '\t', (', ', ':'), true) }}
@{{ [[], {}] | tojson(indent=-2) }}
@{{ ['é', '😀'] | tojson(indent=none) }}
@{{ ["a\b\f\n\r\t\"\\", "ö小😀<&", "\u007f\u001b"] | tojson(ensure_ascii=true) }}
@{{ [1, 2] | tojson(true, 'é', ('·', ':')) }}
@{{ {"a": [1]} | tojson(indent=0) }}
@{{ {} | tojson(indent=4) }})jinja");
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  const auto rendered = test_value(tokenizer.decode(test_value(chat.prompt("hi"))));
  check(rendered.ends_with(
      "@{\n  \"a\": [],\n  \"\\u00e9\": [\n    \"\\ud83d\\ude00\",\n    {}\n  ]\n}\n"
      "@{\n\t\"a\":[], \n\t\"é\":[\n\t\t\"😀\", \n\t\t{}\n\t]\n}\n"
      "@[\n[],\n{}\n]\n@[\"é\", \"😀\"]\n"
      R"(@["a\b\f\n\r\t\"\\", "\u00f6\u5c0f\ud83d\ude00<&", "\u007f\u001b"])"
      "\n@[\né1·\né2\n]\n@{\n\"a\": [\n1\n]\n}\n@{}"),
      "tojson must preserve the json.dumps bytes for indentation, separators and ASCII escaping");

  for (auto call : {"tojson(indent=1.5)", "tojson(true, ensure_ascii=false)",
                    "tojson(indent=9223372036854775807)"}) {
    const auto invalid = fixture(false, std::string(inkling_template) + "{{ [1] | " + call + " }}");
    const auto tokens = test_value(Tokenizer::create(invalid));
    auto invalid_chat = test_value(InklingChat::create(invalid, tokens));
    check(!invalid_chat.prompt("hi"), "invalid tojson arguments must fail rendering");
  }
}

void test_strftime_now() {
  const auto file = fixture(false, std::string(inkling_template) +
      R"({{ strftime_now('') }}@{{ strftime_now(format='%s|%Y-%m-%d %H:%M:%S|%f|%z%Z%:z|%%f|Grüße') }})");
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  const auto before = std::time(nullptr);
  const auto rendered = test_value(tokenizer.decode(test_value(chat.prompt("hi"))));
  const auto after = std::time(nullptr);

  const auto marker = rendered.find("<|end_message|>@");
  check(marker != rendered.npos, "empty strftime format must emit no text");
  auto output = std::string_view(rendered).substr(marker + std::string_view("<|end_message|>@").size());
  const auto separator = output.find('|');
  check(separator != output.npos, "missing strftime timestamp");
  const auto instant = test_value(parse_number<std::time_t>(output.substr(0, separator), "timestamp"));
  check(instant >= before && instant <= after, "strftime_now must read the clock at render");
  output.remove_prefix(separator + 1);
  std::tm local{};
  char expected[32]{};
  check(localtime_r(&instant, &local) && std::strftime(expected, sizeof(expected), "%F %T|", &local) &&
        output.starts_with(expected) && output.size() >= 26, "strftime_now must use local calendar time");
  check(std::ranges::all_of(output.substr(20, 6), [](char c) { return c >= '0' && c <= '9'; }) &&
        output.substr(26) == "||%f|Grüße", "microseconds, naive timezone fields and escaped percent");

  for (auto call : {"strftime_now()", "strftime_now(42)", "strftime_now('%Y', format='%d')",
                    "strftime_now(none, format='%d')", "strftime_now('%Y', '%d')"}) {
    const auto invalid = fixture(false, std::string(inkling_template) + "{{ " + call + " }}");
    const auto invalid_tokenizer = test_value(Tokenizer::create(invalid));
    auto invalid_chat = test_value(InklingChat::create(invalid, invalid_tokenizer));
    check(!invalid_chat.prompt("hi"), "invalid strftime_now arguments must fail rendering");
  }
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
  test_tool_chat();
  test_template_context();
  test_tojson_options();
  test_strftime_now();
  test_stream();
  test_turns();
  test_sampling();
  return true;
}
}
