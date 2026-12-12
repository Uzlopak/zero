#include "reference/qwen35_config.hpp"

#include <cmath>
#include <cstring>

namespace zero {
namespace {
Result<const GgufMetadata*> entry(const GgufFile& file, std::string_view key) {
  const auto name="qwen35."+std::string(key);
  const auto found=file.metadata().find(name);
  if (found==file.metadata().end()) return failure("Qwen3.5 GGUF: missing metadata "+name);
  return &found->second;
}
Result<uint32_t> integer(const GgufFile& file, std::string_view key) {
  ZERO_ASSIGN(m,entry(file,key));
  const bool is_signed=m->type==1 || m->type==3 || m->type==5;
  const bool is_unsigned=m->type==0 || m->type==2 || m->type==4;
  const uint64_t value=is_signed?uint64_t(m->signed_integer):m->integer;
  if ((!is_signed && !is_unsigned) || (is_signed && m->signed_integer<0) || !value || value>UINT32_MAX)
    return failure("Qwen3.5 GGUF: expected a positive 32-bit integer "+std::string(key));
  return uint32_t(value);
}
Result<float> real(const GgufFile& file, std::string_view key) {
  ZERO_ASSIGN(m,entry(file,key));
  if ((m->type!=6 && m->type!=12) || !std::isfinite(float(m->real)) || !(float(m->real)>0))
    return failure("Qwen3.5 GGUF: expected a positive real "+std::string(key));
  return float(m->real);
}
}

Result<Qwen35Config> Qwen35Config::create(const GgufFile& file) {
  const auto architecture=file.metadata().find("general.architecture");
  if (architecture==file.metadata().end() || architecture->second.text!="qwen35")
    return failure("Qwen3.5 GGUF: expected architecture qwen35",ErrorCode::unsupported);
  Qwen35Config c{};
  struct Field { uint32_t Qwen35Config::*member; const char* key; };
  for (const Field field:{Field{&Qwen35Config::hidden,"embedding_length"},{&Qwen35Config::blocks,"block_count"},
      {&Qwen35Config::intermediate,"feed_forward_length"},{&Qwen35Config::heads,"attention.head_count"},
      {&Qwen35Config::kv_heads,"attention.head_count_kv"},{&Qwen35Config::head_dim,"attention.key_length"},
      {&Qwen35Config::rope_dims,"rope.dimension_count"},{&Qwen35Config::conv_taps,"ssm.conv_kernel"},
      {&Qwen35Config::state_size,"ssm.state_size"},{&Qwen35Config::key_heads,"ssm.group_count"},
      {&Qwen35Config::value_heads,"ssm.time_step_rank"},{&Qwen35Config::inner,"ssm.inner_size"},
      {&Qwen35Config::context,"context_length"}}) {
    ZERO_ASSIGN(value,integer(file,field.key));
    c.*field.member=value;
  }
  ZERO_ASSIGN(epsilon,real(file,"attention.layer_norm_rms_epsilon")); c.epsilon=epsilon;
  ZERO_ASSIGN(base,real(file,"rope.freq_base")); c.rope_base=base;
  ZERO_ASSIGN(value_dim,integer(file,"attention.value_length"));
  const auto tokens=file.metadata().find("tokenizer.ggml.tokens");
  if (tokens==file.metadata().end() || !tokens->second.array_size || tokens->second.array_size>UINT32_MAX)
    return failure("Qwen3.5 GGUF: missing vocabulary");
  c.vocab=uint32_t(tokens->second.array_size);
  for (const auto& tensor:file.tensors())
    if (tensor.name=="output.weight") c.output_weight=tensor.name;
  uint32_t draft=0;
  if (file.metadata().contains("qwen35.nextn_predict_layers")) {
    ZERO_ASSIGN(count,integer(file,"nextn_predict_layers")); draft=count;
  }
  const uint32_t total=c.blocks;
  c.draft_block=draft==1;
  if (draft>=total) return failure("Qwen3.5 GGUF: no trunk blocks");
  c.blocks=total-draft;
  if (c.hidden%32 || c.intermediate%32 || value_dim!=c.head_dim || c.head_dim%32 || c.heads%c.kv_heads ||
      c.rope_dims%2 || c.rope_dims>c.head_dim || c.conv_taps<2 || c.state_size%32 ||
      c.value_heads%c.key_heads || uint64_t(c.state_size)*c.value_heads!=c.inner)
    return failure("Qwen3.5 GGUF: unsupported dimensions",ErrorCode::unsupported);
  ZERO_ASSIGN(layers,entry(file,"attention.recurrent_layers"));
  if (layers->type!=9 || layers->array_type!=7 || layers->array_size!=total || layers->array_bytes.size()<total)
    return failure("Qwen3.5 GGUF: invalid recurrent layer pattern");
  for (uint32_t i=0;i<c.blocks;++i) c.recurrent.push_back(layers->array_bytes[i]!=0);
  return c;
}
}
