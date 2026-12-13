#include "dflash2/model.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
std::unexpected<Error> invalid(const std::string& detail) {
  return failure("DFlash 2 checkpoint: "+detail,ErrorCode::validation);
}
float widen(uint16_t bits) { return std::bit_cast<float>(uint32_t(bits)<<16); }
}

Result<Dflash2Model> Dflash2Model::open(const std::string& directory) {
  Dflash2Model model;
  ZERO_ASSIGN(file,SafeTensorsFile::open(directory+"/model.safetensors"));
  model.file_=std::move(file);
  ZERO_CHECK(dflash2_read_config(directory+"/config.json",model.config_));
  const auto& c=model.config_;
  if (c.targets.empty() || c.heads%c.kv_heads || c.hidden%c.conv_group || c.head_dim%2 || c.top_k>c.vocab ||
      c.block<2 || !c.layers) return invalid("unsupported geometry");
  // Probing the shapes now makes a config that disagrees with the tensors fail at open.
  const uint64_t projected=uint64_t(2)*c.conv_kernel*(c.hidden/c.conv_group);
  const std::string layer="layers."+std::to_string(c.layers-1)+".";
  // One tensor for each size of the config, so that weights() cannot be the first to find one wrong.
  const uint64_t heads=uint64_t(c.heads)*c.head_dim, keys=uint64_t(c.kv_heads)*c.head_dim;
  const std::pair<std::string,std::vector<uint64_t>> probes[]{
      {"norm.weight",{c.hidden}}, {"hidden_norm.weight",{c.hidden}},
      {"fc.weight",{c.hidden,uint64_t(c.targets.size())*c.hidden}},
      {"candidate_selector.hidden_projection.weight",{c.rank,c.hidden}},
      {layer+"self_attn.q_norm.weight",{c.head_dim}}, {layer+"self_attn.q_proj.weight",{heads,c.hidden}},
      {layer+"self_attn.k_proj.weight",{keys,c.hidden}}, {layer+"mlp.gate_proj.weight",{c.ff,c.hidden}},
      {layer+"attention_conv.kernel_projection.weight",{projected,c.hidden}},
      {layer+"mlp_conv.base_kernel",{2,c.conv_kernel,c.hidden}}};
  for (const auto& [name,shape]:probes) ZERO_CHECK(model.check(name,shape).transform([](const SafeTensor*) {}));
  if (model.file_.find("layers."+std::to_string(c.layers)+".input_layernorm.weight")) return invalid("more layers than configured");
  return model;
}

Result<const SafeTensor*> Dflash2Model::check(const std::string& name, std::vector<uint64_t> shape) const {
  ZERO_ASSIGN(tensor,file_.find(name));
  if (tensor->dtype!="BF16" || !std::ranges::equal(tensor->shape,shape)) return invalid("unexpected type or shape of "+name);
  return tensor;
}

Result<std::vector<float>> Dflash2Model::floats(const std::string& name, std::vector<uint64_t> shape) const {
  ZERO_ASSIGN(tensor,check(name,std::move(shape)));
  const uint64_t count=tensor->elements();
  std::vector<float> values(count);
  for (uint64_t i=0;i<count;++i) {
    uint16_t bits;
    std::memcpy(&bits,tensor->bytes.data()+2*i,2);
    values[i]=widen(bits);
    if (!std::isfinite(values[i])) return invalid("non-finite values in "+name);
  }
  return values;
}

Result<Dflash2Codebooks> Dflash2Model::codebooks() const {
  const auto& c=config_;
  Dflash2Codebooks books;
  books.rank=c.rank;
  for (const auto& [name,target]:{std::pair{"candidate_selector.predecessor_codebook",&books.predecessor},
                                   {"candidate_selector.successor_codebook",&books.successor}}) {
    ZERO_ASSIGN(tensor,file_.find(name));
    if (tensor->dtype!="BF16" || !std::ranges::equal(tensor->shape,std::vector<uint64_t>{c.vocab,c.rank}) ||
        reinterpret_cast<uintptr_t>(tensor->bytes.data())%alignof(uint16_t)) return invalid(std::string("unexpected ")+name);
    *target=std::span(reinterpret_cast<const uint16_t*>(tensor->bytes.data()),size_t(c.vocab)*c.rank);
    // BF16 with every exponent bit set is an infinity or a NaN.
    if (std::ranges::any_of(*target,[](uint16_t bits) { return (bits&0x7f80)==0x7f80; }))
      return invalid(std::string("non-finite values in ")+name);
  }
  return books;
}

Result<Dflash2Weights> Dflash2Model::weights() const {
  const auto& c=config_;
  const uint64_t h=c.hidden, q=uint64_t(c.heads)*c.head_dim, kv=uint64_t(c.kv_heads)*c.head_dim,
                 projected=uint64_t(2)*c.conv_kernel*(h/c.conv_group);
  Dflash2Weights out{c,{},{},{},{},std::vector<Dflash2Layer>(c.layers)};
  const auto load=[&](std::vector<float>& target, const std::string& name, std::vector<uint64_t> shape) -> Status {
    ZERO_ASSIGN(values,floats(name,std::move(shape)));
    target=std::move(values);
    return {};
  };
  ZERO_CHECK(load(out.fc,"fc.weight",{h,c.targets.size()*h}));
  ZERO_CHECK(load(out.hidden_norm,"hidden_norm.weight",{h}));
  ZERO_CHECK(load(out.norm,"norm.weight",{h}));
  ZERO_CHECK(load(out.selector_gate,"candidate_selector.hidden_projection.weight",{c.rank,h}));
  for (uint32_t l=0;l<c.layers;++l) {
    auto& w=out.layers[l];
    const auto p="layers."+std::to_string(l)+".";
    ZERO_CHECK(load(w.input_norm,p+"input_layernorm.weight",{h}));
    ZERO_CHECK(load(w.post_norm,p+"post_attention_layernorm.weight",{h}));
    ZERO_CHECK(load(w.q_norm,p+"self_attn.q_norm.weight",{c.head_dim}));
    ZERO_CHECK(load(w.k_norm,p+"self_attn.k_norm.weight",{c.head_dim}));
    ZERO_CHECK(load(w.q,p+"self_attn.q_proj.weight",{q,h}));
    ZERO_CHECK(load(w.k,p+"self_attn.k_proj.weight",{kv,h}));
    ZERO_CHECK(load(w.v,p+"self_attn.v_proj.weight",{kv,h}));
    ZERO_CHECK(load(w.o,p+"self_attn.o_proj.weight",{h,q}));
    ZERO_CHECK(load(w.gate,p+"mlp.gate_proj.weight",{c.ff,h}));
    ZERO_CHECK(load(w.up,p+"mlp.up_proj.weight",{c.ff,h}));
    ZERO_CHECK(load(w.down,p+"mlp.down_proj.weight",{h,c.ff}));
    ZERO_CHECK(load(w.attention_base,p+"attention_conv.base_kernel",{2,c.conv_kernel,h}));
    ZERO_CHECK(load(w.attention_projection,p+"attention_conv.kernel_projection.weight",{projected,h}));
    ZERO_CHECK(load(w.mlp_base,p+"mlp_conv.base_kernel",{2,c.conv_kernel,h}));
    ZERO_CHECK(load(w.mlp_projection,p+"mlp_conv.kernel_projection.weight",{projected,h}));
  }
  return out;
}
}
