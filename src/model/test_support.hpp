// Small GGUF files of a Qwen4, written for the config, tensor and engram tests.
#pragma once
#include "format/gguf.hpp"
#include "format/gguf_decode.hpp"
#include "core/test_support.hpp"

#include <array>
#include <bit>
#include <cstdio>
#include <fstream>
#include <functional>
#include <map>
#include <span>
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
// The payload's size in the tensor's format; a made-up format, or part of a block, takes four bytes a value.
inline uint64_t bytes(const Tensor& t) {
  uint64_t n=1; for (auto d:t.shape) n*=d;
  const auto packed=gguf_row_bytes(GgufType(t.type),n);
  return packed?*packed:n*4;
}
// Fills a tensor's payload, which is otherwise zero.
using TensorFill=std::function<void(const Tensor&, std::span<uint8_t>)>;
inline std::string write(const std::string& metadata, uint64_t count, const std::vector<Tensor>& tensors,
                         const TensorFill& fill={}) {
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
  size_t data=out.size();
  out.append(at,'\0');
  for (const auto& t:tensors) {
    if (fill) fill(t,{reinterpret_cast<uint8_t*>(out.data())+data,size_t(bytes(t))});
    data+=(bytes(t)+31)/32*32;
  }
  static int serial=0;
  const auto path="/tmp/zero-qwen4-"+std::to_string(getpid())+"-"+std::to_string(serial++)+".gguf";
  std::ofstream file(path,std::ios::binary);
  file.write(out.data(),std::streamsize(out.size()));
  file.close();
  test_require(bool(file),"cannot write the GGUF fixture");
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

struct MetadataValue { uint32_t type{}; std::string bytes; };
inline MetadataValue metadata_integer(uint32_t type, uint64_t value) {
  std::string out;
  if (type==0 || type==1 || type==7) put(out,uint8_t(value));
  else if (type==2 || type==3) put(out,uint16_t(value));
  else if (type==4 || type==5) put(out,uint32_t(value));
  else { test_require(type==10 || type==11,"invalid fixture integer type"); put(out,value); }
  return {type,std::move(out)};
}
inline MetadataValue metadata_array(uint32_t type, const std::vector<uint64_t>& values) {
  std::string out; put(out,type); put(out,uint64_t(values.size()));
  for (auto value:values) out+=metadata_integer(type,value).bytes;
  return {9,std::move(out)};
}
inline MetadataValue metadata_strings(const std::vector<std::string>& values) {
  std::string out; put(out,uint32_t(8)); put(out,uint64_t(values.size()));
  for (const auto& value:values) text(out,value);
  return {9,std::move(out)};
}
inline MetadataValue metadata_real(uint32_t type, double value) {
  std::string out;
  if (type==6) put(out,float(value));
  else { test_require(type==12,"invalid fixture real type"); put(out,value); }
  return {type,std::move(out)};
}
struct Model { std::map<std::string,uint32_t> changed{}; std::string arch="qwen4exp"; uint16_t shard=0; uint32_t shard_type=2;
    std::vector<uint64_t> head_sizes{11,13,17,19};
    std::map<std::string,MetadataValue> metadata{}; std::vector<std::string> omitted{}; };
inline std::string model(const Model& m, const std::vector<Tensor>& tensors, const TensorFill& fill={}) {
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
  std::string architecture; text(architecture,m.arch);
  std::map<std::string,MetadataValue> metadata{{"general.architecture",{8,std::move(architecture)}},
      {"split.no",metadata_integer(m.shard_type,m.shard)}};
  for (const auto& [name,value]:fields) metadata["qwen4exp."+name]=metadata_integer(4,value);
  metadata["qwen4exp.attention.layer_norm_rms_epsilon"]=metadata_real(6,1e-6f);
  metadata["qwen4exp.rope.freq_base"]=metadata_real(6,1e7f);
  metadata["qwen4exp.attention.recurrent_layers"]=metadata_array(7,{1,1,1,0,0});
  metadata["qwen4exp.attention.compress_ratios"]=metadata_array(4,{0,0,0,4,4});
  metadata["qwen4exp.ple.layers"]=metadata_array(4,{1});
  metadata["qwen4exp.ple.layer_multipliers"]=metadata_array(10,{3,5,7});
  metadata["qwen4exp.ple.head_offsets"]=metadata_array(10,{0,11,24,41});
  metadata["qwen4exp.ple.head_vocab_sizes"]=metadata_array(10,m.head_sizes);
  metadata["tokenizer.ggml.tokens"]=metadata_strings({"a","b"});
  for (const auto& [name,value]:m.metadata) metadata[name]=value;
  for (const auto& name:m.omitted) metadata.erase(name);
  std::string out;
  for (const auto& [name,value]:metadata) { text(out,name); put(out,value.type); out+=value.bytes; }
  return write(out,metadata.size(),tensors,fill);
}
}
