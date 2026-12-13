#include "core/startup_trace.hpp"
#include "core/test_support.hpp"

namespace {
using namespace zero;

size_t at(const std::string& table, std::string_view text) {
  const size_t found=table.find(text);
  test_require(found!=std::string::npos,std::string(text));
  return found;
}

void nested() {
  StartupTrace trace;
  {
    StartupScope load("Load");
    {
      StartupScope first("Kernels");
      first.add({.kernels=1});
    }
    StartupScope weights("Weights");
    weights.add({.uploaded_bytes=3'000'000});
    weights.finish();
    StartupScope again("Kernels");  // the same phase under the same parent adds up
    again.add({.kernels=2});
  }
  StartupScope other("Tokenizer");
  other.finish();
  test_require(trace.entries().size()==4 && trace.entries()[1].calls==2 && trace.entries()[1].metrics.kernels==3,
      "one entry per phase and parent");
  const auto table=test_value(trace.table());
  // A phase follows its parent, indented once, whatever order the scopes opened in.
  test_require(at(table,"  Load\n")<at(table,"    Kernels\n") && at(table,"    Kernels\n")<at(table,"    Weights\n") &&
      at(table,"    Weights\n")<at(table,"  Tokenizer\n"),"the tree");
  at(table,"3.0");
  const auto graph=test_value(trace.mermaid());
  test_require(graph.starts_with("flowchart TD\n"),"a flowchart");
  at(graph,"p1[\"Kernels<br/>");
  at(graph,"p0 --> p1\n");
  at(graph,"p0 --> p2\n");
}

void unfinished() {
  StartupTrace trace;
  StartupScope open("Load");
  test_require(!trace.table(),"a table with a phase still running");
}

void disabled() {
  StartupScope scope("nothing records this");
  scope.add({.kernels=1});
}
}

int main() {
  disabled();
  nested();
  unfinished();
}
