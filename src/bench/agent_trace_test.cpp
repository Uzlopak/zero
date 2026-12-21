#include "bench/agent_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <set>
#include <span>

using namespace zero;
using namespace zero::agent;
int main() {
  const std::string first=R"({"session_id":"00112233-4455-4677-8899-aabbccddeeff","tokens":[3,4],"seed":42,"max_tokens":3})";
  auto trace=[](std::string turn){return parse_trace(R"({"version":1,"turns":[)"+turn+"]}");};
  const auto valid=test_value(trace(first));
  test_require(valid.size()==1 && valid[0].tokens[1]==4 && valid[0].seed==42,"token trace");
  for(auto edit:{"\"parent\":0","\"after\":1","\"cancel_after\":4","\"arrival_ms\":-1","\"messages\":[]","\"seed\":2","\"typo\":1"})
    test_require(!trace("{"+std::string(edit)+","+first.substr(1)),"invalid field accepted");
  for(auto bad:{"-1677","-467x","-4677-7899"}) {
    auto turn=first;
    turn.replace(turn.find("-4677"),std::string_view(bad).size(),bad);
    test_require(!trace(turn),"bad uuid");
  }
  test_require(!parse_trace(R"({"version":2,"turns":[]})"),"unknown version");
  test_require(!trace("{\"tool_result\":\"ignored\","+first.substr(1)),"unused tool result");
  const auto loop=test_value(parse_trace(test_value(fixture("tools",320,2))));
  std::set<std::string> ids;
  for(const auto& t:loop) ids.insert(t.session);
  test_require(loop.size()==40 && ids.size()==10 && loop.back().parent && !loop.back().tool.empty(),"tool dependencies");
  const auto turns=test_value(parse_trace(test_value(fixture("parking",192,2))));
  const auto scan=test_value(parse_trace(test_value(fixture("eviction",192,2))));
  test_require(scan.size()==24 && scan[0].tokens.front()==scan[1].tokens.front() &&
     scan[7].tokens.front()==scan[0].tokens.front() && scan[8].tokens.front()!=scan[0].tokens.front() &&
     scan[23].after==22 && scan[23].parent==17,"reused prefixes rotate after each one-off scan");
  test_require(turns.size()==20 && turns[9].after==8 && turns[10].after==9 &&
      turns[10].parent==0 && turns[10].session==turns[0].session && turns[0].limit==1 &&
      turns[10].tokens.size()==208 && std::ranges::equal(turns[0].tokens,std::span(turns[10].tokens).first(192)),
      "parking rotates ten histories through every slot before returning to an exact extension");
  for(const auto name:{"solo","fork","cold-fork","rotation","skew","unrelated","pressure","admission","opencode","vision"}) {
    const auto json=test_value(fixture(name,320,4));
    test_require(json==test_value(fixture(name,320,4)) && !test_value(parse_trace(json)).empty(),"stable trace");
  }
  // A client compaction: the summary request (6) continues request 5, drops the tools (Codex) or ends
  // before the kept steps (web UI); the last request starts over with the same system message and tools.
  for (const std::string_view name:{"compaction","compaction-codex","compaction-ui"}) {
    const auto trace=test_value(parse_trace(test_value(fixture(name,320,1))));
    test_require(trace.size()==8,"compaction requests");
    for (size_t i=0;i<trace.size();++i)
      test_require(trace[i].tools.empty()==(i==6 && name=="compaction-codex") && (trace[i].tools.empty() || trace[i].tools==trace[0].tools),
                   "same tools except the Codex summary");
    const auto open=[](const std::string& m){return std::string_view(m).substr(0,m.size()-1);};
    const auto system=std::string_view(trace[0].messages).substr(0,trace[0].messages.find("},{")+1);
    test_require(trace[7].messages.starts_with(system) && trace[7].after==6,"post-compaction request keeps the system message");
    test_require(trace[6].messages.starts_with(open(name=="compaction-ui"?trace[3].messages:trace[5].messages)),
                 "summary request continues the history");
  }
  test_require(!trace("{\"tools\":[],"+first.substr(1)),"tools without messages");
  for (const auto prefix:{160u,3000u}) {
    const auto routes=test_value(parse_trace(test_value(fixture("route",prefix,2))));
    const size_t match=prefix==160?224:4000;
    test_require(routes.size()==3 && routes[0].tokens.size()==prefix && routes[0].limit==1 &&
      routes[1].limit==1 && routes[2].parent==0 && routes[2].after==1 &&
      std::ranges::equal(routes[0].tokens,std::span(routes[2].tokens).first(prefix)) &&
      size_t(std::ranges::mismatch(routes[1].tokens,routes[2].tokens).in1-routes[1].tokens.begin())==match,
      "the advanced slot matches more tokens than the live extension");
  }
  const auto cost=test_value(parse_trace(test_value(fixture("switch",255,2))));
  test_require(cost[0].tokens.size()==255 && cost[1].tokens.size()==257 && cost[2].tokens.size()==272 &&
    std::ranges::equal(std::span(cost[1].tokens).first(256),std::span(cost[2].tokens).first(256)) &&
    cost[1].tokens.back()!=cost[2].tokens[256],"a checkpoint buys just one more reusable token");
  test_require(!fixture("route",131072,2) && !fixture("switch",255,1),"routing trace bounds");
  const auto fork=test_value(parse_trace(test_value(fixture("fork",320,2))));
  const auto late=test_value(parse_trace(test_value(fixture("late-fork",320,3))));
  test_require(late.size()==4 && late[0].tokens==fork[0].tokens && !late[0].after &&
      late[1].after==0 && late[2].after==1 && late[3].after==2 && late[3].parent==0 &&
      late[3].tokens[320]!=late[2].tokens[320],"late siblings arrive after the previous branch");
  const auto edges=test_value(parse_trace(test_value(fixture("boundaries",320,2))));
  test_require(edges.front().tokens.size()==255 && edges.back().tokens.size()==8193 &&
      edges.back().limit==1,"exact prompt lengths without generated history");
  const auto churn=test_value(parse_trace(test_value(fixture("churn",320,2))));
  test_require(churn.size()==120 && churn.back().after && *churn.back().after==117 &&
      churn[0].tokens.front()!=churn[12].tokens.front(),"churn must continue with independent inputs");
  const auto tail=test_value(parse_trace(test_value(fixture("tail",320,4))));
  test_require(tail.size()==24 && tail[4].tokens.front()!=tail[0].tokens.front() &&
      tail[4].after==0,"six waves of unrelated clients");
  const auto alignment=test_value(parse_trace(test_value(fixture("alignment",256,2))));
  test_require(alignment.size()==34 && alignment.back().after==32 &&
      alignment.back().messages!=alignment[32].messages,"aligned message edits");
  test_require(fork.size()==3 && fork[1].tokens.size()==336 &&
      std::ranges::mismatch(fork[1].tokens,fork[2].tokens).in1-fork[1].tokens.begin()==320,"fork boundary");
  test_require(!fixture("fork",0,2) && !fixture("other",320,2),"invalid fixture");
}
