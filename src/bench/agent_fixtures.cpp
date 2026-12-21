#include "bench/agent_trace.hpp"
#include "serve/json.hpp"
#include <algorithm>
#include <format>

namespace zero::agent {
namespace {
using serve::json_quote;
std::string tokens(uint32_t n,uint32_t agent=0,uint32_t suffix=0) {
  std::string ids="\"tokens\":[";
  for(uint32_t i=0;i<n;++i) {
    if(i) ids+=',';
    ids+=std::to_string(i?100+i*7%2000:50+agent);
  }
  for(uint32_t i=0;i<16 && suffix;++i) ids+=","+std::to_string(3000+16*suffix+i);
  return ids+"]";
}
std::string message(std::string_view role,std::string_view content) {
  return "{\"role\":"+json_quote(role)+",\"content\":"+json_quote(content)+"}";
}
std::string result(uint32_t step,const std::string& text) {
  const auto id=json_quote("read_"+std::to_string(step));
  return R"(,{"role":"assistant","content":null,"tool_calls":[{"id":)"+id+
      R"(,"type":"function","function":{"name":"read","arguments":"{\"path\":\"calc.hpp\"}"}}]},{"role":"tool","tool_call_id":)"+id+
      ",\"content\":"+json_quote(text)+"}";
}
constexpr std::string_view tool_list=
    R"([{"type":"function","function":{"name":"read","description":"Read a file.","parameters":{"type":"object","properties":{"path":{"type":"string"}},"required":["path"]}}},)"
    R"({"type":"function","function":{"name":"edit","description":"Replace text in a file.","parameters":{"type":"object","properties":{"path":{"type":"string"},"old":{"type":"string"},"new":{"type":"string"}},"required":["path","old","new"]}}}])";
