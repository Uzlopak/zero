#include "model/config.hpp"

#include <algorithm>
#include <cmath>
#include <limits>

namespace zero {
namespace {
[[nodiscard]] Result<const GgufMetadata*> entry(const GgufFile& file, std::string_view key) {
  const auto name="qwen4exp."+std::string(key);
  const auto found=file.metadata().find(name);
  if (found==file.metadata().end()) return failure("Qwen4 GGUF: missing metadata "+name);
  return &found->second;
}
[[nodiscard]] Result<uint32_t> integer(const GgufMetadata& m, std::string_view key, uint32_t minimum) {
  using M=GgufMetadata;
  const bool is_signed=m.type==M::I8 || m.type==M::I16 || m.type==M::I32 || m.type==M::I64;
  const bool is_unsigned=m.type==M::U8 || m.type==M::U16 || m.type==M::U32 || m.type==M::U64;
  const uint64_t value=is_signed?uint64_t(m.signed_integer):m.integer;
  if ((!is_signed && !is_unsigned) || (is_signed && m.signed_integer<0) || value<minimum || value>UINT32_MAX)
    return failure("Qwen4 GGUF: invalid integer "+std::string(key));
  return uint32_t(value);
}
[[nodiscard]] Result<uint32_t> integer(const GgufFile& file, std::string_view key, uint32_t minimum=1) {
  ZERO_ASSIGN(m,entry(file,key));
  return integer(*m,key,minimum);
}
// A key the converter leaves out for some checkpoints, read as llama.cpp reads it: optional.
[[nodiscard]] Result<uint32_t> optional_integer(const GgufFile& file, std::string_view key, uint32_t absent) {
  if (!file.metadata().contains("qwen4exp."+std::string(key))) return absent;
  return integer(file,key,0);
}
[[nodiscard]] Result<float> real(const GgufFile& file, std::string_view key) {
  ZERO_ASSIGN(m,entry(file,key));
  if ((m->type!=GgufMetadata::F32 && m->type!=GgufMetadata::F64) || !std::isfinite(m->real) || !(m->real>0) ||
      m->real>std::numeric_limits<float>::max())
    return failure("Qwen4 GGUF: expected a positive real "+std::string(key));
  const auto value=float(m->real);
  if (!(value>0)) return failure("Qwen4 GGUF: expected a positive real "+std::string(key));
  return value;
}
// GGUF arrays store little-endian integers or canonical 0/1 booleans.
[[nodiscard]] Result<std::vector<uint64_t>> list(const GgufFile& file, std::string_view key) {
  ZERO_ASSIGN(m,entry(file,key));
  const uint32_t t=m->array_type;
  using M=GgufMetadata;
  const bool is_signed=t==M::I8 || t==M::I16 || t==M::I32 || t==M::I64;
  const size_t width=t==M::U8||t==M::I8||t==M::Bool?1:t==M::U16||t==M::I16?2:t==M::U32||t==M::I32?4:t==M::U64||t==M::I64?8:0;
  if (m->type!=M::Array || !width || m->array_bytes.size()/width<m->array_size)
    return failure("Qwen4 GGUF: invalid array "+std::string(key));
  std::vector<uint64_t> values(m->array_size,0);
  for (size_t i=0;i<values.size();++i) {
    for (size_t byte=0;byte<width;++byte)
      values[i]|=uint64_t(m->array_bytes[i*width+byte])<<(byte*8);
    if (is_signed && (values[i]>>(width*8-1)))
      return failure("Qwen4 GGUF: negative value in "+std::string(key));
    if (t==M::Bool && values[i]>1) return failure("Qwen4 GGUF: invalid boolean in "+std::string(key));
  }
  return values;
}
[[nodiscard]] Result<Qwen4Ple> parse_ple(const GgufFile& file, uint32_t layers, uint32_t hidden) {
  Qwen4Ple p{};
  ZERO_ASSIGN(where,list(file,"ple.layers"));
  if (where.size()!=1 || where[0]>=layers) return failure("Qwen4 GGUF: expected one PLE layer",ErrorCode::unsupported);
  p.layer=uint32_t(where[0]);
  ZERO_ASSIGN(ngram,integer(file,"ple.ngram_size",2)); p.ngram=ngram;
  ZERO_ASSIGN(per_gram,integer(file,"ple.heads_per_ngram")); p.heads_per_gram=per_gram;
  ZERO_ASSIGN(taps,integer(file,"ple.conv_kernel",2)); p.conv_taps=taps;
  ZERO_ASSIGN(eos,integer(file,"ple.eos_token_id",0)); p.eos=eos;
  // Without it (a text-only checkpoint) the EOS token stands in; image input is then refused, as no pad matches.
  ZERO_ASSIGN(image,optional_integer(file,"ple.image_token_id",p.eos)); p.image=image;
  ZERO_ASSIGN(width,integer(file,"embedding_length_per_layer_input")); p.width=width;
  ZERO_ASSIGN(multipliers,list(file,"ple.layer_multipliers")); p.multipliers=std::move(multipliers);
  ZERO_ASSIGN(offsets,list(file,"ple.head_offsets")); p.offsets=std::move(offsets);
  ZERO_ASSIGN(sizes,list(file,"ple.head_vocab_sizes")); p.sizes=std::move(sizes);
  const uint64_t heads=uint64_t(p.ngram-1)*p.heads_per_gram;
  if (p.ngram>8 || heads>64 || p.multipliers.size()!=p.ngram || p.offsets.size()!=heads || p.sizes.size()!=heads ||
      p.width%32 || p.width*heads!=hidden)
    return failure("Qwen4 GGUF: inconsistent PLE hash description");
  for (size_t h=0;h<heads;++h)
    if (!p.sizes[h] || p.sizes[h]>INT32_MAX || p.offsets[h]>INT32_MAX-p.sizes[h])
      return failure("Qwen4 GGUF: PLE head range out of bounds");
  // Each head owns its rows. Shared ones mean corrupt metadata, such as offsets rounded through a float type.
  for (size_t a=0;a<heads;++a)
    for (size_t b=a+1;b<heads;++b)
      if (p.offsets[a]<p.offsets[b]+p.sizes[b] && p.offsets[b]<p.offsets[a]+p.sizes[a])
        return failure("Qwen4 GGUF: PLE heads "+std::to_string(a)+" and "+std::to_string(b)+" have overlapping row ranges");
  return p;
}
}

uint64_t Qwen4Ple::rows() const {
  uint64_t end=0;
  for (size_t h=0;h<std::min(offsets.size(),sizes.size());++h) end=std::max(end,offsets[h]+sizes[h]);
  return end;
}

Result<Qwen4Config> Qwen4Config::create(const GgufFile& file) {
  const auto architecture=file.metadata().find("general.architecture");
  if (architecture==file.metadata().end() || architecture->second.text!="qwen4exp")
    return failure("Qwen4 GGUF: expected architecture qwen4exp",ErrorCode::unsupported);
  const auto shard=file.metadata().find("split.no");
  if (shard!=file.metadata().end()) {
    ZERO_ASSIGN(index,integer(shard->second,"split.no",0));
    if (index!=0) return failure("Qwen4 GGUF: pass the first shard");
  }
  Qwen4Config c{};
  struct Field { uint32_t Qwen4Config::*member; const char* key; };
  for (const Field field:{Field{&Qwen4Config::hidden,"embedding_length"},{&Qwen4Config::layers,"block_count"},
      {&Qwen4Config::heads,"attention.head_count"},{&Qwen4Config::kv_heads,"attention.head_count_kv"},
      {&Qwen4Config::head_dim,"attention.key_length"},{&Qwen4Config::rope_dims,"rope.dimension_count"},
      {&Qwen4Config::context,"context_length"},{&Qwen4Config::experts,"expert_count"},
      {&Qwen4Config::experts_used,"expert_used_count"},{&Qwen4Config::expert_width,"expert_feed_forward_length"},
      {&Qwen4Config::shared_width,"expert_shared_feed_forward_length"},{&Qwen4Config::conv_taps,"ssm.conv_kernel"},
      {&Qwen4Config::state_size,"ssm.state_size"},{&Qwen4Config::key_heads,"ssm.group_count"},
      {&Qwen4Config::value_heads,"ssm.time_step_rank"},{&Qwen4Config::inner,"ssm.inner_size"},
      {&Qwen4Config::hc_count,"hyper_connection.count"},{&Qwen4Config::hc_rank,"hyper_connection.low_rank"},
      {&Qwen4Config::indexer_heads,"attention.indexer.head_count"},
      {&Qwen4Config::indexer_dim,"attention.indexer.key_length"},
      {&Qwen4Config::indexer_top_k,"attention.indexer.top_k"}}) {
    ZERO_ASSIGN(value,integer(file,field.key));
    c.*field.member=value;
  }
  ZERO_ASSIGN(epsilon,real(file,"attention.layer_norm_rms_epsilon")); c.epsilon=epsilon;
  ZERO_ASSIGN(base,real(file,"rope.freq_base")); c.rope_base=base;
  ZERO_ASSIGN(value_dim,integer(file,"attention.value_length"));
  const auto tokens=file.metadata().find("tokenizer.ggml.tokens");
  if (tokens==file.metadata().end() || tokens->second.type!=GgufMetadata::Array || tokens->second.array_type!=GgufMetadata::String ||
      !tokens->second.array_size || tokens->second.array_size>UINT32_MAX)
    return failure("Qwen4 GGUF: missing vocabulary");
  c.vocab=uint32_t(tokens->second.array_size);
  const uint32_t total=c.layers;
  ZERO_ASSIGN(draft,optional_integer(file,"nextn_predict_layers",0));  // absent: converted without the draft block
  if (draft>=total) return failure("Qwen4 GGUF: no trunk blocks");
  c.layers=total-draft;
  if (c.hidden%32 || value_dim!=c.head_dim || c.head_dim%32 || c.heads%c.kv_heads || c.rope_dims%2 ||
      c.rope_dims>c.head_dim || c.experts_used>c.experts || c.conv_taps<2 || c.state_size%32 || c.hc_count<2 ||
      c.value_heads%c.key_heads || uint64_t(c.state_size)*c.value_heads!=c.inner)
    return failure("Qwen4 GGUF: unsupported dimensions",ErrorCode::unsupported);
  ZERO_ASSIGN(recurrent,list(file,"attention.recurrent_layers"));
  ZERO_ASSIGN(ratios,list(file,"attention.compress_ratios"));
  if (recurrent.size()!=total || ratios.size()!=total) return failure("Qwen4 GGUF: invalid layer patterns");
  for (uint32_t i=0;i<c.layers;++i) {
    c.recurrent.push_back(recurrent[i]!=0);
    if (c.recurrent.back()) continue;
    // Every attention layer selects blocks of the same size.
    if (ratios[i]<2 || ratios[i]>UINT32_MAX || (c.pool && ratios[i]!=c.pool))
      return failure("Qwen4 GGUF: unsupported attention compress ratios",ErrorCode::unsupported);
    c.pool=uint32_t(ratios[i]);
  }
  if (c.pool && c.indexer_top_k%c.pool) return failure("Qwen4 GGUF: top-k is not a whole number of blocks");
  ZERO_ASSIGN(hash,parse_ple(file,c.layers,c.hidden));
  c.ple=std::move(hash);
  if (!c.recurrent[c.ple.layer]) return failure("Qwen4 GGUF: the PLE layer must be recurrent",ErrorCode::unsupported);
  return c;
}
}
