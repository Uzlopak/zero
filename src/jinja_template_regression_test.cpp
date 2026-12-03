#include "inkling_chat_test_fixture.hpp"
#include "model_chat.hpp"
#include "model_cli.hpp"
#include "test_support.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <sstream>

namespace zero::inkling_chat_test {
namespace {
using model_cli_detail::InklingChat;
using Ids = std::vector<int32_t>;

void test_rendering() {
  const auto file = fixture();
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto compile = [&](std::string_view source) {
    return test_value(JinjaTemplate::compile(source, {}, tokenizer.named_special_tokens()));
  };
  auto values = compile(R"({{ messages[0].content|length }}{{ 'yes' if messages[0].content == 'A<B' else 'no' }}:{{messages[0].content|tojson}}:1 << 2)");
  auto prompt = test_value(values.encode(tokenizer, "A<B", {}, true, 0));
  const auto request = R"({"messages":[{"role":"user","content":"A<B"}]})";
  auto structured = test_value(values.encode_request(tokenizer, request));
  test_require(test_value(tokenizer.decode(prompt)) == R"(3yes:"A<B":1 << 2)" && structured.tokens == prompt,
        "evaluate raw text and preserve template-authored angle brackets in both paths");
  auto specials = compile("{{ mask_token }}{{ messages[0].content }}<|future|>");
  auto ids = test_value(specials.encode(tokenizer, "[MASK]", {}, true, 0));
  test_require(ids.front() == invoke + 1 && std::ranges::count(ids, invoke + 1) == 1 &&
        test_value(tokenizer.decode(ids)) == "[MASK][MASK]<|future|>", "tokenize configured spellings by origin");
  test_require(test_value(specials.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"[MASK]"}]})")).tokens == ids,
        "known and unknown control spellings agree between paths");
  auto masks = compile("{% macro m() %}B {% generation %}B{% endgeneration %}{% endmacro %}{{m()}}");
  auto masked = test_value(masks.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"x"}],"return_assistant_tokens_mask":true})"));
  test_require(masked.assistant_masks == std::vector<uint8_t>{0,0,1}, "mask the emitted occurrence in a buffered macro");
  auto hidden = compile("{% set unused %}{% generation %}X{% endgeneration %}{% endset %}X{{return_assistant_tokens_mask is defined}}");
  auto unused = test_value(hidden.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"x"}],"return_assistant_tokens_mask":true})"));
  test_require(unused.tokens == test_value(hidden.encode_request(tokenizer, request)).tokens &&
        std::ranges::count(*unused.assistant_masks, 1) == 0, "discarded capture and tokenizer options do not affect output");
  auto aliases = compile("{{ messages[0].reasoning_content }}:{{ messages[0].thinking }}");
  auto alias = test_value(aliases.encode_request(tokenizer, R"({"messages":[{"role":"assistant","content":"","reasoning":"yes"}]})"));
  test_require(test_value(tokenizer.decode(alias.tokens)) == "yes:yes", "normalize reasoning aliases");
  const auto multiple = fixture(false, inkling_template, "inkling2_loop", {}, std::string(inkling_template) + "TOOL");
  const auto mt = test_value(Tokenizer::create(multiple));
  auto selected = test_value(InklingChat::create(multiple, mt));
  auto tools = test_value(selected.apply_template(R"({"messages":[{"role":"user","content":"x"}],"tools":[]})"));
  test_require(test_value(mt.decode(tools.tokens)).ends_with("TOOL") &&
        !test_value(mt.decode(test_value(selected.apply_template(request)).tokens)).ends_with("TOOL"),
        "select the tool template for requests with a non-null tools list");
  auto chat = test_value(InklingChat::create(file, tokenizer));
  auto call = test_value(chat.request(R"({"messages":[{"role":"user","content":"x"}],"tools":[{"name":"f"}]})"));
  Ids generated{'f', invoke};
  generated.append_range(test_value(tokenizer.encode(R"({"name":"f","args":{"nested":{"x":1,"x":2}}})")));
  generated.push_back(end);
  test_require(!chat.reply(call, generated), "reject generated duplicate argument keys before publication");
  auto history_file = fixture(false, std::string(inkling_template) + "{{messages|length}}<|message_model|><|content_text|>");
  auto ht = test_value(Tokenizer::create(history_file));
  auto h = test_value(InklingChat::create(history_file, ht));
  auto first = test_value(h.turn("hello", {}, true));
  test_require(std::ranges::count(first, model) == 1, "reuse the template-authored assistant header");
  (void)test_value(h.push('Y'));
  auto next = test_value(h.turn("again", {}, false));
  test_require(test_value(ht.decode(next)).ends_with("3<|message_model|><|content_text|>"), "render followups with the true message history");
  test_require(h.needs_replay(), "a changed template prefix requires a fresh prefill");

  auto joined = compile("<|message_user|>{{messages[0].content}}|end_message|>");
  auto partial = test_value(joined.encode(tokenizer, "<", {}, true, 0));
  test_require(partial.front() == user && !std::ranges::contains(partial, end) &&
        test_value(tokenizer.decode(partial)) == "<|message_user|><|end_message|>",
        "literal user text ending in a partial delimiter stays ordinary across output boundaries");
  auto clock = compile("{% generation %}{{ strftime_now('%f') }}{% endgeneration %}");
  auto timestamp = test_value(clock.encode_request(tokenizer,
      R"({"messages":[{"role":"user","content":""}],"return_assistant_tokens_mask":true})"));
  test_require(timestamp.assistant_masks == std::vector<uint8_t>(6, 1),
        "generation mask and canonical output observe the same timestamp");
  auto captured = compile("{% set v %}{% generation %}abc{% endgeneration %}{% endset %}{{v|length}}:{{v}}");
  auto replay = test_value(captured.encode_request(tokenizer,
      R"({"messages":[{"role":"user","content":""}],"return_assistant_tokens_mask":true})"));
  test_require(test_value(tokenizer.decode(replay.tokens)) == "3:abc" &&
        replay.assistant_masks == std::vector<uint8_t>({0,0,1,1,1}),
        "using a capture in a computation and then emitting it keeps its original mask");
  auto lookup = compile("{{data['A<B']}}");
  auto keyed = test_value(lookup.encode_request(tokenizer, R"({"messages":[{"role":"user","content":""}],"data":{"A<B":"found"}})"));
  test_require(test_value(tokenizer.decode(keyed.tokens)) == "found", "preserve map keys during template lookup");
}

