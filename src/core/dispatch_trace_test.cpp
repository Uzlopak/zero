#include "core/dispatch_trace.hpp"
#include "core/test_support.hpp"

#include <array>

namespace {
using namespace zero;

size_t at(const std::string& graph, std::string_view text) {
  const size_t found=graph.find(text);
  test_require(found!=std::string::npos,std::string(text));
  return found;
}

void graph() {
  DispatchTrace trace;
  test_require(DispatchTrace::current()==&trace,"the newest recorder");
  // Two dispatches run side by side (the first is not waited for), then one waits for both.
  const std::array<DispatchInfo,4> dispatches{{{"embed_q5k","embed",true},{"moe_top","layer 0",false},
      {"moe_sum","layer 0",true},{"norm \"x\"","head",true}}};
  const std::array<uint64_t,4> weights{4'000'000,0,0,0};
  const std::array<double,4> first{1.0,2.0,3.0,94.0}, second{3.0,2.0,3.0,92.0};
  int batch=0;
  trace.add(&batch,dispatches,first,weights);
  trace.add(&batch,dispatches,second,weights);
  const auto text=trace.mermaid("decode",5,0.5);
  test_require(text.starts_with("flowchart TD\n"),"a flowchart");
  at(text,"decode: 5 tokens, 0.500 s wall, 0.200 s GPU");
  at(text,"subgraph b0[\"batch 0: 2 submissions\"]");
  at(text,"subgraph b0s1[\"layer 0\"]");
  // Times are per run; the share is of all GPU time.
  at(text,"b0d0[\"embed_q5k<br/>2.000 ms x 2<br/>2.0%, 4.0 MB weights\"]:::hot");
  at(text,"b0d1[\"moe_top<br/>2.000 ms x 2<br/>2.0%\"]:::hot");
  at(text,"norm #quot;x#quot;");
  at(text,"b0d0 --> b0d1\n");
  at(text,"b0d0 --> b0d2\n");
  at(text,"b0d1 --> b0d3\n");
  at(text,"b0d2 --> b0d3\n");
  test_require(text.find("b0d1 --> b0d2")==std::string::npos,"side by side dispatches are not chained");
}

void nothing() {
  test_require(!DispatchTrace::current(),"no recorder outside a traced phase");
}
}

int main() {
  nothing();
  graph();
  nothing();
}