// Requests of a client compaction: one agent, the same system message and tools throughout.
// The summary request is the history plus an instruction (OpenCode), the same without
// tools (Codex, "compaction-codex"), or the history without its kept steps ("compaction-ui",
// the web UI's `compactionCut`; a step is a user message or an assistant message with its
// tool results). The last request keeps those steps verbatim behind a summary message.
struct Request {std::string messages,tools,extra;};
std::vector<Request> compaction(std::string_view name,uint32_t prefix,size_t first) {
  std::string repo="Review this local C++ project.\n";
  for(unsigned j=0;j<prefix/16;++j) repo+=std::format("int file_{}(int a) {{return a + {};}}\n",j,j);
  const auto system=message("system",repo);
  const std::string tools(tool_list);
  const auto calls=[](unsigned step){return result(step,std::format("calc.hpp revision {}\nif (x < 0) sum += x;",step));};
  const auto tool_result=[](unsigned step){return ",\"tool_result\":"+json_quote(std::format("calc.hpp revision {}\nif (x < 0) sum += x;",step));};
  const auto open=message("user","Inspect calc.hpp and calc_test.cpp. Fix sum_positive and test mixed signs.");
  const auto done=message("assistant","The fix ignores negatives. Tests cover mixed signs.");
  const auto next=message("user","Now make sum_positive ignore zero as well.");
  const std::string kept=","+next+calls(4);
  std::string history=system+","+open;
  std::vector<Request> out;
  const auto link=[&](std::string extra){return (out.empty()?"":",\"parent\":"+std::to_string(first+out.size()-1))+extra;};
  out.push_back({history,tools,link("")});
  for(unsigned step=1;step<=3;++step) {
    history+=calls(step);
    out.push_back({history,tools,link(tool_result(step))});
  }
  history+=","+done;
  const auto before_kept=history;
  history+=kept;
  out.push_back({before_kept+","+next,tools,link("")});
  out.push_back({history,tools,link(tool_result(4))});
  const auto instruction=message("user","Summarize the conversation so far so work can continue from the summary alone.");
  const bool ui=name=="compaction-ui",codex=name=="compaction-codex";
  out.push_back({(ui?before_kept:history)+","+instruction,codex?"":tools,link("")});
  const auto summary=message("user","This conversation was compacted. Summary of the earlier exchange:\n\n"
      "The user asked to fix sum_positive in calc.hpp and test mixed signs. The function now skips negative values "
      "and the tests cover mixed signs. The follow-up is to skip zero as well.");
  out.push_back({system+","+summary+kept+","+message("user","Run the tests and report."),tools,
      ",\"after\":"+std::to_string(first+out.size()-1)});
  return out;
}
Result<std::string> image(std::string name) {
  ZERO_ASSIGN(data,read_trace("tests/vision/"+name+".png"));
  constexpr std::string_view alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
  std::string out;
  uint32_t bits=0,n=0;
  for(char c:data) {
    bits=(bits<<8)|uint8_t(c);n+=8;
    while(n>=6) {n-=6;out+=alphabet[(bits>>n)&63];}
  }
  if(n) out+=alphabet[(bits<<(6-n))&63];
  while(out.size()%4) out+='=';
  return R"({"type":"image_url","image_url":{"url":"data:image/png;base64,)"+out+"\"}}";
}
}
Result<std::string> fixture(std::string_view name,uint32_t prefix,uint32_t branches) {
  if(!prefix || prefix>131072 || !branches || branches>8) return failure("invalid prefix or branches");
  std::string json=R"({"version":1,"turns":[)";
  size_t count=0;
  auto add=[&](uint32_t agent,std::string input,std::string extra="",unsigned limit=4) {
    if(count++) json+=",";
    json+=std::format(R"({{"session_id":"80df7b09-32b9-4efe-a000-{:012x}","seed":42,"max_tokens":{},{}{} }})",
                      agent+1,limit,input,extra);
  };
  auto after=[](size_t i){return ",\"after\":"+std::to_string(i);};
  auto parent=[](size_t i){return ",\"parent\":"+std::to_string(i);};
  if(name=="route" || name=="switch") {
    const auto match=prefix+(name=="route"?std::max(64u,prefix/3):1u);
    if(branches!=2 || match>131072-16) return failure("routing needs two slots and room for both suffixes");
    auto advanced=tokens(match,0,name=="switch"?0u:1u);
    if(name=="switch") {
      advanced.pop_back();
      advanced+=",3001]";
    }
    add(0,tokens(prefix),"",1);
    add(1,std::move(advanced),",\"arrival_ms\":15",1);
    add(2,tokens(match,0,2),parent(0)+after(1));
  } else if(name=="fork" || name=="late-fork" || name=="cold-fork") {
    const bool warm=name!="cold-fork";
    if(warm) add(0,tokens(prefix,0,10));
    for(unsigned i=1;i<=branches;++i) add(i,tokens(prefix,0,i),warm?parent(0)+after(name=="late-fork"?i-1:0):"");
  } else if(name=="boundaries") {
    // At one output token the last committed position is exactly the prompt length.
    // Repeat the short requests, then extend one live sequence across page boundaries.
    for(auto n:{255u,256u,257u,1023u,1024u,1025u,4095u,4096u,4097u,7281u,7282u,7283u,8191u,8192u,8193u}) {
      const auto a=n<4095?n:0u;
      add(a,tokens(n,a),count?after(count-1):"",1);
      if(a) add(a,tokens(n,a),after(count-1)+parent(count-1),1);
    }
  } else if(name=="alignment") {
    if(prefix<16 || prefix>4096) return failure("alignment needs 16 to 4096 words");
    for(unsigned i=0;i<=16;++i) {
      std::string system="Case "+std::to_string(i);
      for(unsigned j=0;j<prefix-16+i;++j) system+=" a";
      for(auto text:{"First","Edited"}) {
        add(i,"\"messages\":["+message("system",system)+","+message("user",text)+"]",
            count?after(count-1):"",1);
      }
    }
  } else if(name=="eviction" || name=="eviction-long") {
    const unsigned wave=name=="eviction"?8:36;
    for(unsigned i=0;i<3*wave;++i) {
      const unsigned position=i%wave,hot=i/wave;
      const bool reused=position<2 || position==wave-1;
      auto extra=i?after(i-1):"";
      if (position==1) extra+=parent(i-1);
      if (position==wave-1) extra+=parent(i-position+1);
      // Repeating the full prompt forces a real checkpoint application
      // for selection. A live continuation would leave reuse unobserved.
      const auto agent=reused?hot:10+i;
      add(agent,tokens(prefix,agent),extra,1);
    }
  } else if(name=="parking") {
    if (prefix>131072-16) return failure("parking needs room for a 16-token extension");
    // One selection leaves exactly the prompt committed. Serial barriers
    // force displacement regardless of how quickly the device finishes.
    for(unsigned i=0;i<20;++i) {
      auto extra=i?after(i-1):"";
      if (i>=10) extra+=parent(i-10);
      add(i%10,tokens(prefix+(i>=10?16:0),i%10),extra,1);
    }
  } else if(name=="solo") {
    add(0,tokens(prefix));
    add(0,tokens(prefix),parent(0)+after(0));
    add(0,tokens(prefix+16),parent(1)+after(1));
    add(0,tokens(prefix,0,2),parent(2)+after(2));
  } else if(name=="tools" || name=="opencode") {
    const unsigned agents=name=="tools"?10:1;
    std::vector<std::string> history;
    std::string repo="Review this local C++ project.\n";
    for(unsigned j=0;j<prefix/16;++j) repo+=std::format("int file_{}(int a) {{return a + {};}}\n",j,j);
    for(unsigned step=0;step<4;++step) for(unsigned i=0;i<agents;++i) {
      std::string extra=std::format(",\"arrival_ms\":{}",step*200+(step==2?0:i*4));
      if(!step) history.push_back(message("system",repo)+","+message("user",
          "Inspect calc.hpp and calc_test.cpp. Fix sum_positive and test mixed signs. Case "+std::to_string(i)));
      else {
        const auto text=std::format("calc.hpp revision {} case {}\nif (x < 0) sum += x;",step,i);
        extra+=parent(count-agents)+",\"tool_delay_ms\":"+std::to_string(step==2?0:i*2);
        if(step==3 && name=="opencode")
          history[i]=message("user","Compacted task: sum_positive must ignore zero and negatives. Review the fix.");
        else {
          history[i]+=result(step,text);
          extra+=",\"tool_result\":"+json_quote(text);
        }
      }
      add(i,"\"messages\":["+history[i]+"]",extra);
    }
  } else if(name=="compaction" || name=="compaction-codex" || name=="compaction-ui") {
    for(auto& r:compaction(name,prefix,count))
      add(0,"\"messages\":["+r.messages+"]"+(r.tools.empty()?"":",\"tools\":"+r.tools),r.extra);
  } else if(name=="vision") {
    ZERO_ASSIGN(red,image("red"));ZERO_ASSIGN(blue,image("blue"));
    const auto text=R"({"type":"text","text":"Name the colors."})";
    for(const auto& images:std::vector<std::string>{red,red,blue,red+","+blue,blue+","+red,red+","+red,""})
      add(0,"\"messages\":[{\"role\":\"user\",\"content\":["+(images.empty()?"":images+",")+text+"]}]",count?after(count-1):"");
  } else if(name=="admission") {
    add(0,tokens(32,1),"",128);add(1,tokens(32,2),"",128);
    add(2,tokens(prefix,3),",\"arrival_ms\":300");
    add(3,tokens(prefix,4),",\"arrival_ms\":350,\"cancel_after\":1");
    add(4,tokens(prefix+1024,5),",\"expect_rejection\":true"+after(2));
  } else if(name=="unrelated" || name=="tail" || name=="skew" || name=="pressure" || name=="churn" || name=="rotation") {
    const bool pressure=name=="pressure" || name=="churn";
    const auto waves=name=="churn"?60u:pressure || name=="tail"?6u:3u;
    if(waves*branches>128) return failure("too many turns for this fan-out");
    for(unsigned wave=0;wave<waves;++wave) for(unsigned i=0;i<branches;++i) {
      const auto a=name=="rotation"?(i+wave)%branches:i;
      unsigned length=prefix;
      if(name=="skew" && (a==0)==(wave==1)) length=32;
      std::string extra=wave?after(count-branches):"";
      if(pressure && wave%2 && i==0) extra+=",\"cancel_after\":1";
      if(pressure) add(a,tokens(prefix+(wave%6)*8,wave,i+1),extra);
      else add(a,tokens(length,name=="unrelated" || name=="tail"?i+wave*branches:a),extra);
    }
  } else return failure("unknown workload");
  return json+"]}";
}
}
