#include "qwen35_graph_options.hpp"
#include "test_support.hpp"
#include <vector>

namespace {
using namespace zero;
Result<Qwen35GraphOptions> parse(std::vector<const char*> args) {
  args.insert(args.begin(),"qwen35_graph");
  return parse_qwen35_graph_options(int(args.size()),args.data());
}
}

int main() {
  const auto o=test_value(parse({"--model","m","--dump-mermaid","o","--mermaid-profile","prefill","--exact",
      "--file","p","--mermaid-samples","3","--mermaid-warmup","0","--mermaid-cache-counters"}));
  test_require(o.model=="m" && o.output=="o" && o.mode=="prefill" && o.exact && o.cache_counters &&
      o.prompt_file=="p" && o.samples==3 && o.warmup==0,"options not parsed");
  test_require(test_value(parse({"--model","m","--dump-mermaid","o"})).mode.empty(),"static is the default");
  test_require(!test_value(parse({"--model","m","--dump-mermaid","o"})).exact,"int8 prompts are the default");
  test_require(test_value(parse({"--model","m","--dump-mermaid","o","--mermaid-profile","draft"})).mode=="draft",
      "drafting view rejected");
  test_require(!parse({"--model","m"}),"missing output accepted");
  test_require(!parse({"--model","m","--dump-mermaid","o","--mermaid-profile","train"}),"bad mode accepted");
  test_require(!parse({"--model","m","--dump-mermaid","o","--mermaid-cache-counters"}),"static counters accepted");
  test_require(!parse({"--model","m","--dump-mermaid","o","--mermaid-samples","1"}),"one sample accepted");
  return 0;
}
