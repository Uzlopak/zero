#include "serve/json_schema.hpp"
#include "core/test_support.hpp"

#include <iostream>

namespace {
using namespace zero;
using namespace zero::serve;

void nested_arguments() {
  const auto schema = test_value(JsonSchema::compile(R"({
    "$defs":{"item":{"type":"object","properties":{"id":{"type":"integer","minimum":1}},
      "required":["id"],"additionalProperties":false}},
    "type":"object","properties":{
      "items":{"type":"array","items":{"$ref":"#/$defs/item"},"minItems":1,"uniqueItems":true},
      "mode":{"enum":["read","write"]},"note":{"type":["string","null"],"maxLength":2}},
    "required":["items","mode"],"additionalProperties":false})"));
  test_ok(schema.validate(R"({"items":[{"id":1}],"mode":"read","note":"éé"})"));
  const auto copy = schema;
  test_ok(copy.validate(R"({"items":[{"id":2}],"mode":"write","note":null})"));
  for (const auto* invalid : {R"({"mode":"read"})", R"({"items":[],"mode":"read"})",
       R"({"items":[{"id":"1"}],"mode":"read"})", R"({"items":[{"id":0}],"mode":"read"})",
       R"({"items":[{"id":1},{"id":1}],"mode":"read"})", R"({"items":[{"id":1,"extra":0}],"mode":"read"})",
       R"({"items":[{"id":1}],"mode":"delete"})", R"({"items":[{"id":1}],"mode":"read","extra":0})",
       R"({"items":[{"id":1}],"mode":"read","note":"ééé"})"})
    test_require(!schema.validate(invalid), invalid);
  const auto error = schema.validate(R"({"items":[{"id":0}],"mode":"read"})");
  test_require(!error && error.error().message.find("/items/0/id") != std::string::npos, "instance path in error");
}

void combinations() {
  const auto schema = test_value(JsonSchema::compile(R"({"allOf":[
    {"type":"object","required":["kind","value"]},
    {"if":{"properties":{"kind":{"const":"text"}}},
      "then":{"properties":{"value":{"type":"string","pattern":"^[a-z]+$"}}},
      "else":{"properties":{"value":{"type":"integer","minimum":0,"maximum":9}}}},
    {"not":{"properties":{"kind":{"const":"forbidden"}}}}]})"));
  test_ok(schema.validate(R"({"kind":"text","value":"abc"})"));
  test_ok(schema.validate(R"({"kind":"number","value":3})"));
  for (const auto* invalid : {R"({"kind":"text","value":"ABC"})", R"({"kind":"number","value":10})",
       R"({"kind":"forbidden","value":3})", R"({"kind":"text","value":3})"})
    test_require(!schema.validate(invalid), invalid);
  const auto one = test_value(JsonSchema::compile(R"({"oneOf":[{"type":"integer"},{"minimum":0}]})"));
  test_ok(one.validate("-1"));
  test_require(!one.validate("1"), "oneOf requires exactly one match");
  const auto any = test_value(JsonSchema::compile(R"({"anyOf":[{"const":null},{"const":"ok"}]})"));
  test_ok(any.validate("null"));
  test_require(!any.validate("false"), "anyOf rejects no match");
}

void invalid_documents() {
  for (const auto* invalid : {"{", R"({"type":"typo"})", R"({"minLength":-1})", R"({"pattern":"["})",
       R"({"$ref":"file:///etc/passwd"})", R"({"$ref":"https://example.invalid/schema"})",
       R"({"$schema":"https://example.invalid/draft"})", R"({"type":"string","type":"integer"})",
       R"({"format":"unknown-format"})"})
    test_require(!JsonSchema::compile(invalid), invalid);
  const auto accept = test_value(JsonSchema::compile("true"));
  test_ok(accept.validate(R"({"value":null})"));
  for (const auto* invalid : {"{", R"({"value":1,"value":2})", R"({"nested":{"value":1,"value":2}})"})
    test_require(!accept.validate(invalid), "malformed or duplicate JSON keys");
  const auto reject = test_value(JsonSchema::compile("false"));
  test_require(!reject.validate("null"), "false schema rejects all values");
  const auto email = test_value(JsonSchema::compile(R"({"type":"string","format":"email"})"));
  test_ok(email.validate(R"("user@example.com")"));
  test_require(!email.validate(R"("invalid")"), "format assertions are enforced");
  test_ok(accept.validate(R"({"$serde_json::private::Number":"an ordinary object member"})"));
  const auto fractional = test_value(JsonSchema::compile(R"({"type":"number","not":{"type":"integer"}})"));
  test_ok(fractional.validate("1.000000000000000000000000000001"));
}
}

int main() {
  nested_arguments();
  combinations();
  invalid_documents();
  std::cout << "JSON schema tests passed\n";
}
