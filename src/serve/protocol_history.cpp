#include "serve/protocol_input.hpp"
#include "serve/protocol.hpp"

namespace zero::serve::protocol {
namespace {
[[nodiscard]] Result<std::string> content(Element value, bool messages=false) {
  std::string_view plain;
  if (!value.get(plain)) return std::string(plain);
  Array parts;
  if (value.get(parts)) return failure("expected text or an array of text blocks");
  std::string result;
  for (auto part:parts) {
    const auto type=text(part,"type");
    if (type!="text" && (messages || (type!="input_text" && type!="output_text")))
      return failure("only text content blocks are supported");
    if (part["text"].get(plain)) return failure("a text block needs text");
    result+=plain;
  }
  return result;
}
std::string message(std::string_view role, std::string_view body, std::string extra={}) {
  return "{\"role\":"+json_quote(role)+",\"content\":"+json_quote(body)+extra+"}";
}
[[nodiscard]] Result<std::string> call(Element item,bool messages) {
  const auto id=text(item,messages?"id":"call_id"), name=text(item,"name");
  const auto input=field(item,messages?"input":"arguments");
  if (id.empty() || name.empty() || !input || (messages ? !input->is_object() : !input->is_string()))
    return failure("a function call needs an ID, a name and arguments");
  return "{\"id\":"+json_quote(id)+",\"type\":\"function\",\"function\":{\"name\":"+json_quote(name)+
    ",\"arguments\":"+simdjson::minify(*input)+"}}";
}
[[nodiscard]] Result<std::string> result(Element item,bool messages) {
  const auto id=text(item,messages?"tool_use_id":"call_id");
  const auto output=field(item,messages?"content":"output");
  if (id.empty() || !output) return failure("a tool result needs a call ID and text");
  ZERO_ASSIGN(body,content(*output,messages));
  if (const auto error=field(item,"is_error")) {
    bool failed=false;
    if (error->get(failed)) return failure("is_error must be a boolean");
    if (failed) body="Tool error: "+body;
  }
  return message("tool",body,",\"tool_call_id\":"+json_quote(id));
}
[[nodiscard]] Status anthropic(Element item,std::string& list) {
  const auto role=text(item,"role");
  const auto value=field(item,"content");
  // Claude Code adds system messages between turns; they are rendered where they stand.
  if (role=="system" && value) {
    ZERO_ASSIGN(body,content(*value,true));
    append(list,message("system",body));
    return {};
  }
  if ((role!="user" && role!="assistant") || !value) return failure("each message needs a user or assistant role and content");
  if (value->is_string()) {
    append(list,message(role,text(item,"content")));
    return {};
  }
  Array parts;
  if (value->get(parts) || !parts.size()) return failure("message content needs text or blocks");
  std::string body,calls,reasoning;
  bool seen_text=false,has_results=false;
  for (auto part:parts) {
    const auto type=text(part,"type");
    std::string_view piece;
    if (type=="text" && !part["text"].get(piece)) {
      body+=piece;
      seen_text=true;
    } else if (type=="thinking" && role=="assistant" && !part["thinking"].get(piece)) {
      reasoning+=piece;
    } else if (type=="tool_use" && role=="assistant") {
      ZERO_ASSIGN(tool,call(part,true));
      append(calls,tool);
    } else if (type=="tool_result" && role=="user" && !seen_text) {
      ZERO_ASSIGN(tool,result(part,true));
      append(list,tool);
      has_results=true;
    } else return failure("unsupported or misplaced message content block");
  }
  std::string extra;
  if (!calls.empty()) extra+=",\"tool_calls\":["+calls+"]";
  if (!reasoning.empty()) extra+=",\"reasoning_content\":"+json_quote(reasoning);
  if (!has_results || seen_text) append(list,message(role,body,extra));
  return {};
}

// Consecutive function_call items belong to one assistant turn. Keeping them
// together lets the chat template match parallel results by call ID.
[[nodiscard]] Status responses(Array items,std::string& list) {
  std::string calls,body,reasoning;
  bool assistant=false;
  auto flush=[&] {
    if (!assistant && calls.empty() && reasoning.empty()) return;
    std::string extra;
    if (!calls.empty()) extra+=",\"tool_calls\":["+calls+"]";
    if (!reasoning.empty()) extra+=",\"reasoning_content\":"+json_quote(reasoning);
    append(list,message("assistant",body,extra));
    assistant=false;
    calls.clear();body.clear();reasoning.clear();
  };
  const size_t count=items.size();
  size_t position=0;
  for (auto item:items) {
    ++position;
    const auto type=text(item,"type"), role=text(item,"role");
    if (type=="function_call") {
      ZERO_ASSIGN(tool,call(item,false));
      append(calls,tool);
    } else if (type=="function_call_output") {
      flush();
      ZERO_ASSIGN(tool,result(item,false));
      append(list,tool);
    } else if (type=="compaction_trigger") {
      // The summary instruction takes its place (translate_compact); it can only come last.
      if (position!=count) return failure("a compaction_trigger item must be the last input item");
      continue;
    } else if (type=="compaction" || type=="context_compaction") {
      // The summary is plain text in encrypted_content (see the compact endpoint).
      std::string_view summary;
      if (item["encrypted_content"].get(summary)) return failure("a compaction item needs string encrypted_content");
      flush();
      append(list,message("user",std::string(compaction_context)+std::string(summary)));
    } else if (type=="reasoning") {
      if (field(item,"encrypted_content")) return failure("encrypted reasoning is unsupported");
      Array parts;
      if (item["content"].get(parts)) return failure("expected reasoning text content");
      for (auto part:parts) {
        std::string_view piece;
        if (text(part,"type")!="reasoning_text" || part["text"].get(piece)) return failure("invalid reasoning content");
        reasoning+=piece;
      }
    } else {
      if ((field(item,"type") && type!="message") ||
          (role!="assistant" && role!="system" && role!="developer" && role!="user"))
        return failure("unsupported input item or message role");
      const auto parts=field(item,"content");
      if (!parts) return failure("a message needs content");
      ZERO_ASSIGN(value,content(*parts));
      if (role!="assistant" || assistant || !calls.empty()) flush();
      if (role=="assistant") { assistant=true; body=std::move(value); }
      else append(list,message(role,value));
    }
  }
  flush();
  return {};
}
}

Result<std::string> history(Element root,bool messages) {
  std::string list;
  if (const auto system=field(root,messages?"system":"instructions")) {
    if (!messages && !system->is_string()) return failure("instructions must be text");
    ZERO_ASSIGN(body,content(*system,true));
    append(list,message("system",body));
  }
  if (!messages && root["input"].is_string()) {
    append(list,message("user",text(root,"input")));
  } else {
    Array items;
    if (root[messages?"messages":"input"].get(items) || !items.size())
      return failure(messages?"messages must be a nonempty array":"input must be text or a nonempty array");
    if (messages) {
      for (auto item:items) ZERO_CHECK(anthropic(item,list));
    } else ZERO_CHECK(responses(items,list));
  }
  return "["+list+"]";
}
}
