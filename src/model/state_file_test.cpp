#include "model/state_file.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <type_traits>
#include <vector>

namespace {
using namespace zero;
using Bytes=std::vector<uint8_t>;

std::string scratch(const char* name) {
  const auto directory=std::filesystem::temp_directory_path()/"zero_state_file_test";
  std::error_code ignored;
  std::filesystem::create_directories(directory,ignored);
  return (directory/name).string();
}
Bytes pattern(size_t count, uint8_t seed) {
  Bytes out(count);
  for (size_t i=0;i<count;++i) out[i]=uint8_t(seed+i*7);
  return out;
}
void write_two_sections(const std::string& path, uint64_t identity) {
  const std::vector<uint32_t> tokens{5,6,7};
  auto writer=test_value(Qwen4StateWriter::create(path,identity,tokens,2));
  const Bytes a=pattern(10,1), b=pattern(100000,9);
  test_ok(writer.begin("alpha",a.size()));
  test_ok(writer.append(a));
  test_ok(writer.begin("beta",b.size()));
  test_ok(writer.append(std::span(b).first(40000)));
  test_ok(writer.append(std::span(b).subspan(40000)));
  test_ok(writer.finish());
}

void round_trip() {
  const auto path=scratch("round_trip");
  write_two_sections(path,0x1234);
  auto reader=test_value(Qwen4StateReader::open(path,0x1234));
  test_require(reader.has_value(),"a file written for this identity opens");
  test_require(reader->tokens()==std::vector<uint32_t>({5,6,7}),"the tokens come back");
  test_require(reader->sections().size()==2 && reader->sections()[0].name=="alpha" && reader->sections()[1].size==100000,
               "the sections are listed with their sizes");
  Bytes a(10), b(100000);
  test_ok(reader->read(reader->sections()[0],0,a));
  test_ok(reader->read(reader->sections()[1],0,b));
  test_require(a==pattern(10,1) && b==pattern(100000,9),"the section bytes come back");
  Bytes tail(500);
  test_ok(reader->read(reader->sections()[1],99500,tail));
  const Bytes whole=pattern(100000,9);
  test_require(std::ranges::equal(tail,std::span(whole).subspan(99500)),"a read from an offset");
  test_require(!reader->read(reader->sections()[1],99800,tail),"a read past the section end fails");
}
void unusable_files() {
  const auto path=scratch("unusable");
  write_two_sections(path,1);
  test_require(!test_value(Qwen4StateReader::open(path,2)).has_value(),"another identity is not used");
  test_require(!test_value(Qwen4StateReader::open(scratch("missing_file"),1)).has_value(),"a missing file is not an error");
  std::filesystem::resize_file(path,std::filesystem::file_size(path)-1);
  test_require(!test_value(Qwen4StateReader::open(path,1)).has_value(),"a truncated file is not used");
  { std::ofstream(path)<<"not a state file"; }
  test_require(!test_value(Qwen4StateReader::open(path,1)).has_value(),"a foreign file is not used");
}
// A section whose size wraps past 2^64 points back into its own name, which holds a second, consistent header.
void wrapping_section() {
  const auto path=scratch("wrapping");
  std::string file="QZSTATE1";
  const auto put=[&](uint64_t value, int bytes) { for (int i=0;i<bytes;++i) file+=char(value>>(8*i)); };
  put(1,8); put(0,4); put(2,4);          // identity, no tokens, two sections
  put(10,2); put(0,2); put(8,8);         // the first name: a nameless section of 8 bytes
  put(uint64_t(0)-18,8);                 // the first size: back to the start of that name
  { std::ofstream(path,std::ios::binary)<<file; }
  test_require(!test_value(Qwen4StateReader::open(path,1)).has_value(),"a section size that wraps was accepted");
}
void writer_contract() {
  const auto path=scratch("contract");
  std::filesystem::remove(path);   // an earlier run must not decide what this one finds
  auto writer=test_value(Qwen4StateWriter::create(path,1,{},1));
  test_ok(writer.begin("only",4));
  test_require(!writer.append(pattern(5,0)),"more bytes than the section declared fail");
  test_require(!writer.finish(),"an unfinished writer cannot finish");
  std::error_code ignored;
  test_require(!std::filesystem::exists(path,ignored),"an unfinished file is never published under its name");
  // Assigning over a writer would leave its temporary file behind.
  static_assert(!std::is_move_assignable_v<Qwen4StateWriter>);
  // Finishing twice is the caller's mistake, not a file that cannot be written.
  auto done=test_value(Qwen4StateWriter::create(scratch("finished"),1,{},0));
  test_ok(done.finish());
  const Status again=done.finish();
  test_require(!again && again.error().code!=ErrorCode::io,"finishing twice was reported as a write failure");
}
}
int main() {
  round_trip();
  unusable_files();
  wrapping_section();
  writer_contract();
  return 0;
}
