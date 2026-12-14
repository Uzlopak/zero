#include "bench/bench.hpp"
#include "format/gguf.hpp"
#include "core/test_support.hpp"
#include <simdjson.h>
#include <optional>
#include <sstream>
#include <unistd.h>

using namespace zero;
namespace {
GgufFile fixture(std::optional<bool> required,std::optional<int32_t> bos,bool bad_flag=false) {
  std::vector<uint8_t> bytes;
  const auto integer=[&](uint64_t value,unsigned width) {
    for (unsigned i=0;i<width;++i) bytes.push_back(uint8_t(value>>(i*8)));
  };
  const auto key=[&](std::string_view text,uint32_t type) {
    integer(text.size(),8); bytes.insert(bytes.end(),text.begin(),text.end()); integer(type,4);
  };
  integer(0x46554747,4); integer(3,4); integer(0,8); integer(required.has_value()+bos.has_value(),8);
  if (required) { key("tokenizer.ggml.add_bos_token",bad_flag?4:7); integer(*required,bad_flag?4:1); }
  if (bos) { key("tokenizer.ggml.bos_token_id",5); integer(uint32_t(*bos),4); }
  bytes.resize((bytes.size()+31)/32*32);
  char path[]="/tmp/zero-bench-metadata-XXXXXX";
  const auto fd=mkstemp(path);
  test_require(fd>=0,"cannot create metadata fixture");
  test_require(write(fd,bytes.data(),bytes.size())==ssize_t(bytes.size()),"cannot write metadata fixture");
  close(fd);
  auto opened=test_value(GgufFile::open(path));
  unlink(path);
  return opened;
}
void policy() {
  const auto absent=fixture({},{}), optional=fixture(false,3), required=fixture(true,3);
  test_require(!test_value(inference_bench_tokens(absent,8)).bos,"absent BOS policy changed Inkling prompt behavior");
  test_require(!test_value(inference_bench_tokens(optional,8)).bos,"optional BOS incorrectly inserted");
  test_require(test_value(inference_bench_tokens(required,8)).bos==3,"required BOS ignored");
  test_require(!inference_bench_tokens(required,0),"empty vocabulary accepted");
  test_require(!inference_bench_tokens(required,3),"out-of-vocabulary BOS accepted");
  const auto missing=fixture(true,{}), negative=fixture(true,-1), invalid=fixture(true,1,true);
  test_require(!inference_bench_tokens(missing,8),"missing required BOS accepted");
  test_require(!inference_bench_tokens(negative,8),"negative BOS accepted");
  test_require(!inference_bench_tokens(invalid,8),"nonboolean BOS flag accepted");
}
void json() {
  InferenceBenchOptions o; o.model="path\\model\n\".gguf"; o.json=true; o.seed=UINT64_MAX;
  InferenceBenchMetadata meta{"name\t\"", "inkling2_loop", "Q8_0", "gpu", "build",640,32,{}};
  meta.size_bytes=2684354560ull; meta.n_params=4000000000ull; meta.model_type="Q8_0";
  const InferenceBenchResult result{{512,128},{{2.,320.},{4.,160.}},240.,113.1370849898476};
  std::ostringstream stream;
  write_inference_bench(stream,o,meta,std::span(&result,1));
  simdjson::dom::parser parser;
  simdjson::dom::element document;
  test_require(parser.parse(stream.str()).get(document)==simdjson::SUCCESS,"benchmark output is invalid JSON");
  std::string_view model; uint64_t seed;
  test_require(document["model"].get(model)==simdjson::SUCCESS && model==o.model,"JSON string escaping changed model path");
  test_require(document["seed"].get(seed)==simdjson::SUCCESS && seed==UINT64_MAX,"JSON lost uint64 seed");
  uint64_t size, params; int64_t ngl;
  test_require(document["model_size_bytes"].get(size)==simdjson::SUCCESS && size==meta.size_bytes &&
      document["model_params"].get(params)==simdjson::SUCCESS && params==meta.n_params &&
      document["n_gpu_layers"].get(ngl)==simdjson::SUCCESS && ngl==-1,"JSON omitted model size, parameters or GPU offload");
  simdjson::dom::array rows;
  test_require(document["results"].get(rows)==simdjson::SUCCESS && rows.size()==1,"wrong JSON result count");
  simdjson::dom::array samples;
  test_require(document.at_pointer("/results/0/samples").get(samples)==simdjson::SUCCESS && samples.size()==2,"raw JSON samples missing");
  meta.profiling=true;
  std::ostringstream traced;write_inference_bench(traced,o,meta,std::span(&result,1));
  test_require(parser.parse(traced.str()).get(document)==simdjson::SUCCESS,"profiled benchmark JSON invalid");
  bool profiling=false;
  test_require(document.at_pointer("/runtime/profiling").get(profiling)==simdjson::SUCCESS && profiling,
      "hardware streaming must be marked as profiling");
  meta.profiling=false;
  o.temperature=0.7;o.top_p=1;
  std::ostringstream sampled;write_inference_bench(sampled,o,meta,std::span(&result,1));
  test_require(parser.parse(sampled.str()).get(document)==simdjson::SUCCESS,"sampled benchmark JSON invalid");
  bool enabled=false;double temperature=0,top_p=0;
  test_require(document.at_pointer("/runtime/sampling").get(enabled)==simdjson::SUCCESS && enabled &&
      document["temperature"].get(temperature)==simdjson::SUCCESS && temperature==0.7 &&
      document["top_p"].get(top_p)==simdjson::SUCCESS && top_p==1,"sampling metadata missing");
}
void compact_markdown() {
  InferenceBenchOptions o;
  InferenceBenchMetadata meta{"Example Q4_K_M","example","Q4_K=1","device","build",640,32,{}};
  meta.size_bytes=2684354560ull; meta.n_params=4000000000ull;
  const InferenceBenchResult rows[]{{{512,0},{},1500.,20.},{{0,128},{},20.,0.3}};
  std::ostringstream stream;
  write_inference_bench(stream,o,meta,rows);
  const auto output=stream.str();
  test_require(output.starts_with("| model | size | params | backend | ngl | test | t/s |\n"),
               "default output must start with the compact comparison table");
  test_require(output.find("| Example Q4_K_M | 2.50 GiB | 4.00 B | Level Zero | -1 | pp512 | 1500.00 ± 20.00 |")!=output.npos,
               "prompt row missing size, parameters, full GPU offload or mean ± stddev");
  test_require(output.find("| tg128 | 20.00 ± 0.30 |")!=output.npos,"generation row formatting incorrect");
  test_require(output.find("seed: 0")!=output.npos && output.find("device")!=output.npos && output.find("build")!=output.npos,
               "compact output lost reproducibility metadata");
  o.batch=7; o.ubatch=64; o.depth=32;
  std::ostringstream configured;
  write_inference_bench(configured,o,meta,rows);
  test_require(configured.str().starts_with("| model | size | params | backend | ngl | b | ub | depth | test | t/s |\n"),
               "nondefault settings must be visible as columns");
  meta.backend="Level Zero"; meta.state="FP32 test state";
  std::ostringstream other;
  write_inference_bench(other,o,meta,rows);
  test_require(other.str().find("| Level Zero |")!=std::string::npos && other.str().find("state: FP32 test state")!=std::string::npos,
               "report ignored the backend or its state description");
  meta.model_name="a|b\nname"; meta.model_type="NVFP4/Q8_0";
  std::ostringstream escaped;
  write_inference_bench(escaped,o,meta,rows);
  test_require(escaped.str().find("a&#124;b name NVFP4/Q8_0")!=std::string::npos,"model cell broke Markdown or omitted quantization");
}
void model_info() {
  const GgufTensor tensors[]{
    {"a",{64,32},GgufType::Q4_K,12,0,0,1152},
    {"b",{32},GgufType::F32,0,0,0,128},
    {"c",{64,32,8},GgufType::Q8_0,8,0,0,17408}};
  const auto info=test_value(inference_bench_model_info(tensors));
  test_require(info.size_bytes==18688 && info.n_params==18464,"model size or stored parameter count incorrect");
  test_require(info.type_label=="Q4_K/Q8_0" && info.quantization=="F32=1, Q4_K=1, Q8_0=1", "quantization summary incorrect");
  GgufTensor overflow{"bad",{UINT64_MAX,2},GgufType::F32};
  test_require(!inference_bench_model_info(std::span(&overflow,1)),"parameter count overflow accepted");
  overflow.shape={};
  test_require(!inference_bench_model_info(std::span(&overflow,1)),"empty tensor shape accepted");
  overflow.shape={0,32};
  test_require(!inference_bench_model_info(std::span(&overflow,1)),"zero tensor dimension accepted");
  test_require(!inference_bench_model_info({}),"empty model accepted");
}
}
int main() { policy(); json(); compact_markdown(); model_info(); }