void test_rejected_followup() {
  const auto file = fixture(false, std::string(inkling_template) +
      "{{ raise_exception('bad input') if messages[-1].content == 'bad' else '' }}");
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto chat = test_value(InklingChat::create(file, tokenizer));
  std::vector<std::string> accepted;
  const ChatBackend backend{
      [&](std::string_view input, const ChatStream&) -> Result<ChatReply> {
        ZERO_ASSIGN(ids, chat.turn(input, {}, accepted.empty(), 90));
        if (!accepted.empty()) test_require(!chat.needs_replay() && ids.front() == user,
                                     "a rejected turn must preserve the reusable token prefix");
        accepted.emplace_back(input);
        ZERO_CHECK(chat.push('Y'));
        chat.close_turn(stop);
        return ChatReply{};
      }, []() -> Status { return {}; }};
  std::istringstream input("hello\nbad\n" + std::string(100, 'x') + "\ngood\n/exit\n");
  std::ostringstream output, info;
  test_require(run_chat_loop(input, output, info, {}, backend).has_value() &&
        accepted == std::vector<std::string>{"hello", "good"} && info.str().contains("bad input") &&
        info.str().contains("context"), "an interactive session accepts a correction after a recoverable render or capacity error");
}

void test_provenance_branches() {
  const auto file = fixture();
  const auto tokenizer = test_value(Tokenizer::create(file));
  auto compile = [&](std::string_view s) {
    return test_value(JinjaTemplate::compile(s, {}, tokenizer.named_special_tokens()));
  };
  const auto request = R"({"messages":[{"role":"user","content":"[MASK]"}],"return_assistant_tokens_mask":true})";
  auto generation = compile("{% set v %}{% generation %}X{% endgeneration %}{% endset %}"
                            "{% if v=='X' %}{{v}}{% else %}X{% endif %}");
  test_require(test_value(generation.encode_request(tokenizer, request)).assistant_masks == std::vector<uint8_t>{1},
               "observe the branch selected by the original generated value");
  auto conditional = compile("{{ mask_token if messages[0].content==mask_token else messages[0].content }}");
  test_require(test_value(conditional.encode_request(tokenizer, request)).tokens == Ids{invoke + 1},
               "a conditional returning the global still emits the configured special ID");
  auto tail = compile("[{{messages[0].content}}");
  test_require(test_value(tail.encode(tokenizer, "MASK]", {}, true, 0)) == test_value(tokenizer.encode("[MASK]")),
               "user text completing a template prefix is literal");
  auto interior = compile("[M{{messages[0].content}}]");
  test_require(test_value(interior.encode(tokenizer, "ASK", {}, true, 0)) == test_value(tokenizer.encode("[MASK]")),
               "a literal insertion inside two template fragments remains ordinary BPE");
  auto inner_request = test_value(interior.encode_request(tokenizer, R"({"messages":[{"role":"user","content":"ASK"}]})"));
  test_require(inner_request.tokens == test_value(tokenizer.encode("[MASK]")), "structured input inside a control stays literal");
  auto upper = compile("{{messages[0].content|upper}}");
  test_require(test_value(upper.encode(tokenizer, "[mask]", {}, true, 0)) == test_value(tokenizer.encode("[MASK]")),
               "case conversion of user text retains its literal origin");
  auto binary = compile("ZJINJA_0_!{{messages[0].content}}");
  test_require(test_value(binary.encode(tokenizer, "\xff", {}, true, 0)) == test_value(tokenizer.encode("ZJINJA_0_!\xff")),
               "template literals cannot collide with the placeholder for a malformed byte");
  const auto named = fixture(true, inkling_template, "inkling2_loop", {"tool_use"}, std::string(inkling_template) + "TOOLS");
  const auto nt = test_value(Tokenizer::create(named));
  auto chat = test_value(InklingChat::create(named, nt));
  const auto tools = test_value(chat.apply_template(R"({"messages":[{"role":"user","content":"x"}],"tools":[]})"));
  test_require(test_value(nt.decode(tools.tokens)).ends_with("TOOLS"), "select tool_use from a named list without a default");
}

}

void test_jinja_regressions() {
  test_rendering();
  test_rejected_followup();
  test_provenance_branches();
}
}
