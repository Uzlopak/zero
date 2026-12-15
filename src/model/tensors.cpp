// The trunk's tensor names and shapes (GGUF order: row width first).
#include "model/tensors.hpp"

#include <algorithm>
#include <initializer_list>
#include <string>
#include <unordered_map>

namespace zero {
Status qwen4_check_tensors(const GgufFile& file, const Qwen4Config& c) {
  if (!c.layers || c.recurrent.size()<c.layers || c.ple.layer>=c.layers)
    return failure("Qwen4: the layer patterns do not cover the trunk",ErrorCode::validation);
  // GgufFile::open rejects duplicate tensor names before constructing the file.
  std::unordered_map<std::string_view,const GgufTensor*> tensors;
  for (const auto& tensor:file.tensors()) tensors.emplace(tensor.name,&tensor);
  const auto need=[&](const std::string& name, std::initializer_list<uint64_t> shape)->Status {
    const auto found=tensors.find(name);
    if (found==tensors.end()) return failure("Qwen4 GGUF: missing tensor "+name,ErrorCode::validation);
    if (!std::ranges::equal(found->second->shape,shape))
      return failure("Qwen4 GGUF: unexpected shape of "+name,ErrorCode::validation);
    if (!found->second->byte_size) return failure("Qwen4 GGUF: unknown format of "+name,ErrorCode::unsupported);
    return {};
  };
  const uint64_t n=c.hidden, wide=n*c.hc_count, key=uint64_t(c.head_dim)*c.kv_heads,
      query=uint64_t(c.head_dim)*c.heads, value=uint64_t(c.state_size)*c.value_heads,
      conv=2*uint64_t(c.state_size)*c.key_heads+value, index=c.indexer_dim;
  ZERO_CHECK(need("token_embd.weight",{n,c.vocab}));
  ZERO_CHECK(need("output.weight",{n,c.vocab}));
  ZERO_CHECK(need("output_hc_norm.weight",{wide}));
  ZERO_CHECK(need("output_hc_down.weight",{wide,c.hc_rank}));
  ZERO_CHECK(need("output_hc_up.weight",{c.hc_rank,wide}));
  for (uint32_t il=0;il<c.layers;++il) {
    const std::string at="blk."+std::to_string(il)+".";
    for (const char* side:{"hc_attn","hc_ffn"}) {
      ZERO_CHECK(need(at+side+"_norm.weight",{wide}));
      ZERO_CHECK(need(at+side+"_down_inject.weight",{wide,uint64_t(c.hc_rank)+c.hc_count}));
      ZERO_CHECK(need(at+side+"_up.weight",{c.hc_rank,wide}));
    }
    if (c.recurrent[il]) {
      ZERO_CHECK(need(at+"attn_qkv_gate.weight",{n,conv+value}));
      ZERO_CHECK(need(at+"ssm_conv1d.weight",{c.conv_taps,conv}));
      ZERO_CHECK(need(at+"ssm_dt.bias",{c.value_heads}));
      ZERO_CHECK(need(at+"ssm_a",{c.value_heads}));
      ZERO_CHECK(need(at+"ssm_beta_alpha.weight",{n,2*uint64_t(c.value_heads)}));
      ZERO_CHECK(need(at+"ssm_norm.weight",{c.state_size}));
      ZERO_CHECK(need(at+"ssm_out.weight",{value,n}));
    } else {
      ZERO_CHECK(need(at+"attn_q.weight",{n,2*query}));  // query and gate, per head
      ZERO_CHECK(need(at+"attn_k.weight",{n,key}));
      ZERO_CHECK(need(at+"attn_v.weight",{n,key}));
      ZERO_CHECK(need(at+"attn_output.weight",{query,n}));
      ZERO_CHECK(need(at+"attn_q_norm.weight",{c.head_dim}));
      ZERO_CHECK(need(at+"attn_k_norm.weight",{c.head_dim}));
      ZERO_CHECK(need(at+"indexer.q_proj.weight",{n,index*c.indexer_heads}));
      ZERO_CHECK(need(at+"indexer.k_proj.weight",{n,index}));
      ZERO_CHECK(need(at+"indexer.q_norm.weight",{index}));
      ZERO_CHECK(need(at+"indexer.k_norm.weight",{index}));
    }
    if (il==c.ple.layer) {
      // The per_layer_token_embd.weight table is checked by Qwen4Engram::open in the separate --ple file.
      ZERO_CHECK(need(at+"ple_key.weight",{n,wide}));
      ZERO_CHECK(need(at+"ple_value.weight",{n,n}));
      ZERO_CHECK(need(at+"ple_conv1d.weight",{c.ple.conv_taps,wide}));
      for (const char* norm:{"key","query","conv"}) ZERO_CHECK(need(at+"ple_norm_"+norm+".weight",{wide}));
    }
    ZERO_CHECK(need(at+"ffn_gate_inp.weight",{n,c.experts}));
    ZERO_CHECK(need(at+"ffn_gate_exps.weight",{n,c.expert_width,c.experts}));
    ZERO_CHECK(need(at+"ffn_up_exps.weight",{n,c.expert_width,c.experts}));
    ZERO_CHECK(need(at+"ffn_down_exps.weight",{c.expert_width,n,c.experts}));
    ZERO_CHECK(need(at+"ffn_gate_inp_shexp.weight",{n}));
    ZERO_CHECK(need(at+"ffn_gate_shexp.weight",{n,c.shared_width}));
    ZERO_CHECK(need(at+"ffn_up_shexp.weight",{n,c.shared_width}));
    ZERO_CHECK(need(at+"ffn_down_shexp.weight",{c.shared_width,n}));
  }
  return {};
}
}
