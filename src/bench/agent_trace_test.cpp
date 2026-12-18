#include "bench/agent_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <set>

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
  for(const auto name:{"solo","fork","cold-fork","rotation","skew","unrelated","pressure","admission","opencode","vision"}) {
    const auto json=test_value(fixture(name,320,4));
    test_require(json==test_value(fixture(name,320,4)) && !test_value(parse_trace(json)).empty(),"stable trace");
  }
  const auto fork=test_value(parse_trace(test_value(fixture("fork",320,2))));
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
