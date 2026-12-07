#include "model_graph_options.hpp"
#include "test_support.hpp"
#include <vector>

int main() {
  using namespace zero;
  const auto parse = [](std::initializer_list<const char*> args) {
    std::vector<char*> argv;
    for (auto arg : args) argv.push_back(const_cast<char*>(arg));
    return parse_model_graph_options(int(argv.size()),argv.data());
  };
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph"})),"static export requires inference");
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","decode",
      "--prompt","fixed","--mermaid-cache-counters"})),"cache counter capture rejected");
  const auto ordinary_decode=test_value(parse({"test","--model","model","--dump-mermaid","graph",
      "--mermaid-profile","decode","--prompt","fixed"}));
  test_require(!ordinary_decode.expert_prefill,"legacy decode profiling prelude changed implicitly");
  const auto packed_decode=test_value(parse({"test","--model","model","--dump-mermaid","graph",
      "--mermaid-profile","decode","--prompt","fixed","--prefill-batch","64"}));
  test_require(packed_decode.mode=="decode" && packed_decode.expert_prefill && packed_decode.prefill_batch==64,
      "decode profiling cannot match the production benchmark's packed prefill prelude");
  test_require(test_value(parse({"test","--model","model","--dump-mermaid","graph",
      "--mermaid-profile","decode","--prompt","fixed","--expert-prefill"})).expert_prefill,
      "explicit packed prelude was rejected for decode profiling");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--prefill-batch","64"}),
      "static export accepted a prefill-prelude selection");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-cache-counters"}),
      "static export accepted cache capture");
  for (const char* mode : {"static","startup"})
    test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile",mode,
        "--mermaid-cache-counters"}),"cache counters require inference profiling");
  const auto automatic=test_value(parse({"test","--model","model","--dump-mermaid","graph",
      "--mermaid-profile","prefill","--prompt","fixed"}));
  test_require(automatic.expert_prefill && automatic.prefill_batch==INKLING_DEFAULT_PREFILL_BATCH,
      "prefill profiling must default to the configured packed XMX schedule");
  test_require(test_value(parse({"test","--model","model","--dump-mermaid","graph",
      "--mermaid-profile","prefill","--prompt","fixed","--prefill-batch","256"})).prefill_batch==256,
      "large prefill graph selection rejected");
  for (const auto* width:{"512","768","1024"})
    test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","prefill",
        "--prompt","fixed","--prefill-batch",width})),"explicit wide experiment rejected");
  for (auto value:{"0","63","127","2048","NaN"})
    test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","prefill",
        "--prompt","fixed","--prefill-batch",value}),"invalid prefill graph size accepted");
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","startup"})),
      "startup export must not require a prompt or inference");
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","startup",
      "--expert-prefill"})),"expert-prefill startup topology rejected");
  for (const char* flag : {"--prompt","--mermaid-samples","--mermaid-warmup"})
    test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","startup",flag,"2"}),
        "startup export accepted inference/replay options");
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","prefill",
                           "--expert-prefill","--prompt","fixed","--mermaid-samples","3"})),"valid profile rejected");
  for (const char* count : {"0","1","-1","NaN","101","2tail"})
    test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","decode",
                         "--prompt","fixed","--mermaid-samples",count}),"invalid sample count accepted");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--expert-prefill"}),"static prefill fabricated");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-hot-pct","NaN"}),"NaN threshold accepted");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","decode"}),"missing workload accepted");
  test_require(bool(parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","decode",
      "--prompt","fixed","--mermaid-block-hot-pct","2.5","--mermaid-block-warm-pct","1.5"})),
      "mode-aware block heat options rejected");
  test_require(!parse({"test","--model","model","--dump-mermaid","graph","--mermaid-profile","decode",
      "--prompt","fixed","--mermaid-hot-pct","0.1"}),"decode defaults not validated after overrides");
}
