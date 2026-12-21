#include "serve/protocol_input.hpp"
#include "serve/protocol.hpp"

namespace zero::serve::protocol {
namespace {
[[nodiscard]] Status tools(std::string& out,Element root,bool messages,const JsonDocument& source) {
  if (const auto definitions=field(root,"tools")) {
    Array entries;
    if (definitions->get(entries)) return failure("tools must be an array");
    std::string list;
    size_t index=0;
    for (auto tool:entries) {
      if (messages) ZERO_CHECK(check_keys(tool,{"name","type","description","input_schema","strict","cache_control","defer_loading"}));
      else ZERO_CHECK(check_keys(tool,{"name","type","description","parameters","strict"}));
      if (messages ? field(tool,"type") && text(tool,"type")!="custom" : text(tool,"type")!="function")
        return failure("only client function tools are supported");
      // A deferred tool is offered like any other.
      if (const auto deferred=field(tool,"defer_loading")) {
        bool flag=false;
        if (deferred->get(flag)) return failure("defer_loading must be boolean");
      }
      const auto name=text(tool,"name");
      if (name.empty()) return failure("tools need a name");
      std::string definition="{\"type\":\"function\",\"function\":{\"name\":"+json_quote(name);
      for (auto key:{"description","strict"})
        if (const auto value=field(tool,key)) definition+=","+json_quote(key)+":"+simdjson::minify(*value);
      // Preserve exact decimal limits and schema literals through the conversion.
      ZERO_ASSIGN(schema,source.member("/tools/"+std::to_string(index++)+(messages?"/input_schema":"/parameters")));
      if (messages && !schema) return failure("a tool needs input_schema");
      if (schema) definition+=",\"parameters\":"+*schema;
      append(list,definition+"}}");
    }
    out+=",\"tools\":["+list+"]";
  }
  if (const auto choice=field(root,"tool_choice")) {
    std::string_view type;
    if (!messages && !choice->get(type)) {
      if (type!="auto" && type!="none" && type!="required") return failure("unsupported tool_choice");
      out+=",\"tool_choice\":"+json_quote(type);
      return {};
    }
    if (messages) ZERO_CHECK(check_keys(*choice,{"type","name","disable_parallel_tool_use"}));
    else ZERO_CHECK(check_keys(*choice,{"type","name"}));
    type=text(*choice,"type");
    if (messages && (type=="auto" || type=="none" || type=="any")) {
      out+=",\"tool_choice\":"+json_quote(type=="any"?"required":type);
    } else if (type==(messages?"tool":"function") && !text(*choice,"name").empty()) {
      out+=",\"tool_choice\":{\"type\":\"function\",\"function\":{\"name\":"+json_quote(text(*choice,"name"))+"}}";
    } else return failure("invalid tool_choice");
    if (const auto flag=field(*choice,"disable_parallel_tool_use")) {
      bool disabled=false;
      if (flag->get(disabled)) return failure("disable_parallel_tool_use must be boolean");
      out+=disabled?",\"parallel_tool_calls\":false":",\"parallel_tool_calls\":true";
    }
  }
  return {};
}
[[nodiscard]] Status response_options(std::string& out,Element root,const JsonDocument& source) {
  ZERO_CHECK(check_keys(root,{"model","input","instructions","stream","temperature","top_p","max_output_tokens",
      "tools","tool_choice","parallel_tool_calls","text","reasoning","store","background","truncation","metadata","user","include","top_logprobs",
      "prompt_cache_key","client_metadata"}));
  // Client hints. Zero caches by token prefix, so a cache key or turn metadata changes nothing.
  if (const auto key=field(root,"prompt_cache_key"); key && !key->is_string())
    return failure("prompt_cache_key must be a string");
  if (const auto data=field(root,"client_metadata"); data && !data->is_object())
    return failure("client_metadata must be an object");
  for (auto key:{"store","background"})
    if (const auto option=field(root,key)) {
      bool flag=false;
      if (option->get(flag) || flag) return failure(std::string(key)+" must be false");
    }
  if (field(root,"truncation") && text(root,"truncation")!="disabled") return failure("automatic truncation is unsupported");
  const auto alternatives=field(root,"top_logprobs");
  bool scores=alternatives.has_value();
  if (const auto include=field(root,"include")) {
    Array fields;
    if (include->get(fields)) return failure("include must be an array");
    for (auto item:fields) {
      std::string_view name;
      if (item.get(name)) return failure("unsupported response include");
      // Zero has no encrypted reasoning to return; the reasoning text is replayed as it is.
      if (name=="reasoning.encrypted_content") continue;
      if (name!="message.output_text.logprobs") return failure("unsupported response include");
      scores=true;
    }
  }
  if (scores) out+=",\"logprobs\":true";
  if (alternatives) out+=",\"top_logprobs\":"+simdjson::minify(*alternatives);
  if (const auto parallel=field(root,"parallel_tool_calls")) out+=",\"parallel_tool_calls\":"+simdjson::minify(*parallel);
  if (const auto reasoning=field(root,"reasoning")) {
    ZERO_CHECK(check_keys(*reasoning,{"effort","summary"}));
    if (const auto summary=field(*reasoning,"summary"); summary && !summary->is_string())
      return failure("reasoning summary must be a string");
    if (auto effort=field(*reasoning,"effort")) out+=",\"reasoning_effort\":"+simdjson::minify(*effort);
  }
  if (const auto options=field(root,"text")) {
    ZERO_CHECK(check_keys(*options,{"format"}));
    if (const auto format=field(*options,"format")) {
      const auto type=text(*format,"type");
      if (type=="json_schema") {
        ZERO_CHECK(check_keys(*format,{"type","name","schema","strict","description"}));
        ZERO_ASSIGN(data,source.member("/text/format"));
        if (!data) return failure("missing response schema");
        out+=",\"response_format\":{\"type\":\"json_schema\",\"json_schema\":"+*data+"}";
      } else if (type=="text" || type=="json_object") {
        ZERO_CHECK(check_keys(*format,{"type"}));
        out+=",\"response_format\":{\"type\":"+json_quote(type)+"}";
      } else return failure("unsupported text format");
    }
  }
  return {};
}
[[nodiscard]] Status message_options(std::string& out,Element root) {
  ZERO_CHECK(check_keys(root,{"model","messages","system","stream","temperature","top_p","top_k","max_tokens",
      "tools","tool_choice","stop_sequences","thinking","metadata","cache_control","output_config","context_management"}));
  // The effort is checked and not applied: it must not turn thinking on for every request.
  if (const auto output=field(root,"output_config")) {
    ZERO_CHECK(check_keys(*output,{"effort"}));
    const auto effort=text(*output,"effort");
    if (effort!="low" && effort!="medium" && effort!="high" && effort!="xhigh" && effort!="max")
      return failure("unsupported output effort");
  }
  // Zero always keeps the thinking it is sent, so only that edit is a no-op.
  if (const auto management=field(root,"context_management")) {
    ZERO_CHECK(check_keys(*management,{"edits"}));
    Array edits;
    if ((*management)["edits"].get(edits)) return failure("context_management needs edits");
    for (auto edit:edits) {
      ZERO_CHECK(check_keys(edit,{"type","keep"}));
      if (text(edit,"type")!="clear_thinking_20251015" || text(edit,"keep")!="all")
        return failure("unsupported context management edit");
    }
  }
  if (const auto stop=field(root,"stop_sequences")) {
    if (!stop->is_array()) return failure("stop_sequences must be an array");
    out+=",\"stop\":"+simdjson::minify(*stop);
  }
  if (const auto k=field(root,"top_k")) out+=",\"top_k\":"+simdjson::minify(*k);
  if (const auto thinking=field(root,"thinking")) {
    ZERO_CHECK(check_keys(*thinking,{"type","budget_tokens","display"}));
    const auto type=text(*thinking,"type");
    if (type=="disabled" && !field(*thinking,"budget_tokens")) out+=",\"enable_thinking\":false";
    else if (type=="enabled") {
      uint64_t budget=0;
      if ((*thinking)["budget_tokens"].get(budget) || !budget || budget>UINT32_MAX)
        return failure("thinking needs a positive budget_tokens");
      out+=",\"enable_thinking\":true,\"reasoning_budget\":"+std::to_string(budget);
    } else if (type!="adaptive" || field(*thinking,"budget_tokens")) return failure("unsupported thinking mode");
  }
  return {};
}
}

namespace {
// A summary is free text: structured output and forced tool calls are refused, never silently dropped.
[[nodiscard]] Status compaction_request(Element root,bool triggered) {
  if (const auto options=field(root,"text")) {
    const auto format=field(*options,"format");
    const auto type=format ? text(*format,"type") : std::string_view{};
    if (type=="json_schema" || type=="json_object") return failure("compaction does not support structured output");
  }
  if (const auto choice=field(root,"tool_choice"); choice && !(choice->is_string() && (text(root,"tool_choice")=="auto" || text(root,"tool_choice")=="none")))
    return failure("compaction needs tool_choice auto or none");
  // Only the trigger form streams: its one item is sent when the summary is complete.
  if (const auto streaming=field(root,"stream");streaming && !triggered) {
    bool enabled=false;
    if (!streaming->get(enabled) && enabled) return failure("compaction does not support stream");
  }
  return {};
}
// With `compact`, the rendered conversation is followed by one summary request; nothing before it changes.
[[nodiscard]] Result<std::string> build(std::string_view body,bool messages,bool counting,bool compact) {
  simdjson::dom::parser parser;
  Element root;
  if (parser.parse(body.data(),body.size()).get(root) || !root.is_object()) return failure("expected a JSON object");
  ZERO_ASSIGN(source,JsonDocument::parse(body));
  ZERO_ASSIGN(items,history(root,messages));
  if (compact) {
    ZERO_CHECK(compaction_request(root,compaction_trigger(body).has_value()));
    items.pop_back();
    items+=",{\"role\":\"user\",\"content\":"+json_quote(compaction_instruction)+"}]";
  }
  std::string out="{\"messages\":"+items;
  if (messages) ZERO_CHECK(message_options(out,root));
  else ZERO_CHECK(response_options(out,root,source));
  ZERO_CHECK(tools(out,root,messages,source));
  if (field(root,"model") && text(root,"model").empty()) return failure("model must be a nonempty string");
  for (auto key:{"model","temperature","top_p"})
    if (const auto value=field(root,key)) out+=","+json_quote(key)+":"+simdjson::minify(*value);
  if (const auto limit=field(root,messages?"max_tokens":"max_output_tokens")) {
    uint64_t n=0;
    if (limit->get(n) || !n || n>UINT32_MAX) return failure("invalid output token limit");
    out+=",\"max_completion_tokens\":"+std::to_string(n);
  } else if (messages && !counting) return failure("max_tokens is required");
  else if (compact) out+=",\"max_completion_tokens\":"+std::to_string(compaction_default_tokens);
  if (const auto streaming=field(root,"stream")) {
    bool enabled=false;
    if (streaming->get(enabled)) return failure("stream must be boolean");
    if (enabled && !counting && !compact) out+=",\"stream\":true,\"stream_options\":{\"include_usage\":true}";
  }
  return out+"}";
}
}

std::optional<bool> compaction_trigger(std::string_view body) {
  simdjson::dom::parser parser;
  Element root;
  Array items;
  if (parser.parse(body.data(),body.size()).get(root) || root["input"].get(items)) return {};
  std::string_view last;
  for (auto item:items) last=text(item,"type");
  if (last!="compaction_trigger") return {};
  bool stream=false;
  if (root["stream"].get(stream)) stream=false;
  return stream;
}

Result<std::string> translate(std::string_view body,bool messages,bool counting) { return build(body,messages,counting,false); }
Result<std::string> translate_compact(std::string_view body) { return build(body,false,false,true); }
}
