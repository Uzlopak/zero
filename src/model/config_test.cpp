#include "model/config.hpp"
#include "model/engram.hpp"
#include "model/test_support.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <limits>
#include <map>
#include <numeric>

namespace {
using namespace zero;
static_assert([] {
  const Qwen4Config c;
  const Qwen4Ple p;
  const std::array values{c.hidden,c.layers,c.heads,c.kv_heads,c.head_dim,c.rope_dims,c.context,c.vocab,
      c.experts,c.experts_used,c.expert_width,c.shared_width,c.conv_taps,c.state_size,c.key_heads,c.value_heads,
      c.inner,c.hc_count,c.hc_rank,c.indexer_heads,c.indexer_dim,c.indexer_top_k,c.pool,
      c.ple.layer,c.ple.ngram,c.ple.heads_per_gram,c.ple.conv_taps,c.ple.eos,c.ple.image,c.ple.width,
      p.layer,p.ngram,p.heads_per_gram,p.conv_taps,p.eos,p.image,p.width};
  return std::ranges::all_of(values,[](uint32_t value) { return value==0; }) && c.epsilon==0 && c.rope_base==0 &&
      c.recurrent.empty() && c.ple.multipliers.empty() && p.multipliers.empty() && p.offsets.empty() && p.sizes.empty();
}(),"default construction must initialize all configuration scalars");
using Loaded=Result<Qwen4Config>;
[[nodiscard]] Loaded load(const Model& m={}, const std::vector<Tensor>& tensors=trunk()) {
  const auto path=model(m,tensors);
  auto file=test_value(GgufFile::open(path));
  std::remove(path.c_str());
  return Qwen4Config::create(file);
}
bool engram(const Qwen4Config& c, Tensor table) {
  const auto path=write({},0,{table});
  const auto opened=Qwen4Engram::open(path,c);
  std::remove(path.c_str());
  if (opened) test_require(opened->rows()==table.shape[1] && opened->row_bytes()==34 && opened->byte_offset()%32==0,
      "wrong engram row geometry");
  return bool(opened);
}
Model field(std::string_view name, MetadataValue value) {
  return {.metadata={{"qwen4exp."+std::string(name),std::move(value)}}};
}
// Refused by the rule under test: `diagnostic` is part of that rule's message.
void rejected(const Model& m, std::string_view diagnostic, std::string_view message) {
  const auto c=load(m);
  test_require(!c && c.error().message.contains(diagnostic),
      c?std::string(message):std::string(message)+": refused by another rule, "+c.error().message);
}
void parser_rejected(const Model& m, std::string_view diagnostic) {
  const auto path=model(m,{});
  const auto opened=GgufFile::open(path);
  std::remove(path.c_str());
  test_require(!opened && opened.error().message.contains(diagnostic),
      "malformed serialized array must fail in the GGUF reader");
}
void metadata_types() {
  constexpr uint32_t integers[]{0,1,2,3,4,5,10,11};
  for (const auto type:integers) {
    auto c=load(field("context_length",metadata_integer(type,123)));
    test_require(c && c->context==123,"valid scalar integer width lost its value");
    c=load({.metadata={{"split.no",metadata_integer(type,0)}}});
    test_require(bool(c),"valid first shard integer width was rejected");
    rejected({.metadata={{"split.no",metadata_integer(type,1)}}},"first shard","accepted a later shard integer width");
    c=load(field("ple.layer_multipliers",metadata_array(type,{3,5,7})));
    test_require(c && c->ple.multipliers==std::vector<uint64_t>{3,5,7},"valid integer list width lost its values");
    c=load(field("attention.recurrent_layers",metadata_array(type,{1,1,1,0,0})));
    test_require(c && c->recurrent==std::vector<bool>{true,true,true,false},"integer recurrent pattern changed");
    const uint64_t maximum=type==0?UINT8_MAX:type==1?INT8_MAX:type==2?UINT16_MAX:type==3?INT16_MAX:
        type==4?UINT32_MAX:type==5?INT32_MAX:type==10?UINT64_MAX:uint64_t(INT64_MAX);
    c=load(field("ple.layer_multipliers",metadata_array(type,{maximum,0,1})));
    test_require(c && c->ple.multipliers==std::vector<uint64_t>{maximum,0,1},"integer list maximum lost exact bits");
  }
  for (const auto type:{1u,3u,5u,11u}) {
    rejected(field("context_length",metadata_integer(type,UINT64_MAX)),"integer context_length",
        "accepted a negative scalar integer");
    rejected({.metadata={{"split.no",metadata_integer(type,UINT64_MAX)}}},"integer split.no",
        "accepted a negative shard number");
    rejected(field("ple.layer_multipliers",metadata_array(type,{3,UINT64_MAX,7})),
        "negative value in ple.layer_multipliers","accepted a negative hash multiplier");
    rejected(field("attention.recurrent_layers",metadata_array(type,{1,1,UINT64_MAX,0,0})),
        "negative value in attention.recurrent_layers","accepted a negative layer indicator");
  }
  for (const auto type:{10u,11u}) {
    const auto c=load(field("context_length",metadata_integer(type,UINT32_MAX)));
    test_require(c && c->context==UINT32_MAX,"64-bit scalar lost a valid uint32 maximum");
    rejected(field("context_length",metadata_integer(type,uint64_t(UINT32_MAX)+1)),"integer context_length",
        "scalar exceeded uint32 range");
  }
  for (const auto& value:{metadata_integer(7,0),metadata_real(6,0),metadata_real(12,0),
      MetadataValue{8,std::string(8,'\0')},metadata_array(4,{0})})
    rejected({.metadata={{"split.no",value}}},"integer split.no","accepted a noninteger shard number");
  rejected(field("context_length",metadata_integer(7,1)),"integer context_length","accepted a boolean dimension");
  rejected(field("context_length",metadata_real(6,128)),"integer context_length","accepted a real dimension");
  rejected(field("ple.layers",metadata_integer(4,1)),"array ple.layers","accepted a scalar layer list");
  rejected(field("ple.layers",metadata_strings({"1"})),"array ple.layers","accepted a string layer list");
  auto reals=metadata_array(4,{1});
  reals.bytes[0]=6;
  rejected(field("ple.layers",reals),"array ple.layers","accepted a floating-point layer list");
  const auto c=load(field("ple.layer_multipliers",metadata_array(10,{UINT64_MAX,uint64_t(INT64_MAX)+1,0})));
  test_require(c && c->ple.multipliers==std::vector<uint64_t>{UINT64_MAX,uint64_t(INT64_MAX)+1,0},
      "uint64 hash multipliers must remain exact, including zero and the sign bit");
  const auto zero=load(field("ple.layer_multipliers",metadata_array(7,{0,1,0})));
  test_require(zero && zero->ple.multipliers==std::vector<uint64_t>{0,1,0},"valid boolean list or zero multiplier rejected");
  parser_rejected(field("attention.recurrent_layers",metadata_array(7,{1,2,1,0,0})),"boolean array");
  auto truncated=metadata_array(10,{3});
  const uint64_t count=1000000;
  const auto raw=std::bit_cast<std::array<char,8>>(count);
  truncated.bytes.replace(4,8,raw.data(),raw.size());
  parser_rejected(field("ple.layer_multipliers",truncated),"array length");
}
void vocabulary_and_reals() {
  rejected({.omitted={"tokenizer.ggml.tokens"}},"vocabulary","accepted a missing vocabulary");
  rejected({.metadata={{"tokenizer.ggml.tokens",metadata_strings({})}}},"vocabulary","accepted an empty vocabulary");
  for (const auto& value:{metadata_array(4,{0,1}),metadata_array(7,{0,1}),metadata_integer(4,2)})
    rejected({.metadata={{"tokenizer.ggml.tokens",value}}},"vocabulary","accepted a vocabulary that is not strings");
  const auto one=load({.metadata={{"tokenizer.ggml.tokens",metadata_strings({"only"})}}});
  test_require(one && one->vocab==1,"valid one-token vocabulary rejected");
  // The hash uses eos as a cut/padding value; image is presently unused.
  const auto sentinels=load({.changed={{"ple.eos_token_id",UINT32_MAX},{"ple.image_token_id",UINT32_MAX}}});
  test_require(sentinels && sentinels->ple.eos==UINT32_MAX && sentinels->ple.image==UINT32_MAX,
      "PLE sentinels must retain their exact uint32 values");
  for (const auto key:{"attention.layer_norm_rms_epsilon","rope.freq_base"}) {
    for (const auto type:{6u,12u}) {
      const auto c=load(field(key,metadata_real(type,0.125)));
      test_require(c && (key==std::string_view("rope.freq_base")?c->rope_base:c->epsilon)==0.125f,
          "valid floating-point metadata changed");
      for (const auto value:{0.0,-0.5,std::numeric_limits<double>::quiet_NaN(),
          std::numeric_limits<double>::infinity(),-std::numeric_limits<double>::infinity()})
        rejected(field(key,metadata_real(type,value)),"positive real","accepted a nonpositive or nonfinite real");
    }
    rejected(field(key,metadata_integer(4,1)),"positive real","accepted an integer instead of a real");
    rejected(field(key,metadata_real(12,std::numeric_limits<double>::max())),"positive real",
        "real overflows float storage");
    rejected(field(key,metadata_real(12,std::numeric_limits<double>::lowest())),"positive real",
        "accepted extreme negative real");
    rejected(field(key,metadata_real(12,std::numeric_limits<double>::min())),"positive real",
        "real underflows float storage");
    const double maximum=std::numeric_limits<float>::max();
    rejected(field(key,metadata_real(12,std::nextafter(maximum,std::numeric_limits<double>::infinity()))),
        "positive real","accepted a double above the finite float range that rounds down to its maximum");
    for (const auto value:{maximum,std::nextafter(maximum,0.0),double(std::numeric_limits<float>::min()),
        double(std::numeric_limits<float>::denorm_min())}) {
      const auto c=load(field(key,metadata_real(12,value)));
      test_require(c && (key==std::string_view("rope.freq_base")?c->rope_base:c->epsilon)==float(value),
          "valid double at a float storage boundary changed");
    }
  }
}
void layer_patterns() {
  auto c=load(field("attention.recurrent_layers",metadata_array(7,{1,1,1,1,1})));
  test_require(c && c->pool==0 && c->recurrent==std::vector<bool>(4,true),"all-recurrent trunk must use pool zero");
  c=load({.changed={{"nextn_predict_layers",0}}});
  test_require(c && c->layers==5 && c->recurrent.size()==5,"zero draft layers must preserve every trunk layer");
  // A file converted without the draft block has no count at all.
  c=load({.omitted={"qwen4exp.nextn_predict_layers"}});
  test_require(c && c->layers==5,"an absent draft layer count must be read as zero");
  for (const auto draft:{5u,6u})
    rejected({.changed={{"nextn_predict_layers",draft}}},"no trunk blocks","accepted no trunk blocks");
  rejected(field("nextn_predict_layers",metadata_integer(5,UINT32_MAX)),"integer nextn_predict_layers",
      "accepted negative draft layers");
  for (const auto key:{"attention.recurrent_layers","attention.compress_ratios"}) {
    rejected(field(key,metadata_array(4,{1,1,1,4})),"layer patterns","accepted a short layer pattern");
    rejected(field(key,metadata_array(4,{1,1,1,4,4,4})),"layer patterns","accepted a long layer pattern");
  }
  for (const auto ratio:{uint64_t(0),uint64_t(1),uint64_t(UINT32_MAX)+1})
    rejected(field("attention.compress_ratios",metadata_array(10,{0,0,0,ratio,4})),"compress ratios",
        "accepted invalid attention ratio");
  rejected({.changed={{"attention.indexer.top_k",10}}},"top-k","accepted top-k containing a partial pool");
  Model two;
  two.metadata["qwen4exp.attention.recurrent_layers"]=metadata_array(7,{1,1,0,0,0});
  two.metadata["qwen4exp.attention.compress_ratios"]=metadata_array(4,{0,0,4,4,4});
  c=load(two);
  test_require(c && c->pool==4 && !c->recurrent[2],"matching attention pools must be supported");
  two.metadata["qwen4exp.attention.compress_ratios"]=metadata_array(4,{0,0,2,4,4});
  rejected(two,"compress ratios","accepted inconsistent attention pool sizes");
  rejected(field("ple.layers",metadata_array(4,{})),"one PLE layer","accepted no PLE layers");
  rejected(field("ple.layers",metadata_array(4,{1,2})),"one PLE layer","accepted multiple PLE layers");
  rejected(field("ple.layers",metadata_array(4,{3})),"must be recurrent","accepted PLE on attention layer");
  rejected(field("ple.layers",metadata_array(4,{4})),"one PLE layer","accepted PLE in excluded draft block");
  rejected(field("ple.layers",metadata_array(10,{uint64_t(UINT32_MAX)+1})),"one PLE layer",
      "truncated an oversized PLE layer index");
  c=load(field("ple.layers",metadata_array(4,{0})));
  test_require(c && c->ple.layer==0,"valid recurrent PLE placement rejected");
}
// Offsets of `heads` one-row PLE heads, each on its own row.
std::vector<uint64_t> first_rows(size_t heads) {
  std::vector<uint64_t> offsets(heads);
  std::iota(offsets.begin(),offsets.end(),uint64_t{0});
  return offsets;
}
// Each rule on the trunk's dimensions, broken alone: the other rules still hold.
void dimensions() {
  const std::pair<const char*,std::map<std::string,uint32_t>> cases[]{
      {"a value width other than the key width",{{"attention.value_length",64}}},
      {"a head width of part vectors",{{"attention.key_length",48},{"attention.value_length",48}}},
      {"heads that the key heads do not divide",{{"attention.head_count",3},{"attention.head_count_kv",2}}},
      {"an odd RoPE width",{{"rope.dimension_count",7}}},
      {"a RoPE wider than its head",{{"rope.dimension_count",34}}},
      {"more used experts than exist",{{"expert_used_count",5}}},
      {"a state convolution of one tap",{{"ssm.conv_kernel",1}}},
      {"a state of part vectors",{{"ssm.state_size",48},{"ssm.inner_size",96}}},
      {"one hyper-connection stream",{{"hyper_connection.count",1}}},
      {"value heads that the key heads do not divide",{{"ssm.group_count",4}}},
      {"an inconsistent inner width",{{"ssm.inner_size",32}}}};
  for (const auto& [name,changed]:cases) rejected({.changed=changed},"unsupported dimensions",name);
}
void ple_limits() {
  for (const auto ngram:{0u,1u})
    rejected({.changed={{"ple.ngram_size",ngram}}},"integer ple.ngram_size","accepted an n-gram of one token");
  for (const auto ngram:{9u,UINT32_MAX})
    rejected({.changed={{"ple.ngram_size",ngram}}},"PLE hash description","accepted an unsupported PLE ngram size");
  rejected({.changed={{"ple.heads_per_ngram",0}}},"integer ple.heads_per_ngram","accepted zero PLE heads");
  for (const auto heads:{33u,UINT32_MAX})
    rejected({.changed={{"ple.heads_per_ngram",heads}}},"PLE hash description","accepted more than 64 PLE heads");
  rejected(field("ple.layer_multipliers",metadata_array(10,{3,5})),"PLE hash description",
      "accepted a short multiplier list");
  rejected(field("ple.head_offsets",metadata_array(10,{0,11,24})),"PLE hash description","accepted a short offset list");
  rejected(field("ple.head_vocab_sizes",metadata_array(10,{11,13,17,19,23})),"PLE hash description",
      "accepted an extra head size");
  rejected({.changed={{"embedding_length_per_layer_input",31}}},"PLE hash description","accepted unaligned PLE width");
  rejected(field("ple.head_vocab_sizes",metadata_array(10,{11,13,uint64_t(INT32_MAX)+1,19})),"range out of bounds",
      "accepted oversized PLE head size");
  rejected(field("ple.head_offsets",metadata_array(10,{0,11,UINT64_MAX,41})),"range out of bounds",
      "accepted overflowing PLE head end");
  rejected(field("ple.head_offsets",metadata_array(10,{0,11,24,uint64_t(INT32_MAX)-18})),"range out of bounds",
      "accepted head past signed row limit");
  const auto edge=load(field("ple.head_offsets",metadata_array(10,{0,11,24,uint64_t(INT32_MAX)-19})));
  test_require(edge && edge->ple.rows()==INT32_MAX,"valid head ending at signed row limit rejected");
  // Each head owns its rows; adjacent and reordered ranges are fine, shared rows mean corrupt metadata.
  test_require(bool(load(field("ple.head_offsets",metadata_array(10,{49,36,19,0})))),"reordered PLE heads rejected");
  for (const auto& offsets:{std::vector<uint64_t>{0,0,24,41},{0,10,24,41},{25,11,24,41},{0,11,24,40},{41,11,24,41}})
    rejected(field("ple.head_offsets",metadata_array(10,offsets)),"overlapping","accepted overlapping PLE heads");
  // A file from before the image id: its n-gram hash takes the EOS token in its place, as llama.cpp's does.
  const auto old=load({.changed={{"ple.eos_token_id",7}},.omitted={"qwen4exp.ple.image_token_id"}});
  test_require(old && old->ple.image==7,"an absent image token id must be read as the EOS token");
  Model maximum{.changed={{"embedding_length",2048},{"ple.ngram_size",2},{"ple.heads_per_ngram",64}}};
  maximum.metadata["qwen4exp.ple.layer_multipliers"]=metadata_array(10,{0,UINT64_MAX});
  maximum.metadata["qwen4exp.ple.head_offsets"]=metadata_array(10,first_rows(64));
  maximum.metadata["qwen4exp.ple.head_vocab_sizes"]=metadata_array(10,std::vector<uint64_t>(64,1));
  const auto heads=load(maximum);
  test_require(heads && heads->ple.heads()==64,"valid maximum PLE head count rejected");
  maximum.changed={{"embedding_length",224},{"ple.ngram_size",8},{"ple.heads_per_ngram",1}};
  maximum.metadata["qwen4exp.ple.layer_multipliers"]=metadata_array(10,std::vector<uint64_t>(8,0));
  maximum.metadata["qwen4exp.ple.head_offsets"]=metadata_array(10,first_rows(7));
  maximum.metadata["qwen4exp.ple.head_vocab_sizes"]=metadata_array(10,std::vector<uint64_t>(7,1));
  const auto ngram=load(maximum);
  test_require(ngram && ngram->ple.ngram==8 && ngram->ple.heads()==7,"valid maximum ngram size rejected");
}
}

