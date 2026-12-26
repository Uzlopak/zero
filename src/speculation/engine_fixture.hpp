// A Qwen4 the whole engine runs, written for the speculation test: the real geometry and tensor formats with
// random weights, but 16 experts, 2,048 tokens, two recurrent layers, one attention layer and the MTP block.
// The output matrix has only rows kLive nonzero, so the model says one of few tokens and drafts are often right.
#pragma once
#include "model/test_support.hpp"

#include <algorithm>
#include <cstring>
#include <random>

namespace zero {
inline constexpr uint32_t kEngineVocab=2048, kEngineHidden=2048, kPleHeads=16, kPleRows=101;
inline constexpr uint32_t kLive[]{3,5,9};

inline std::vector<Tensor> engine_tensors() {
  constexpr uint32_t f32=0, f16=1, q8=8, q4k=12, q5k=13, q6k=14, iq4=23, bf16=30;
  constexpr uint64_t n=kEngineHidden, wide=4*n, experts=16, width=512, rank=256;
  std::vector<Tensor> t{{"token_embd.weight",{n,kEngineVocab},q5k},{"output.weight",{n,kEngineVocab},q6k},
      {"output_hc_norm.weight",{wide},f32},{"output_hc_down.weight",{wide,rank},q8},{"output_hc_up.weight",{rank,wide},q8}};
  for (uint32_t il=0;il<4;++il) {
    const bool draft=il==3, recurrent=il<2;
    const auto add=[&](const std::string& name, std::vector<uint64_t> shape, uint32_t type) {
      t.push_back({"blk."+std::to_string(il)+"."+name,std::move(shape),draft && type!=f32 && type!=bf16?q5k:type});
    };
    for (const std::string side:{"hc_attn","hc_ffn"}) {
      add(side+"_norm.weight",{wide},f32);
      add(side+"_down_inject.weight",{wide,rank+4},q8);
      add(side+"_up.weight",{rank,wide},q6k);
    }
    if (recurrent) {
      add("attn_qkv_gate.weight",{n,12288},q5k); add("ssm_conv1d.weight",{4,8192},f32); add("ssm_dt.bias",{32},f32);
      add("ssm_a",{32},f32); add("ssm_beta_alpha.weight",{n,64},q8); add("ssm_norm.weight",{128},f32);
      add("ssm_out.weight",{4096,n},q8);
    } else {
      add("attn_q.weight",{n,8192},q8); add("attn_k.weight",{n,512},q8); add("attn_v.weight",{n,512},q8);
      add("attn_output.weight",{4096,n},q8); add("attn_q_norm.weight",{256},f32); add("attn_k_norm.weight",{256},f32);
      add("indexer.q_proj.weight",{n,512},bf16); add("indexer.k_proj.weight",{n,128},bf16);
      add("indexer.q_norm.weight",{128},f32); add("indexer.k_norm.weight",{128},f32);
    }
    if (il==1) {
      add("ple_key.weight",{n,wide},bf16); add("ple_value.weight",{n,n},bf16); add("ple_conv1d.weight",{4,wide},f16);
      for (const std::string norm:{"key","query","conv"}) add("ple_norm_"+norm+".weight",{wide},f32);
    }
    add("ffn_gate_inp.weight",{n,experts},f32); add("ffn_gate_exps.weight",{n,width,experts},iq4);
    add("ffn_up_exps.weight",{n,width,experts},iq4); add("ffn_down_exps.weight",{width,n,experts},q4k);
    add("ffn_gate_inp_shexp.weight",{n},f32); add("ffn_gate_shexp.weight",{n,width},q8);
    add("ffn_up_shexp.weight",{n,width},q8); add("ffn_down_shexp.weight",{width,n},q8);
    if (draft) {
      add("nextn.eh_proj.weight",{2*n,n},q5k); add("nextn.enorm.weight",{n},f32);
      add("nextn.hc_head_down.weight",{wide,rank},q5k); add("nextn.hc_head_norm.weight",{wide},f32);
      add("nextn.hc_head_up.weight",{rank,wide},q5k); add("nextn.hnorm.weight",{wide},f32);
    }
  }
  return t;
}

// Small random weights: finite activations, and the same bytes every run.
inline void engine_fill(const Tensor& t, std::span<uint8_t> out) {
  std::mt19937 random(uint32_t(std::hash<std::string>{}(t.name)));
  const auto half=[&](size_t at, uint16_t value) { std::memcpy(out.data()+at,&value,2); };
  const auto noise=[&](size_t at, size_t count) { for (size_t i=0;i<count;++i) out[at+i]=uint8_t(random()); };
  if (t.type==0) {
    const bool one=t.name.ends_with("norm.weight") || (t.name.contains("norm_") && !t.name.contains("ssm"));
    for (size_t at=0;at<out.size();at+=4) {
      const float value=one?1.f:(float(random()%2001)-1000.f)*5e-5f;
      std::memcpy(out.data()+at,&value,4);
    }
  } else if (t.type==1) {
    for (size_t at=0;at<out.size();at+=2) half(at,uint16_t(0x3000|(random()&0x8000)));
  } else if (t.type==30) {
    for (size_t at=0;at<out.size();at+=2) half(at,uint16_t(0x3c80|(random()&0x807f)));
  } else {
    const auto block=*gguf_block(GgufType(t.type));
    const bool output=t.name=="output.weight";
    const size_t row=output?out.size()/kEngineVocab:0;
    for (size_t at=0;at<out.size();at+=block.bytes) {
      // The block scale: at the block's end in Q6_K, at its start elsewhere (with a zero minimum after it).
      const uint16_t scale=t.type==8?0x0c00:0x0800;
      if (output) {
        if (std::ranges::find(kLive,uint32_t(at/row))==std::end(kLive)) continue;
        noise(at,block.bytes);
        half(at+block.bytes-2,0x2000);
      } else if (t.type==14) {
        noise(at,block.bytes);
        half(at+block.bytes-2,scale);
      } else {
        noise(at,block.bytes);
        half(at,scale);
        if (t.type==12 || t.type==13) half(at+2,0);
      }
    }
  }
}

inline std::string engine_model() {
  Model m;
  m.changed={{"embedding_length",kEngineHidden},{"block_count",4},{"nextn_predict_layers",1},{"context_length",1024},
      {"attention.head_count",16},{"attention.head_count_kv",2},{"attention.key_length",256},
      {"attention.value_length",256},{"rope.dimension_count",64},{"expert_count",16},{"expert_used_count",8},
      {"expert_feed_forward_length",512},{"expert_shared_feed_forward_length",512},{"ssm.conv_kernel",4},
      {"ssm.state_size",128},{"ssm.group_count",16},{"ssm.time_step_rank",32},{"ssm.inner_size",4096},
      {"hyper_connection.count",4},{"hyper_connection.low_rank",256},{"attention.indexer.head_count",4},
      {"attention.indexer.key_length",128},{"attention.indexer.top_k",2048},{"ple.ngram_size",3},
      {"ple.heads_per_ngram",kPleHeads/2},{"ple.conv_kernel",4},{"ple.eos_token_id",1},{"ple.image_token_id",0},
      {"embedding_length_per_layer_input",kEngineHidden/kPleHeads}};
  std::vector<uint64_t> offsets, sizes(kPleHeads,kPleRows);
  for (uint32_t h=0;h<kPleHeads;++h) offsets.push_back(uint64_t(h)*kPleRows);
  std::vector<std::string> tokens;
  for (uint32_t i=0;i<kEngineVocab;++i) tokens.push_back("t"+std::to_string(i));
  m.metadata={{"qwen4exp.attention.recurrent_layers",metadata_array(7,{1,1,0,0})},
      {"qwen4exp.attention.compress_ratios",metadata_array(4,{0,0,4,4})},
      {"qwen4exp.ple.head_offsets",metadata_array(10,offsets)},
      {"qwen4exp.ple.head_vocab_sizes",metadata_array(10,sizes)},
      {"tokenizer.ggml.tokens",metadata_strings(tokens)}};
  return model(m,engine_tensors(),engine_fill);
}

inline std::string engine_engram() {
  Model m;
  return write({},0,{{"per_layer_token_embd.weight",{kEngineHidden/kPleHeads,uint64_t(kPleHeads)*kPleRows},8}},engine_fill);
}
}
