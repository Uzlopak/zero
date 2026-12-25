#include "serve/tool_schema.hpp"
#include "serve/grammar.hpp"
#include "serve/json.hpp"
#include "serve/reply.hpp"
#include "serve/json_document.hpp"

#include <simdjson.h>

#include <iostream>

namespace zero::serve {
namespace {
std::string parameter_type(simdjson::dom::element root, simdjson::dom::element schema, uint32_t depth = 0) {
  if (depth >= 32) return {};
  std::string_view type, reference;
  if (!schema["type"].get(type)) return std::string(type);
  if (simdjson::dom::array alternatives; !schema["type"].get(alternatives)) {
    for (auto item : alternatives)
      if (!item.get(type) && type != "string") return "json";
    return "string";
  }
  if (!schema["$ref"].get(reference) && reference.starts_with("#/")) {
    simdjson::dom::element target;
    if (!root.at_pointer(reference.substr(1)).get(target)) return parameter_type(root, target, depth + 1);
  }
  return {};
}

constexpr std::string_view any_object = R"({"type":"object"})";
struct Call { std::string_view name; std::string parameters; };

std::string envelope(std::span<const Call> calls, std::string_view answer) {
  std::string schema = "{\"oneOf\":[";
  for (const auto& call : calls) {
    if (schema.back() != '[') schema += ',';
    schema += "{\"type\":\"object\",\"properties\":{\"name\":{\"const\":" + json_quote(call.name) + "},\"parameters\":" +
              call.parameters + "},\"required\":[\"name\",\"parameters\"],\"additionalProperties\":false}";
  }
  if (!answer.empty()) {
    if (schema.back() != '[') schema += ',';
    schema += answer;
  }
  return schema + "]}";
}
}

Result<std::optional<ToolGrammar>> compile_tool_grammar(const ToolValidators& validators, std::string_view named,
    std::string_view answer, bool thinking, bool best_effort) {
  std::vector<Call> calls;
  for (const auto& [name, tool] : validators) {
    if (!named.empty() && name != named) continue;
    auto parameters = expand_grammar_schema(tool.source);
    if (!parameters && !best_effort) return std::unexpected(parameters.error());
    calls.push_back({name, parameters ? std::move(*parameters) : std::string(any_object)});
  }
  auto schema = envelope(calls, answer);
  auto grammar = compile_grammar(schema, thinking);
  if (!grammar && best_effort) {
    for (auto& call : calls)
      if (const auto alone = compile_grammar(envelope({&call, 1}, answer), thinking); !alone) {
        std::cerr << "--constrain-tools: tool '" << call.name << "' takes any object: " << alone.error().message << '\n';
        call.parameters = any_object;
      }
    schema = envelope(calls, answer);
    grammar = compile_grammar(schema, thinking);
    if (!grammar) {
      std::cerr << "--constrain-tools: these tools are served without constraints: " << grammar.error().message << '\n';
      return std::nullopt;
    }
  }
  if (!grammar) return std::unexpected(grammar.error());
  return ToolGrammar{std::move(schema), std::move(*grammar)};
}

Status collect_tool_schemas(std::string_view tools, ToolSchemas& types, ToolValidators& validators) {
  ZERO_ASSIGN(document,JsonDocument::parse(tools));
  simdjson::dom::parser parser;
  simdjson::dom::array list;
  if (parser.parse(tools.data(), tools.size()).get(list)) return failure("tools must be an array");
  size_t index=0;
  for (auto tool : list) {
    simdjson::dom::element function, parameters, strict, kind;
    std::string_view name, type;
    if (!tool["type"].get(kind) && (kind.get(type) || type != "function"))
      return failure("only function tools are supported");
    const bool wrapped=!tool["function"].get(function);
    if (!wrapped) function = tool;
    const std::string path="/"+std::to_string(index++)+(wrapped?"/function":"");
    if (function["name"].get(name) || name.empty()) return failure("a tool needs a nonempty function name");
    if (validators.contains(name)) return failure("duplicate tool name: " + std::string(name));
    bool enabled=false;
    if (!function["strict"].get(strict) && !strict.is_null() && strict.get(enabled)) return failure("strict must be a boolean");
    std::string schema = R"({"type":"object","additionalProperties":false})";
    const bool has_parameters = !function["parameters"].get(parameters);
    if (has_parameters) {
      if (!parameters.is_object()) return failure("function parameters must be a schema object");
      ZERO_ASSIGN(source,document.member(path+"/parameters"));
      if (!source) return failure("missing tool parameter schema");
      schema = std::move(*source);
    }
    ZERO_ASSIGN(compiled, JsonSchema::compile(schema));
    validators.emplace(std::string(name), ToolDefinition{std::move(compiled),schema,enabled});
    auto& fields = types[std::string(name)];
    simdjson::dom::object properties;
    if (!has_parameters || parameters["properties"].get(properties)) continue;
    for (auto [key, property] : properties) {
      const auto encoding = parameter_type(parameters, property);
      if (!encoding.empty()) fields[std::string(key)] = encoding;
    }
  }
  return {};
}

Status validate_tool_call(const ToolCall& call, const ToolValidators& validators) {
  const auto found = validators.find(call.name);
  if (found == validators.end()) return failure("the model generated an unknown tool: " + call.name, ErrorCode::validation);
  simdjson::dom::parser parser;
  simdjson::dom::object arguments;
  if (parser.parse(call.arguments).get(arguments))
    return failure("tool arguments must be a JSON object", ErrorCode::validation);
  if (const auto status = found->second.validator.validate(call.arguments); !status)
    return failure("tool '" + call.name + "': " + status.error().message, ErrorCode::validation);
  return {};
}
}
