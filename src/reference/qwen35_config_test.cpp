#include "reference/qwen35_config.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cstdio>
#include <fstream>
#include <map>
#include <string>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
template<class T> void put(std::string& out, T value) {
  const auto bytes=std::bit_cast<std::array<char,sizeof(T)>>(value);
  out.append(bytes.data(),bytes.size());
}
void text(std::string& out, std::string_view s) { put(out,uint64_t(s.size())); out+=s; }

// A metadata-only GGUF holding the production geometry at a smaller depth.
Result<Qwen35Config> load(const std::map<std::string,uint32_t>& changed={}, std::string_view arch="qwen35",
    const std::vector<std::string>& tensors={}) {
  std::map<std::string,uint32_t> fields{{"embedding_length",4096},{"block_count",5},{"feed_forward_length",12288},
      {"attention.head_count",16},{"attention.head_count_kv",4},{"attention.key_length",256},
      {"attention.value_length",256},{"rope.dimension_count",64},{"ssm.conv_kernel",4},{"ssm.state_size",128},
      {"ssm.group_count",16},{"ssm.time_step_rank",32},{"ssm.inner_size",4096},{"context_length",1024},
      {"nextn_predict_layers",1}};
  for (const auto& [key,value]:changed) fields[key]=value;
  std::string out="GGUF";
  put(out,uint32_t(3)); put(out,uint64_t(tensors.size())); put(out,uint64_t(fields.size()+5));
  const auto key=[&](std::string_view name, uint32_t type) { text(out,name); put(out,type); };
  key("general.architecture",8); text(out,arch);
  for (const auto& [name,value]:fields) { key("qwen35."+name,4); put(out,value); }
  key("qwen35.attention.layer_norm_rms_epsilon",6); put(out,1e-6f);
  key("qwen35.rope.freq_base",6); put(out,1e7f);
  key("qwen35.attention.recurrent_layers",9); put(out,uint32_t(7)); put(out,uint64_t(5));
  out+=std::string{1,1,1,0,0};
  key("tokenizer.ggml.tokens",9); put(out,uint32_t(8)); put(out,uint64_t(2)); text(out,"a"); text(out,"b");
  // One float per tensor, each at its own aligned offset.
  for (size_t i=0;i<tensors.size();++i) {
    text(out,tensors[i]); put(out,uint32_t(1)); put(out,uint64_t(1)); put(out,uint32_t(0)); put(out,uint64_t(32*i));
  }
  out.resize((out.size()+31)/32*32,'\0');
  out.append(32*tensors.size(),'\0');
  const auto path="/tmp/zero-qwen35-config-"+std::to_string(getpid())+".gguf";
  std::ofstream(path,std::ios::binary).write(out.data(),std::streamsize(out.size()));
  auto file=GgufFile::open(path);
  std::remove(path.c_str());
  if (!file) return std::unexpected(std::move(file.error()));
  return Qwen35Config::create(*file);
}
}

int main() {
  const auto c=test_value(load());
  test_require(c.blocks==4 && c.vocab==2 && c.recurrent==std::vector<bool>{true,true,true,false},
      "the draft block must be excluded from the trunk");
  test_require(!load({},"qwen3next"),"accepted another architecture");
  test_require(!load({{"attention.value_length",128}}),"accepted mismatched K/V widths");
  test_require(!load({{"attention.head_count_kv",3}}),"accepted ungroupable KV heads");
  test_require(!load({{"ssm.inner_size",2048}}),"accepted an inconsistent inner width");
  test_require(!load({{"nextn_predict_layers",5}}),"accepted a model without trunk blocks");
  test_require(!load({{"context_length",0}}),"accepted a zero dimension");
  const auto separate=test_value(load({},"qwen35",{"token_embd.weight","output.weight"}));
  test_require(separate.output_weight=="output.weight","ignored a separate output matrix");
  const auto tied=test_value(load({},"qwen35",{"token_embd.weight","blk.0.attn_output.weight"}));
  test_require(tied.output_weight=="token_embd.weight","a tied model must reuse the embedding for output");
  return 0;
}
