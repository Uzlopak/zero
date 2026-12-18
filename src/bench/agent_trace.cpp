#include "bench/agent_trace.hpp"
#include "serve/json_document.hpp"
#include <fstream>
#include <simdjson.h>

namespace zero::agent {
namespace {
bool uuid(std::string_view id) {
  if(id.size()!=36 || id[14]!='4' || !std::string_view("89abAB").contains(id[19])) return false;
  for(size_t i=0;i<36;++i) {
    if(i==8 || i==13 || i==18 || i==23) {
      if(id[i]!='-') return false;
    } else if(!std::string_view("0123456789abcdefABCDEF").contains(id[i])) return false;
  }
  return true;
}
Result<Turn> parse_turn(simdjson::dom::element value,size_t index) {
  simdjson::dom::object obj;
  if(value.get(obj)) return failure("expected turn object");
  Turn t;
  bool seeded=false,has_tool=false;
  std::optional<std::string_view> last_tool;
  for(auto [key,v]:obj) {
    if(key=="session_id" || key=="tool_result") {
      std::string_view text;
      if(v.get(text)) return failure("invalid "+std::string(key));
      (key=="session_id"?t.session:t.tool)=text;
      if(key=="tool_result") has_tool=true;
    } else if(key=="tokens" || key=="messages") {
      simdjson::dom::array items;
      if(v.get(items) || !items.size()) return failure("expected nonempty input array");
      if(key=="messages") {
        for(auto item:items) {
          std::string_view role,content;
          if(!item.is_object() || item["role"].get(role)) return failure("invalid message");
          if(role=="tool" && !item["content"].get(content)) last_tool=content;
        }
        t.messages=simdjson::minify(v);
      } else {
        for(auto item:items) {
          uint64_t token;
          if(item.get(token) || token>INT32_MAX) return failure("invalid token");
          t.tokens.push_back(uint32_t(token));
        }
      }
    } else if(key=="temperature") {
      if(v.get(t.temperature) || t.temperature<0 || t.temperature>2) return failure("invalid temperature");
    } else if(key=="expect_rejection") {
      if(v.get(t.reject)) return failure("invalid expected rejection");
    } else {
      uint64_t n;
      if(v.get(n)) return failure("expected unsigned "+std::string(key));
      if(key=="seed") {t.seed=n;seeded=true;continue;}
      if(n>UINT32_MAX) return failure("field exceeds uint32");
      if(key=="parent" || key=="after") {
        if(n>=index) return failure("dependency must refer to an earlier turn");
        (key=="parent"?t.parent:t.after)=size_t(n);
      } else if(key=="arrival_ms") t.arrival_ms=uint32_t(n);
      else if(key=="tool_delay_ms") t.delay_ms=uint32_t(n);
      else if(key=="max_tokens") t.limit=uint32_t(n);
      else if(key=="cancel_after") t.cancel_after=uint32_t(n);
      else return failure("unknown turn field "+std::string(key));
    }
  }
  if(has_tool && (!last_tool || *last_tool!=t.tool)) return failure("tool_result differs from the last tool message");
  if(!uuid(t.session) || !seeded || !t.limit || t.tokens.empty()==t.messages.empty() ||
     t.cancel_after>t.limit || (t.delay_ms && !t.parent && !t.after) || (t.reject && t.cancel_after))
    return failure("invalid UUIDv4, input, seed, dependency or output budget");
  for(auto& c:t.session) if(c>='A' && c<='F') c=char(c+32);
  return t;
}
}
Result<Trace> parse_trace(std::string_view text) {
  // Reject duplicate members before simdjson lookup, including inside the chat history.
  ZERO_CHECK(serve::JsonDocument::parse(text));
  simdjson::dom::parser parser;
  simdjson::dom::object root;
  simdjson::dom::array turns;
  uint64_t version;
  if(parser.parse(text).get(root) || root.size()!=2 || root["version"].get(version) || version!=1 ||
     root["turns"].get(turns) || !turns.size() || turns.size()>128) return failure("expected trace v1 with 1..128 turns");
  Trace result;
  for(auto v:turns) {
    auto t=parse_turn(v,result.size());
    if(!t) return failure("turn "+std::to_string(result.size())+": "+t.error().message);
    if(!result.empty() && result.front().messages.empty()!=t->messages.empty())
      return failure("use one transport per trace");
    result.push_back(std::move(*t));
  }
  return result;
}
Result<std::string> read_trace(const std::string& path) {
  std::ifstream input(path,std::ios::binary|std::ios::ate);
  const auto size=input.tellg();
  if(size<=0 || size>64*1024*1024) return failure("missing, empty or oversized trace: "+path);
  std::string text(size_t(size),' ');
  if(!input.seekg(0).read(text.data(),std::streamsize(text.size()))) return failure("cannot read "+path);
  return text;
}
}
