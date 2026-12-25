#include "serve/grammar.hpp"
#include "serve/json_schema.hpp"
#include "reference/base/grammar.hpp"
#include "core/test_support.hpp"

#include <iostream>

namespace {
using namespace zero;
using namespace zero::serve;
void check(std::string_view source, std::initializer_list<std::string_view> good,
           std::initializer_list<std::string_view> bad) {
  const auto grammar = test_value(compile_grammar(source));
  const auto oracle = test_value(JsonSchema::compile(source));
  for (const auto text : good) {
    test_require(grammar_accepts(grammar, text), "grammar rejected " + std::string(text));
    test_ok(oracle.validate(text));
  }
  for (const auto text : bad) test_require(!grammar_accepts(grammar, text), "grammar accepted " + std::string(text));
}
}

int main() {
  check(R"({"type":"object","properties":{"command":{"type":"string"},"timeout":{"type":"integer","minimum":1,"maximum":120}},
    "required":["command"],"additionalProperties":false})",
    {R"({"command":"echo hello"})", R"({"command":"printf \"hi\"\n","timeout":120})"},
    {R"({})", R"({"command":1})", R"({"command":"x","timeout":0})", R"({"command":"x","timeout":121})",
     R"({"command":"x","extra":1})", R"({"command":"x","command":"y"})"});
  check(R"({"$defs":{"id":{"type":"integer","minimum":-3,"maximum":9}},"type":"array",
    "items":{"$ref":"#/$defs/id"},"minItems":1,"maxItems":3})",
    {"[0]", "[-3,9,1]"}, {"[]", "[10]", "[-4]", "[0,1,2,3]", "[\"1\"]"});
  check(R"({"type":"string","minLength":2,"maxLength":4,"pattern":"^[a-z]+$"})",
    {R"("ab")", R"("abcd")"}, {R"("a")", R"("abcde")", R"("aB")", R"("\u0061b")"});
  check(R"({"type":"object","properties":{"kind":{"enum":["number","text"]},"value":{"type":["string","integer"]}},
    "required":["kind","value"],"additionalProperties":false,
    "if":{"properties":{"kind":{"const":"text"}}},"then":{"properties":{"value":{"type":"string"}}},
    "else":{"properties":{"value":{"type":"integer","minimum":0}}}})",
    {R"({"kind":"text","value":"hello"})", R"({"kind":"number","value":1})"},
    {R"({"kind":"text","value":1})", R"({"kind":"number","value":"hello"})", R"({"kind":"number","value":-1})"});
  check(R"({"oneOf":[{"type":"integer"},{"type":"string"}],"not":{"enum":[0,"forbidden"]}})",
    {"1", "-1", R"("allowed")"}, {"0", R"("forbidden")", "null", "[]"});
  check(R"({"type":"string","not":{"const":"\n"}})", {R"("x")", R"("é")"}, {R"("\n")", R"("\u000a")"});
  check(R"({"type":"number","minimum":-1.25,"exclusiveMaximum":1.5})",
    {"-1.25", "0", "1.499999999999999999999999999"}, {"-1.2500000000000000001", "1.5", "2"});
  check(R"({"oneOf":[{"type":"integer"},{"type":"number"}]})",
    {"0.1", "1.000000000000000000000000000001"}, {"0", "1", "1.0"});
  check(R"({"type":"integer"})", {"9999999999999999999999999999999999999999"}, {"1.1", "-0"});
  for(const auto* source:{
      R"({"$defs":{"n":{"type":"integer","maximum":9}},"allOf":[{"minimum":5}],"$ref":"#/$defs/n"})",
      R"({"$defs":{"n":{"type":"integer","maximum":9}},"$ref":"#/$defs/n","allOf":[{"minimum":5}]})"})
    check(source,{"5","9"},{"0","4","10"});
  check(R"({"type":"object","properties":{"a":{"type":"integer"},"b":{"type":"string"}},
    "dependentRequired":{"a":["b"]},"additionalProperties":false})",
    {"{}", R"({"a":1,"b":"x"})"}, {R"({"a":1})"});
  const auto thinking=test_value(compile_grammar(R"({"type":"boolean"})",true));
  test_require(grammar_accepts(thinking,"reason</think>\ntrue") && !grammar_accepts(thinking,"reason</think>x</think>true"),
      "the reasoning prefix closes at the first marker before JSON output");
  for (const auto* unsupported : {R"({"type":"string","format":"email"})", R"({"$ref":"https://example.invalid/x"})",
       R"({"type":"string","pattern":"^(a)\1$"})", R"({"type":"object","additionalProperties":{"type":"string"}})"})
    test_require(!compile_grammar(unsupported), "unsupported constraints must fail before streaming");
  // Short bounds too large to spell out together use the device counter, and bound just as exactly.
  const auto wide=test_value(compile_grammar(R"({"type":"object","properties":{"channel":{"type":"string","maxLength":256},
    "cursor":{"type":"string","maxLength":256},"q":{"type":"string","maxLength":256}},"additionalProperties":false})"));
  test_require(grammar_accepts(wide,"{}"),"all the bounded strings are optional");
  for (const std::string key : {"channel","cursor","q"}) {
    const auto text=[&](size_t length) { return "{\""+key+"\":\""+std::string(length,'x')+"\"}"; };
    test_require(grammar_accepts(wide,text(256)),"a short bound is inclusive: "+key);
    test_require(!grammar_accepts(wide,text(257)),"a short bound holds: "+key);
  }
  std::cout << "grammar compiler tests passed\n";
}
