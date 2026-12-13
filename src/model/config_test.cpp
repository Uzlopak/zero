#include "model/config.hpp"
#include "model/engram.hpp"
#include "model/test_support.hpp"
#include "core/test_support.hpp"

namespace {
using namespace zero;
using Loaded=Result<Qwen4Config>;
Loaded load(const Model& m={}, const std::vector<Tensor>& tensors=trunk()) {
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
}

int main() {
  const auto c=test_value(load());
  test_require(c.layers==4 && c.vocab==2 && c.pool==4 && c.recurrent==std::vector<bool>{true,true,true,false},
      "the draft block must be excluded from the trunk");
  test_require(c.ple.layer==1 && c.ple.heads()==4 && c.ple.rows()==60 && c.ple.multipliers==std::vector<uint64_t>{3,5,7},
      "wrong PLE description");
  test_require(!load({.arch="qwen35"}),"accepted another architecture");
  test_require(!load({.shard=1}),"accepted a later shard");
  test_require(!load({.shard=1,.shard_type=3}),"accepted a later shard numbered with a signed type");
  test_require(!load({.changed={{"ple.conv_kernel",1}}}),"accepted a PLE convolution of one tap");
  test_require(!load({.changed={{"attention.value_length",64}}}),"accepted mismatched K/V widths");
  test_require(!load({.changed={{"ssm.inner_size",32}}}),"accepted an inconsistent inner width");
  test_require(!load({.changed={{"expert_used_count",5}}}),"accepted more used experts than exist");
  test_require(!load({.changed={{"ple.conv_kernel",0}}}),"accepted a PLE convolution without taps");
  test_require(!load({.head_sizes={11,13,17}}),"accepted a short PLE head list");
  test_require(!load({.head_sizes={11,13,0,19}}),"accepted an empty PLE head");
  test_require(!load({.changed={{"embedding_length_per_layer_input",64}}}),
      "accepted engram rows that do not fill the model width");
  test_require(engram(c,{"per_layer_token_embd.weight",{32,60},8}),"rejected a complete table");
  test_require(engram(c,{"per_layer_token_embd.weight",{32,64},8}),"rejected a padded table");
  test_require(!engram(c,{"per_layer_token_embd.weight",{32,59},8}),"accepted a short table");
  test_require(!engram(c,{"per_layer_token_embd.weight",{64,60},8}),"accepted a wrong row width");
  test_require(!engram(c,{"per_layer_token_embd.weight",{32,60},0}),"accepted a table that is not Q8_0");
  test_require(!engram(c,{"token_embd.weight",{32,60},8}),"accepted another tensor");
  return 0;
}
