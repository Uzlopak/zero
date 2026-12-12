#include "qwen4/model/qwen4_engram.hpp"
#include "core/test_support.hpp"
#include <array>
#include <bit>
#include <cstdio>
#include <fstream>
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
Qwen4Ple ple() {
  Qwen4Ple p{};
  p.ngram=3; p.heads_per_gram=2; p.eos=1; p.width=32;
  p.multipliers={3,5,7}; p.offsets={0,11,24,41}; p.sizes={11,13,17,19};
  return p;
}
std::vector<uint32_t> rows(std::vector<uint32_t> tokens, size_t first=0) {
  std::vector<uint32_t> out;
  test_ok(qwen4_ple_rows(ple(),tokens,first,out));
  return out;
}
void hash() {
  // Worked by hand: XOR of token*multiplier over 2 and 3 tokens, newest first.
  test_require(rows({10,20,30})==std::vector<uint32_t>{5,12,35,50, 3,12,33,50, 7,21,25,47},"wrong n-gram rows");
  test_require(rows({10,20,30},2)==std::vector<uint32_t>{7,21,25,47},"earlier tokens must still be context");
  // An EOS keeps its own context but cuts every later window.
  test_require(rows({10,1,30},1)==std::vector<uint32_t>{5,21,27,57, 7,15,27,53},"EOS did not reset the window");
  std::vector<uint32_t> out;
  test_require(!qwen4_ple_rows(ple(),std::vector<uint32_t>{1},2,out),"accepted a start past the sequence");
}
void reads() {
  constexpr uint32_t count=60, bytes=34;
  std::string file="GGUF";
  put(file,uint32_t(3)); put(file,uint64_t(1)); put(file,uint64_t(0));
  text(file,"per_layer_token_embd.weight"); put(file,uint32_t(2)); put(file,uint64_t(32)); put(file,uint64_t(count));
  put(file,uint32_t(8)); put(file,uint64_t(0));
  file.resize((file.size()+31)/32*32,'\0');
  for (uint32_t row=0;row<count;++row) for (uint32_t i=0;i<bytes;++i) file+=char(row*3+i);
  const auto path="/tmp/zero-qwen4-engram-"+std::to_string(getpid())+".gguf";
  std::ofstream(path,std::ios::binary).write(file.data(),std::streamsize(file.size()));
  Qwen4Config config{};
  config.ple=ple();
  const auto table=test_value(Qwen4Engram::open(path,config));
  std::remove(path.c_str());
  const std::vector<uint32_t> wanted{59,0,7,7};
  std::vector<uint8_t> out(wanted.size()*bytes);
  test_ok(table.read(wanted,out));
  for (size_t r=0;r<wanted.size();++r)
    for (uint32_t i=0;i<bytes;++i) test_require(out[r*bytes+i]==uint8_t(wanted[r]*3+i),"wrong row bytes");
  test_require(!table.read(std::vector<uint32_t>{60},std::span(out).first(bytes)),"accepted a row past the table");
  test_require(!table.read(wanted,std::span(out).first(bytes)),"accepted a short destination");
}
}
int main() { hash(); reads(); }
