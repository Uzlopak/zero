#include "serve/constrained_history.hpp"
#include "serve/json_document.hpp"
#include "serve/json.hpp"
#include <simdjson.h>
#include <algorithm>
#include <unordered_map>
#include <vector>

namespace zero::serve {
namespace {
using Element=simdjson::dom::element;
struct ToolResult {
  size_t position;
  std::string message;
};
bool text_result(Element message) {
  Element value;
  if(message["content"].get(value))return false;
  if(value.is_string())return true;
  simdjson::dom::array parts;
  if(value.get(parts))return false;
  for(const auto part:parts) {
    std::string_view type;
    if(!part.is_string()&&(part["type"].get(type)||type!="text"))return false;
  }
  return true;
}
std::string pointer_key(std::string_view key) {
  std::string out;for(char c:key)out+=c=='~'?"~0":c=='/'?"~1":std::string(1,c);return out;
}
[[nodiscard]] Result<std::string> content(Element message) {
  Element value;if(message["content"].get(value)||value.is_null())return std::string{};
  std::string_view text;if(!value.get(text))return std::string(text);
  simdjson::dom::array parts;if(value.get(parts))return failure("assistant content must be text or text parts");
  std::string out;for(const auto part:parts) {
    if(!part.get(text)){out+=text;continue;}
    if(part["text"].get(text))return failure("assistant content parts must contain text");
    out+=text;
  }
  return out;
}
}
Result<std::string> constrained_tool_history(std::string_view json, bool wrap_answers) {
  ZERO_ASSIGN(document,JsonDocument::parse(json));
  simdjson::dom::parser parser;Element root;simdjson::dom::array messages;
  if(parser.parse(json).get(root)||root["messages"].get(messages))return failure("invalid constrained tool history");
  Element flag;
  if(!root["__zero_constrained_tools"].get(flag)) {
    bool normalized=false;
    if(flag.get(normalized)||!normalized)return failure("invalid constrained history marker");
    return std::string(json);
  }
  const auto raw=[&](const std::string& path)->Result<std::string>{
    ZERO_ASSIGN(value,document.member(path));if(!value)return failure("missing constrained history field: "+path);return std::move(*value);
  };
  std::string out=R"({"messages":[)";
  size_t index=0,emitted=0;
  // Match Qwen4's parallel result ordering before constrained rendering hides tool_calls.
  std::unordered_map<std::string_view,size_t> order;
  std::vector<ToolResult> results;
  bool sortable=true;
  const auto flush=[&] {
    if(sortable&&results.size()>1)std::ranges::stable_sort(results,{},&ToolResult::position);
    for(const auto& result:results) {
      if(emitted++)out+=',';
      out+=result.message;
    }
    results.clear();
    sortable=true;
  };
  for(const auto message:messages) {
    const std::string base="/messages/"+std::to_string(index++);
    std::string_view role;simdjson::dom::array calls;
    const bool assistant=!message["role"].get(role)&&role=="assistant";
    if(role=="tool") {
      std::string_view id;
      const auto match=message["tool_call_id"].get(id)?order.end():order.find(id);
      sortable=sortable&&match!=order.end()&&text_result(message);
      ZERO_ASSIGN(text,raw(base));
      results.emplace_back(match==order.end()?0:match->second,std::move(text));
      continue;
    }
    flush();
    if(emitted++)out+=',';
    if(assistant)order.clear();
    const bool has_calls=assistant&&!message["tool_calls"].get(calls)&&calls.size();
    std::string history;
    if(has_calls || (assistant && wrap_answers)) {
      ZERO_ASSIGN(text,content(message));
      // Text alongside a call is commentary. Only a standalone answer ends a turn.
      if(!text.empty())history=has_calls ? "{\"content\":"+json_quote(text)+"}\n" :
          "{\"final_answer\":"+json_quote(text)+"}";
    }
    if(has_calls) {
      size_t call_index=0;
      for(const auto call:calls) {
        std::string_view id;
        if(!call["id"].get(id)&&!id.empty())order.emplace(id,call_index);
        std::string_view name;if(call["function"]["name"].get(name))return failure("historical tool call needs a function name");
        ZERO_ASSIGN(arguments,raw(base+"/tool_calls/"+std::to_string(call_index++)+"/function/arguments"));
        if(call_index>1)history+='\n';
        history+="{\"name\":"+json_quote(name)+",\"parameters\":"+arguments+"}";
      }
    }
    simdjson::dom::object fields;if(message.get(fields))return failure("history messages must be objects");
    out+='{';bool first=true,has_content=false;
    for(auto [key,value]:fields) {
      (void)value;if(!first)out+=',';first=false;out+=json_quote(key)+":";
      has_content|=key=="content";
      if(!history.empty()&&key=="content")out+=json_quote(history);
      else {ZERO_ASSIGN(text,raw(base+"/"+pointer_key(key)));out+=text;}
    }
    if(!history.empty()&&!has_content){if(!first)out+=',';out+="\"content\":"+json_quote(history);}
    out+='}';
  }
  flush();
  out+=']';simdjson::dom::object fields;if(root.get(fields))return failure("history request must be an object");
  for(auto [key,value]:fields)if(key!="messages") {
    (void)value;ZERO_ASSIGN(text,raw("/"+pointer_key(key)));out+=","+json_quote(key)+":"+text;
  }
  return out+",\"__zero_constrained_tools\":true}";
}
}
