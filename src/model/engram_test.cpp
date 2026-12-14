#include "model/engram.hpp"
#include "model/engram_reader.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cstdio>
#include <fstream>
#include <string>
#include <type_traits>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
// An engram table only comes from open(): one without rows would divide by its row size.
static_assert(!std::is_default_constructible_v<Qwen4Engram>);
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
  // Descriptions made by hand are refused whole, even with no token to hash.
  const auto refused=[&](const Qwen4Ple& p) { return !qwen4_ple_rows(p,std::vector<uint32_t>{},0,out); };
  Qwen4Ple bad=ple();
  bad.heads_per_gram=0; bad.offsets.clear(); bad.sizes.clear();
  test_require(refused(bad),"accepted an n-gram without heads");
  bad=ple(); bad.sizes[3]=0;
  test_require(refused(bad),"accepted an empty head");
  bad=ple(); bad.offsets[3]=UINT32_MAX;
  test_require(refused(bad),"accepted rows past 32 bits");
  // A head without a size addresses nothing.
  bad=ple(); bad.sizes.pop_back();
  test_require(bad.rows()==41,"rows() read past the sizes");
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
  auto opened=Qwen4Engram::open(path,config);
  std::remove(path.c_str());
  const auto table=test_value(std::move(opened));
  const std::vector<uint32_t> wanted{59,0,7,7};
  std::vector<uint8_t> out(wanted.size()*bytes);
  test_ok(table.read(wanted,out));
  for (size_t r=0;r<wanted.size();++r)
    for (uint32_t i=0;i<bytes;++i) test_require(out[r*bytes+i]==uint8_t(wanted[r]*3+i),"wrong row bytes");
  test_require(!table.read(std::vector<uint32_t>{60},std::span(out).first(bytes)),"accepted a row past the table");
  test_require(!table.read(wanted,std::span(out).first(bytes)),"accepted a short destination");
  {
    auto reader=test_value(Qwen4EngramReader::create(table));
    test_require(!reader->finish(),"finished without a request");
    for(const std::vector<uint32_t> ids:{wanted,std::vector<uint32_t>{3,2,1,0},wanted}) {
      std::fill(out.begin(),out.end(),0);
      test_ok(reader->start(ids,out));
      test_require(!reader->start(ids,out),"overwrote an outstanding request");
      test_ok(reader->finish());
      for(size_t row=0;row<ids.size();++row)for(size_t i=0;i<bytes;++i)
        test_require(out[row*bytes+i]==uint8_t(ids[row]*3+i),"background row differs");
      test_require(!reader->finish(),"consumed a request twice");
    }
    const std::vector<uint32_t> invalid{count};
    test_ok(reader->start(invalid,out));
    test_require(!reader->finish(),"lost an asynchronous read error");
    test_ok(reader->start(wanted,std::span(out).first(bytes)));
    test_require(!reader->finish(),"accepted a short asynchronous destination");
    test_ok(reader->start(wanted,out));
    test_ok(reader->finish());
    test_ok(reader->start(wanted,out));  // destruction must drain a borrowed output before returning
  }
  for(size_t row=0;row<wanted.size();++row)for(size_t i=0;i<bytes;++i)
    test_require(out[row*bytes+i]==uint8_t(wanted[row]*3+i),"reader destruction did not drain its request");
  // Rows of no width, which only a config made by hand can ask for.
  std::string none="GGUF";
  put(none,uint32_t(3)); put(none,uint64_t(1)); put(none,uint64_t(0));
  text(none,"per_layer_token_embd.weight"); put(none,uint32_t(2)); put(none,uint64_t(0)); put(none,uint64_t(count));
  put(none,uint32_t(8)); put(none,uint64_t(0));
  none.resize((none.size()+31)/32*32,'\0');
  std::ofstream(path,std::ios::binary).write(none.data(),std::streamsize(none.size()));
  config.ple.width=0;
  const auto empty=Qwen4Engram::open(path,config);
  std::remove(path.c_str());
  test_require(!empty,"accepted rows of no width");
}
}
int main() { hash(); reads(); }
