#include "serve/constraints.hpp"
#include "serve/grammar.hpp"
#include "serve/json_document.hpp"
#include "serve/json.hpp"
#include "serve/tool_schema.hpp"

#include <algorithm>
#include <simdjson.h>

namespace zero::serve {
Status prepare_constraints(std::string_view body,ApiRequest& request,const RequestDefaults& defaults) {
  simdjson::dom::parser parser;
  simdjson::dom::element root,value;
  if (parser.parse(body.data(),body.size()).get(root)) return failure("invalid request JSON");
  std::string_view choice="auto", named;
  if (!root["tool_choice"].get(value) && !value.is_null()) {
    if (!value.get(choice)) {
      if (choice!="auto" && choice!="none" && choice!="required") {
        if (!defaults.ignore_unsupported) return failure("tool_choice must be auto, none, required or a named function");
        choice="auto";
      }
    } else {
      std::string_view type;
      if (value["type"].get(type) || type!="function" || value["function"]["name"].get(named) || named.empty()) {
        if (!defaults.ignore_unsupported) return failure("invalid named tool_choice");
        choice="auto";
      } else choice="required";
    }
  }
  bool formatted=false;
  if (!root["response_format"].get(value) && !value.is_null()) {
    std::string_view type;
    formatted=!value["type"].get(type) && type=="json_schema";
  }
  simdjson::dom::array tools;
  const bool has_tools=!root["tools"].get(value) && !value.is_null();
  if (has_tools && value.get(tools)) return failure("tools must be an array");
  std::optional<JsonDocument> document;
  if (formatted || has_tools && tools.size() && choice!="none") {
    ZERO_ASSIGN(parsed,JsonDocument::parse(body)); document.emplace(std::move(parsed));
  }
  if (has_tools && tools.size() && choice!="none") {
    ZERO_ASSIGN(source,document->member("/tools"));
    if (!source) return failure("missing tool definitions");
    request.tools_json=std::move(*source);
    ZERO_CHECK(collect_tool_schemas(request.tools_json,request.schemas,request.validators));
  }
  if (!named.empty() && !request.validators.contains(named)) return failure("named tool_choice must name an offered function");
  if (choice=="required" && request.validators.empty()) return failure("required tool_choice needs at least one offered function");
  const bool strict=std::ranges::any_of(request.validators,[](const auto& entry){return entry.second.strict;});
  std::string schema;
  std::string answer_schema;
  if (formatted) {
    std::string_view name;
    if (root["response_format"]["json_schema"]["name"].get(name) || name.empty()) return failure("json_schema needs a nonempty name");
    simdjson::dom::element flag;
    if (!root["response_format"]["json_schema"]["strict"].get(flag) && !flag.is_null()) {
      bool enabled=false; if (flag.get(enabled)) return failure("json_schema strict must be a boolean");
    }
    ZERO_ASSIGN(source,document->member("/response_format/json_schema/schema"));
    if (!source) return failure("json_schema needs a schema");
    schema=std::move(*source);
    answer_schema=schema;
    if (choice=="required") return failure("JSON response formatting cannot be combined with forced tool selection");
  }
  const bool tool_constraint=choice=="required" || strict ||
      (defaults.constrain_tools || formatted) && !request.validators.empty();
  if (!tool_constraint && !formatted) return {};
  if (!request.stop.empty()) return failure("custom stop strings are not supported with constrained generation");
  if (tool_constraint) {
    const std::string answer_key=formatted ? "content" : "final_answer";
    std::vector<std::string> branches;
    for (const auto& [name,tool] : request.validators) {
      if (!named.empty() && name!=named) continue;
      ZERO_ASSIGN(parameters,expand_grammar_schema(tool.source));
      branches.push_back("{\"type\":\"object\",\"properties\":{\"name\":{\"const\":"+json_quote(name)+
          "},\"parameters\":"+parameters+"},\"required\":[\"name\",\"parameters\"],\"additionalProperties\":false}");
    }
    if (choice!="required") {
      std::string content=R"({"type":"string"})";
      if (formatted) { ZERO_ASSIGN(expanded,expand_grammar_schema(schema)); content=std::move(expanded); }
      branches.push_back("{\"type\":\"object\",\"properties\":{\"" + answer_key + "\":"+content+
          "},\"required\":[\"" + answer_key + "\"],\"additionalProperties\":false}");
    }
    schema="{\"oneOf\":[";
    for (size_t i=0;i<branches.size();++i) { if(i)schema+=','; schema+=branches[i]; }
    schema+="]}";
    request.constraint_reply=ApiRequest::ConstraintReply::tool;
    request.constraint_content_json=formatted;
    request.format_instruction="Return one JSON object for this turn. For a tool call use {\"name\":FUNCTION_NAME,\"parameters\":ARGUMENT_OBJECT}.";
    if (choice=="required") request.format_instruction+=" Call "+(named.empty()?std::string("one of the offered functions"):std::string(named))+".";
    else request.format_instruction+=" For a final answer use {\"" + answer_key + "\":ANSWER}. Use this only after completing the user's requested work. "
        "Complete every requested lookup or action before answering. When a request covers multiple items, "
        "call the relevant function for each item whose required information is still missing. "
        "A result for one item does not supply details for another item. Missing information requires a lookup; "
        "do not treat it as evidence that the information does not exist. "
        "Use the returned results and do not invent facts for items you have not checked. "
        "When a lookup, file inspection, edit or command execution is pending, issue its function call now. "
        "A statement that you will perform an action must be a function call, not a final answer.";
    if (!formatted && choice=="auto") {
      request.format_instruction+=
          " Call one function at a time, even for independent tasks. Once all requested actions have succeeded, "
          "report the results immediately without repeating successful calls. Start pending work directly with a function call.";
      request.followup_instruction=
          "The next user message starts a new request. No tools have run for it yet. "
          "Earlier plans and summaries do not establish that work was performed. "
          "If the user requests an action, call the first necessary function now. "
          "Report edits, command results, or test outcomes only after receiving matching tool results. "
          "If no action is needed, answer directly.";
    }
    if (formatted) request.format_instruction+=" The answer must match this JSON response schema: "+answer_schema;
    request.format_instruction="Available functions: "+request.tools_json+"\n\n"+request.format_instruction;
  } else {
    request.constraint_reply=ApiRequest::ConstraintReply::json;
    request.format_instruction="Return one JSON value matching this schema: "+schema;
  }
  ZERO_ASSIGN(validator,JsonSchema::compile(schema)); request.response_schema.emplace(std::move(validator));
  ZERO_ASSIGN(grammar,compile_grammar(schema,request.thinking)); request.grammar.emplace(std::move(grammar));
  return {};
}
}
