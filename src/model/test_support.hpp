// Small GGUF files of a Qwen4, written for the config, tensor and engram tests.
#pragma once
#include "format/gguf.hpp"
#include "core/test_support.hpp"

#include <array>
#include <bit>
#include <cstdio>
#include <fstream>
#include <map>
#include <string>
#include <unistd.h>
#include <vector>

namespace zero {
template<class T> void put(std::string& out, T value) {
  const auto bytes=std::bit_cast<std::array<char,sizeof(T)>>(value);
  out.append(bytes.data(),bytes.size());
}
inline void text(std::string& out, std::string_view s) { put(out,uint64_t(s.size())); out+=s; }
struct Tensor { std::string name; std::vector<uint64_t> shape; uint32_t type=0; };
inline uint64_t bytes(const Tensor& t) {
  uint64_t n=1; for (auto d:t.shape) n*=d;
  return t.type==8?n/32*34:n*4;
}
inline std::string write(const std::string& metadata, uint64_t count, const std::vector<Tensor>& tensors) {
  std::string out="GGUF";
  put(out,uint32_t(3)); put(out,uint64_t(tensors.size())); put(out,count); out+=metadata;
  uint64_t at=0;
  for (const auto& t:tensors) {
    text(out,t.name); put(out,uint32_t(t.shape.size()));
    for (auto d:t.shape) put(out,uint64_t(d));
    put(out,t.type); put(out,at);
    at+=(bytes(t)+31)/32*32;
  }
  out.resize((out.size()+31)/32*32,'\0');
  out.append(at,'\0');
  static int serial=0;
  const auto path="/tmp/zero-qwen4-"+std::to_string(getpid())+"-"+std::to_string(serial++)+".gguf";
  std::ofstream(path,std::ios::binary).write(out.data(),std::streamsize(out.size()));
  return path;
}

// Independent list of the trunk tensors of the small fixture model.
inline std::vector<Tensor> trunk() {
  std::vector<Tensor> t{{"token_embd.weight",{128,2}},{"output.weight",{128,2}},{"output_hc_norm.weight",{512}},
      {"output_hc_down.weight",{512,8}},{"output_hc_up.weight",{8,512}}};
  for (int il=0;il<4;++il) {
    const auto add=[&](std::string name, std::vector<uint64_t> shape) {
      t.push_back({"blk."+std::to_string(il)+"."+name,std::move(shape)});
    };
    for (const std::string side:{"hc_attn","hc_ffn"}) {
      add(side+"_norm.weight",{512}); add(side+"_down_inject.weight",{512,12}); add(side+"_up.weight",{8,512});
    }
    if (il<3) {
      add("attn_qkv_gate.weight",{128,192}); add("ssm_conv1d.weight",{4,128}); add("ssm_dt.bias",{2});
      add("ssm_a",{2}); add("ssm_beta_alpha.weight",{128,4}); add("ssm_norm.weight",{32}); add("ssm_out.weight",{64,128});
    } else {
      add("attn_q.weight",{128,128}); add("attn_k.weight",{128,32}); add("attn_v.weight",{128,32});
      add("attn_output.weight",{64,128}); add("attn_q_norm.weight",{32}); add("attn_k_norm.weight",{32});
      add("indexer.q_proj.weight",{128,64}); add("indexer.k_proj.weight",{128,32});
      add("indexer.q_norm.weight",{32}); add("indexer.k_norm.weight",{32});
    }
    if (il==1) {
      add("ple_key.weight",{128,512}); add("ple_value.weight",{128,128}); add("ple_conv1d.weight",{4,512});
      for (const std::string norm:{"key","query","conv"}) add("ple_norm_"+norm+".weight",{512});
    }
    add("ffn_gate_inp.weight",{128,4}); add("ffn_gate_exps.weight",{128,32,4}); add("ffn_up_exps.weight",{128,32,4});
    add("ffn_down_exps.weight",{32,128,4}); add("ffn_gate_inp_shexp.weight",{128}); add("ffn_gate_shexp.weight",{128,32});
    add("ffn_up_shexp.weight",{128,32}); add("ffn_down_shexp.weight",{32,128});
  }
  return t;
}

struct Model { std::map<std::string,uint32_t> changed{}; std::string arch="qwen4exp"; uint16_t shard=0; uint32_t shard_type=2;
    std::vector<uint64_t> head_sizes{11,13,17,19}; };
inline std::string model(const Model& m, const std::vector<Tensor>& tensors) {
  std::map<std::string,uint32_t> fields{{"embedding_length",128},{"block_count",5},{"nextn_predict_layers",1},
      {"context_length",1024},{"attention.head_count",2},{"attention.head_count_kv",1},{"attention.key_length",32},
      {"attention.value_length",32},{"rope.dimension_count",8},{"expert_count",4},{"expert_used_count",2},
      {"expert_feed_forward_length",32},{"expert_shared_feed_forward_length",32},{"ssm.conv_kernel",4},
      {"ssm.state_size",32},{"ssm.group_count",1},{"ssm.time_step_rank",2},{"ssm.inner_size",64},
      {"hyper_connection.count",4},{"hyper_connection.low_rank",8},{"attention.indexer.head_count",2},
      {"attention.indexer.key_length",32},{"attention.indexer.top_k",8},{"ple.ngram_size",3},
      {"ple.heads_per_ngram",2},{"ple.conv_kernel",4},{"ple.eos_token_id",1},{"ple.image_token_id",0},
      {"embedding_length_per_layer_input",32}};
  for (const auto& [key,value]:m.changed) fields[key]=value;
  std::string out;
  uint64_t count=0;
  const auto key=[&](std::string_view name, uint32_t type) { text(out,name); put(out,type); ++count; };
  const auto array=[&](std::string_view name, uint32_t type, uint64_t n) { key(name,9); put(out,type); put(out,n); };
  key("general.architecture",8); text(out,m.arch);
  key("split.no",m.shard_type); put(out,m.shard);
  for (const auto& [name,value]:fields) { key("qwen4exp."+name,4); put(out,value); }
  key("qwen4exp.attention.layer_norm_rms_epsilon",6); put(out,1e-6f);
  key("qwen4exp.rope.freq_base",6); put(out,1e7f);
  array("qwen4exp.attention.recurrent_layers",7,5); out+=std::string{1,1,1,0,0};
  array("qwen4exp.attention.compress_ratios",4,5); for (uint32_t r:{0u,0u,0u,4u,4u}) put(out,r);
  array("qwen4exp.ple.layers",4,1); put(out,uint32_t(1));
  array("qwen4exp.ple.layer_multipliers",10,3); for (uint64_t v:{3u,5u,7u}) put(out,v);
  array("qwen4exp.ple.head_offsets",10,4); for (uint64_t v:{0u,11u,24u,41u}) put(out,v);
  array("qwen4exp.ple.head_vocab_sizes",10,m.head_sizes.size()); for (uint64_t v:m.head_sizes) put(out,v);
  array("tokenizer.ggml.tokens",8,2); text(out,"a"); text(out,"b");
  return write(out,count,tensors);
}
}
