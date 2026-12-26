#include "model/state_file.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <csignal>
#include <filesystem>
#include <fstream>
#include <sys/resource.h>
#include <type_traits>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;
using Bytes=std::vector<uint8_t>;

// One directory per run, so that two runs never share files; removed when the run ends.
struct Scratch {
  std::string path=(std::filesystem::temp_directory_path()/"zero_state_file_test.XXXXXX").string();
  Scratch() { test_require(mkdtemp(path.data())!=nullptr,"cannot create the scratch directory"); }
  ~Scratch() { std::error_code ignored; std::filesystem::remove_all(path,ignored); }
};
std::string scratch(const char* name) {
  static const Scratch directory;
  return directory.path+"/"+name;
}
size_t temporaries(const std::string& path) {
  const std::filesystem::path file{path};
  const std::string prefix=file.filename().string()+".tmp.";
  size_t count=0;
  for (const auto& entry:std::filesystem::directory_iterator(file.parent_path()))
    count+=entry.path().filename().string().starts_with(prefix);
  return count;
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
// A file that is there but cannot be looked up is an error, not a missing file.
void unsearchable_directory() {
  if (!geteuid()) return;  // root searches every directory
  const auto directory=scratch("locked");
  std::filesystem::create_directory(directory);
  write_two_sections(directory+"/state",1);
  std::filesystem::permissions(directory,std::filesystem::perms::none);
  const bool refused=!Qwen4StateReader::open(directory+"/state",1);
  std::filesystem::permissions(directory,std::filesystem::perms::owner_all);
  test_require(refused,"a file that cannot be looked up was reported as missing");
}
// After a write failed, the file holds part of it: no retry may publish it.
void failed_write() {
  const auto path=scratch("failed_write");
  const Bytes bytes=pattern(1<<20,3);
  auto writer=test_value(Qwen4StateWriter::create(path,1,{},1));
  test_ok(writer.begin("big",bytes.size()));
  rlimit before{};
  test_require(!getrlimit(RLIMIT_FSIZE,&before),"cannot read the file size limit");
  const rlimit small{1<<16,before.rlim_max};
  std::signal(SIGXFSZ,SIG_IGN);
  test_require(!setrlimit(RLIMIT_FSIZE,&small),"cannot limit the file size");
  const Status failed=writer.append(bytes);
  test_require(!setrlimit(RLIMIT_FSIZE,&before),"cannot restore the file size limit");
  test_require(!failed,"a write past the file size limit succeeded");
  test_require(!writer.append(bytes),"a failed write was retried");
  test_require(!writer.finish(),"a file with a failed write was published");
  test_require(!std::filesystem::exists(path),"a file with a failed write was published");
}
// The writer takes no more than the reader accepts.
void limits() {
  const auto path=scratch("limits");
  const std::vector<uint32_t> tokens((size_t{1}<<24)+1);
  test_require(!Qwen4StateWriter::create(path,1,tokens,0),"more tokens than a reader takes");
  test_require(!Qwen4StateWriter::create(path,1,{},(1u<<20)+1),"more sections than a reader takes");
  auto writer=test_value(Qwen4StateWriter::create(path,1,std::span(tokens).first(size_t{1}<<24),0));
  test_ok(writer.finish());
  test_require(test_value(Qwen4StateReader::open(path,1)).has_value(),"the most tokens a writer takes");
}
// A killed process leaves its temporary file, with the prompt in it.
void abandoned_files() {
  const auto path=scratch("killed");
  const auto plant=[](const std::string& name) { std::ofstream(name)<<"tokens of a private prompt"; };
  plant(path+".tmp.Ab12Cd");
  plant(path+".tmp.notours");
  plant(scratch("other.tmp.Ab12Cd"));
  std::filesystem::create_symlink(scratch("other.tmp.Ab12Cd"),path+".tmp.LiNk42");
  auto writing=test_value(Qwen4StateWriter::create(path,1,{},0));
  test_require(temporaries(path)==4,"the planted files and the writer's own");
  Qwen4StateWriter::remove_abandoned(path);
  test_require(temporaries(path)==3 && !std::filesystem::exists(path+".tmp.Ab12Cd"),
               "only the abandoned temporary file is removed");
  test_require(std::filesystem::exists(scratch("other.tmp.Ab12Cd")),"another name's files are left alone");
  test_ok(writing.finish());  // a file still being written stays
}
void writer_contract() {
  const auto path=scratch("contract");
  {
    auto writer=test_value(Qwen4StateWriter::create(path,1,{},1));
    test_ok(writer.begin("only",4));
    test_require(!writer.append(pattern(5,0)),"more bytes than the section declared fail");
    test_require(!writer.finish(),"an unfinished writer cannot finish");
    test_require(temporaries(path)==1,"the file is written under a temporary name");
  }
  test_require(!temporaries(path),"an unfinished writer left its temporary file behind");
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
  unsearchable_directory();
  failed_write();
  limits();
  abandoned_files();
  return 0;
}
