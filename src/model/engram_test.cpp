#include "model/engram.hpp"
#include "model/engram_reader.hpp"
#include "model/test_support.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <string>
#include <type_traits>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
// An engram table only comes from open(): one without rows would divide by its row size.
static_assert(!std::is_default_constructible_v<Qwen4Engram>);
// A reader keeps a reference to its table, so it must not take a temporary.
template<class Table> constexpr bool readable=requires { Qwen4EngramReader::create(std::declval<Table>()); };
static_assert(readable<const Qwen4Engram&> && !readable<Qwen4Engram&&>);
Qwen4Ple ple() {
  Qwen4Ple p{};
  p.ngram=3; p.heads_per_gram=2; p.eos=1; p.width=32;
  p.multipliers={3,5,7}; p.offsets={0,11,24,41}; p.sizes={11,13,17,19};
  return p;
}
// Serialize dimensions independently of the payload so parser failures are tested
// through the same public file path as the engram loader.
std::string serialized(std::vector<uint64_t> shape, uint32_t type=8, size_t payload=60*34,
                       bool prefix=false, std::string_view name="per_layer_token_embd.weight") {
  std::string file="GGUF";
  put(file,uint32_t(3)); put(file,uint64_t(prefix?2:1)); put(file,uint64_t(0));
  if(prefix) {
    text(file,"prefix.weight"); put(file,uint32_t(1)); put(file,uint64_t(16));
    put(file,uint32_t(0)); put(file,uint64_t(0));
  }
  text(file,name); put(file,uint32_t(shape.size()));
  for(auto dim:shape)put(file,dim);
  put(file,type); put(file,uint64_t(prefix?64:0));
  file.resize((file.size()+31)/32*32,'\0');
  if(prefix)file.append(64,char(0xa5));
  const size_t start=file.size();
  file.resize(start+payload);
  for(size_t i=0;i<payload;++i)file[start+i]=char(i/34*3+i%34);
  return file;
}
struct Fixture {
  std::string path;
  explicit Fixture(const std::string& file) {
    static unsigned serial=0;
    path="/tmp/zero-qwen4-engram-"+std::to_string(getpid())+"-"+std::to_string(serial++)+".gguf";
    std::ofstream out(path,std::ios::binary);
    out.write(file.data(),std::streamsize(file.size()));
    out.close();
    test_require(bool(out),"could not write engram fixture");
  }
  ~Fixture(){std::remove(path.c_str());}
};
void validation() {
  Qwen4Config config{}; config.ple=ple();
  Fixture missing(serialized({32,60}));
  test_require(std::remove(missing.path.c_str())==0,"could not remove fixture");
  test_require(!Qwen4Engram::open(missing.path,config),"accepted missing file");
  const auto rejected=[&](const std::string& file,bool parser_rejects) {
    Fixture fixture(file);
    const auto parsed=GgufFile::open(fixture.path);
    test_require(bool(parsed)!=parser_rejects,"unexpected GGUF parser validation result");
    test_require(!Qwen4Engram::open(fixture.path,config),"accepted incompatible engram");
  };
  rejected(serialized({1920}),false);
  rejected(serialized({32,60,1}),false);
  rejected(serialized({32,60},0,60*32*4),false);
  rejected(serialized({32,60},30,60*64-1),true);
  rejected(serialized({32,59},30,59*64),false);
  rejected(serialized({64,60},30,60*128),false);
  rejected(serialized({64,60},8,60*68),false);
  rejected(serialized({32,59},8,59*34),false);
  rejected(serialized({32,60},8,60*34,false,"other.weight"),false);
  rejected(serialized({32,60},8,60*34-1),true);
  rejected(serialized({32,UINT64_MAX}),true);
  rejected(serialized({32,UINT64_MAX/32}),true);
  config.ple.width=0;
  rejected(serialized({0,60},8,0),false);
  config.ple.width=31;
  rejected(serialized({32,60}),false);
  config.ple.width=32;
  const auto bf16=serialized({32,64},30,64*64,true);
  Fixture wide_rows(bf16);
  auto btable=test_value(Qwen4Engram::open(wide_rows.path,config));
  test_require(btable.type()==GgufType::BF16 && btable.row_bytes()==64 && btable.rows()==64,"wrong BF16 geometry");
  std::array<uint8_t,128> pair{};
  test_ok(btable.read(std::array<uint32_t,2>{63,0},pair));
  test_require(!std::memcmp(pair.data(),bf16.data()+bf16.size()-64,64) &&
               !std::memcmp(pair.data()+64,bf16.data()+btable.byte_offset(),64),"wrong BF16 row stride");
  test_require(!btable.read(std::array<uint32_t,2>{1,2},std::span(pair).first(127)),"short BF16 destination");
  Fixture padded(serialized({32,64},8,64*34+32,true));
  auto table=test_value(Qwen4Engram::open(padded.path,config));
  test_require(table.type()==GgufType::Q8_0 && table.rows()==64 && table.row_bytes()==34,"lost padded table dimensions");
  test_require(table.byte_offset()==table.file().data_offset()+64,"ignored tensor offset");
  std::array<uint8_t,68> out{};
  test_ok(table.read(std::array<uint32_t,2>{0,63},out));
  for(size_t i=0;i<34;++i) {
    test_require(out[i]==uint8_t(i),"prefix tensor leaked into first row");
    test_require(out[34+i]==uint8_t(63*3+i),"wrong padded last row");
  }
  // The GGUF parser can validate a sparse payload larger than memory without
  // allocating or reading it; its row size still must fit the engram API.
  config.ple.width=UINT32_MAX/32*32;
  config.ple.ngram=2; config.ple.heads_per_gram=1;
  config.ple.multipliers={3,5}; config.ple.offsets={0}; config.ple.sizes={1};
  const auto header=serialized({config.ple.width,1},8,0);
  Fixture wide(header);
  const uint64_t row_bytes=uint64_t(config.ple.width)/32*34;
  test_require(truncate(wide.path.c_str(),off_t(header.size()+row_bytes))==0,"could not extend sparse fixture");
  test_require(bool(GgufFile::open(wide.path)),"sparse wide table is not valid GGUF");
  const auto oversized=Qwen4Engram::open(wide.path,config);
  test_require(!oversized,"accepted row byte size overflowing uint32");
  test_require(oversized.error().code==ErrorCode::unsupported,"wrong row size overflow error");
  config.ple.width=UINT32_MAX/34*32;
  const auto supported_header=serialized({config.ple.width,1},8,0);
  Fixture supported(supported_header);
  const uint64_t supported_bytes=uint64_t(config.ple.width)/32*34;
  test_require(truncate(supported.path.c_str(),off_t(supported_header.size()+supported_bytes))==0,"could not extend supported fixture");
  const auto supported_table=test_value(Qwen4Engram::open(supported.path,config));
  test_require(supported_table.row_bytes()==supported_bytes,"rejected or narrowed representable row bytes");
}
void reads() {
  constexpr uint32_t count=60, bytes=34;
  Fixture fixture(serialized({32,count}));
  Qwen4Config config{};
  config.ple=ple();
  auto opened=Qwen4Engram::open(fixture.path,config);
  std::remove(fixture.path.c_str());
  auto before_binding=test_value(std::move(opened));
  const auto table=std::move(before_binding);
  test_require(before_binding.rows()==count && before_binding.row_bytes()==bytes,"move unexpectedly cleared table scalars");
  const std::vector<uint32_t> wanted{59,0,7,7};
  std::vector<uint8_t> out(wanted.size()*bytes);
  test_require(!before_binding.read(wanted,out),"moved-from table retained its file");
  test_ok(table.read({},{}));
  std::fill(out.begin(),out.end(),0xa5);
  test_ok(table.read({},out));
  test_require(std::ranges::all_of(out,[](auto b){return b==0xa5;}),"empty read changed output");
  test_ok(table.read(wanted,out));
  for (size_t r=0;r<wanted.size();++r)
    for (uint32_t i=0;i<bytes;++i) test_require(out[r*bytes+i]==uint8_t(wanted[r]*3+i),"wrong row bytes");
  test_require(!table.read(std::vector<uint32_t>{60},std::span(out).first(bytes)),"accepted a row past the table");
  test_require(!table.read(wanted,std::span(out).first(bytes)),"accepted a short destination");
  {
    auto reader=test_value(Qwen4EngramReader::create(table));
    test_require(!reader->finish(),"finished without a request");
    test_ok(reader->start({},{}));
    test_require(!reader->start({},{}),"overwrote empty outstanding request");
    test_ok(reader->finish());
    test_require(!reader->finish(),"finished empty request twice");
    for(const auto& ids:{wanted,std::vector<uint32_t>{3,2,1,0},wanted}) {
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
    std::fill(out.begin(),out.end(),0xff);
    test_ok(reader->start(wanted,out));  // destruction must drain a borrowed output before returning
  }
  for(size_t row=0;row<wanted.size();++row)for(size_t i=0;i<bytes;++i)
    test_require(out[row*bytes+i]==uint8_t(wanted[row]*3+i),"reader destruction did not drain its request");
}
}
int main() { reads(); validation(); }