int main() {
  metadata_types();
  vocabulary_and_reals();
  layer_patterns();
  dimensions();
  ple_limits();
  const auto c=test_value(load());
  test_require(c.layers==4 && c.vocab==2 && c.pool==4 && c.recurrent==std::vector<bool>{true,true,true,false},
      "the draft block must be excluded from the trunk");
  test_require(c.ple.layer==1 && c.ple.heads()==4 && c.ple.rows()==60 && c.ple.multipliers==std::vector<uint64_t>{3,5,7},
      "wrong PLE description");
  rejected({.arch="qwen35"},"architecture","accepted another architecture");
  rejected({.shard=1},"first shard","accepted a later shard");
  rejected({.shard=1,.shard_type=3},"first shard","accepted a later shard numbered with a signed type");
  for (const auto taps:{0u,1u})
    rejected({.changed={{"ple.conv_kernel",taps}}},"integer ple.conv_kernel","accepted a PLE convolution of one tap");
  rejected({.head_sizes={11,13,17}},"PLE hash description","accepted a short PLE head list");
  rejected({.head_sizes={11,13,0,19}},"range out of bounds","accepted an empty PLE head");
  rejected({.changed={{"embedding_length_per_layer_input",64}}},"PLE hash description",
      "accepted engram rows that do not fill the model width");
  test_require(engram(c,{"per_layer_token_embd.weight",{32,60},8}),"rejected a complete table");
  test_require(engram(c,{"per_layer_token_embd.weight",{32,64},8}),"rejected a padded table");
  test_require(!engram(c,{"per_layer_token_embd.weight",{32,59},8}),"accepted a short table");
  test_require(!engram(c,{"per_layer_token_embd.weight",{64,60},8}),"accepted a wrong row width");
  test_require(!engram(c,{"per_layer_token_embd.weight",{32,60},0}),"accepted an F32 engram table");
  test_require(!engram(c,{"token_embd.weight",{32,60},8}),"accepted another tensor");
}
