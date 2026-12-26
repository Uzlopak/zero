// ReadAhead over a generated file: ranges at any offset, read in the background or on demand. Needs no GPU.
#include "format/read_ahead.hpp"
#include "core/file_read.hpp"
#include "core/test_support.hpp"
#include <fcntl.h>

#include <algorithm>
#include <filesystem>
#include <random>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <unistd.h>
#include <vector>

namespace {
using namespace zero;

// A file of its own for each run, removed with its directory.
struct Fixture {
  std::string directory, path;
  std::vector<uint8_t> content;
  explicit Fixture(size_t bytes) : content(bytes) {
    std::mt19937 rng(3);
    for (auto& byte:content) byte=uint8_t(rng());
    std::error_code error;
    directory=(std::filesystem::temp_directory_path(error)/"zero-read-ahead-XXXXXX").string();
    test_require(!error && mkdtemp(directory.data()),"temporary directory");
    path=directory+"/model";
    const int fd=::open(path.c_str(),O_WRONLY|O_CREAT|O_EXCL,0600);
    test_require(fd>=0 && write(fd,content.data(),content.size())==ssize_t(content.size()) && !close(fd),"fixture file");
  }
  Fixture(const Fixture&)=delete;
  Fixture& operator=(const Fixture&)=delete;
  ~Fixture() { unlink(path.c_str()); rmdir(directory.c_str()); }
  bool holds(ReadAhead& reader,FileRange range) const {
    const auto got=reader.get(range);
    return got && got->size()==range.bytes &&
           std::equal(got->begin(),got->end(),content.begin()+std::ptrdiff_t(range.offset));
  }
};

void ranges_and_tensors() {
  const Fixture file((10u<<20)+123);
  const auto& content=file.content;
  const auto opened=test_value(open_regular_file(file.path));
  auto reader=test_value(ReadAhead::create(opened.fd.get(),2));
  // Stands for the file's mapping: only its addresses count, so what comes back was read from the file.
  const std::vector<uint8_t> unread(content.size());
  auto tensors=test_value(TensorReader::open(file.path,unread));
  const auto holds=[&](FileRange range) { return file.holds(reader,range); };
  // Not asked for ahead: read on demand, at any offset, also up to the end of the file.
  test_require(holds({1,7}) && holds({4095,3u<<20}) && holds({content.size()-5,5}),"an on-demand read differs");
  const FileRange large{17,content.size()-17};
  test_require(holds(large),"a multi-piece on-demand read differs");
  test_ok(reader.ahead({large}));
  test_require(holds(large),"a multi-piece background read differs");
  test_require(!reader.get({content.size()-5,6}),"read past the end");
  test_require(!reader.get({content.size()+4096,1}),"read beyond the end");
  // Two sets ahead: both stay readable until a third replaces the older one.
  const std::vector<FileRange> first{{3,100},{5000,4u<<20},{9000,1}}, second{{6u<<20,2u<<20},{8191,2}};
  test_ok(reader.ahead(first));
  test_ok(reader.ahead(second));
  for (const auto& set:{first,second})
    for (const FileRange range:set) test_require(holds(range),"a range read ahead differs");
  for (int round=0;round<6;++round) {
    const std::vector<FileRange> next{{uint64_t(round)*1000+1,1u<<20},{7,9}};
    test_ok(reader.ahead(next));
    for (const FileRange range:next) test_require(holds(range),"a reused buffer differs");
  }
  test_require(!reader.ahead({{content.size(),1}}),"read ahead past the end");
  test_require(holds({0,16}),"unusable after a refused range");

  const std::span<const uint8_t> mapping(unread), held_file(content);
  const auto matches=[&](std::span<const uint8_t> tensor) {
    const auto got=read_tensor(&tensors,tensor);
    return got && got->size()==tensor.size() &&
           std::equal(got->begin(),got->end(),content.begin()+(tensor.data()-mapping.data()));
  };
  const auto one=mapping.subspan(5000,3u<<20), two=mapping.subspan(17,100);
  test_require(matches(two) && matches(one),"a tensor read on demand differs");
  const std::vector<std::span<const uint8_t>> both{one,two};
  test_ok(tensors.ahead(both));
  test_require(matches(one) && matches(two),"a tensor read ahead differs");
  test_require(!read_tensor(&tensors,held_file.first(4)),"a span outside the mapping was read");
  const std::vector<std::span<const uint8_t>> foreign{held_file.first(4)};
  test_require(!tensors.ahead(foreign),"read ahead outside the mapping");
  const auto held=test_value(read_tensor(nullptr,held_file.subspan(3,9)));
  test_require(held.data()==held_file.data()+3 && held.size()==9,"a tensor held in memory was not given back");
}

// What was read ahead outlives the file's bytes; a read the file can no longer serve says why.
void shortened_file() {
  const Fixture file(3u<<20);
  const auto opened=test_value(open_regular_file(file.path));
  auto reader=test_value(ReadAhead::create(opened.fd.get(),2));
  const FileRange kept{100,200000}, older{1u<<20,4096};
  test_ok(reader.ahead({older}));
  test_ok(reader.ahead({kept}));
  test_require(file.holds(reader,older) && file.holds(reader,kept),"two sets");
  // Nothing to read is no set: both earlier ones stay.
  test_ok(reader.ahead({}));
  test_require(!truncate(file.path.c_str(),0),"shorten the file");
  test_require(file.holds(reader,older) && file.holds(reader,kept),"an empty request dropped a set");
  const auto now=reader.get({2u<<20,16});
  test_require(!now && now.error().message.find("ends early")!=std::string::npos,"an on-demand read past the new end");
  test_ok(reader.ahead({{2u<<20,16}}));
  const auto ahead=reader.get({2u<<20,16});
  test_require(!ahead && ahead.error().message.find("ends early")!=std::string::npos,"a background read past the new end");
}

void refused_opens() {
  const Fixture file(16);
  const std::string pipe=file.directory+"/pipe";
  test_require(!mkfifo(pipe.c_str(),0600),"make a pipe");
  alarm(10);
  for (const auto& path:{pipe,file.directory}) {
    const auto opened=open_regular_file(path);
    test_require(!opened && opened.error().message.find("not a regular file")!=std::string::npos,"not a file");
  }
  alarm(0);
  const auto missing=open_regular_file(file.directory+"/none");
  test_require(!missing && missing.error().message.find("No such file")!=std::string::npos,"why it cannot open");
  unlink(pipe.c_str());
}

// A set whose buffer cannot be had is no set: a later get() of its range must not wait for it.
void no_buffer() {
#ifdef __SANITIZE_ADDRESS__
  return;  // the sanitizer maps memory of its own, which the limit below refuses
#endif
  const Fixture file(16);
  test_require(!truncate(file.path.c_str(),off_t(4)<<30),"a sparse file");
  const pid_t child=fork();
  test_require(child>=0,"fork");
  if (!child) {
    alarm(30);
    const rlimit memory{rlim_t(1)<<30,rlim_t(1)<<30};
    setrlimit(RLIMIT_AS,&memory);
    const auto opened=test_value(open_regular_file(file.path));
    auto reader=test_value(ReadAhead::create(opened.fd.get(),2));
    const FileRange large{0,uint64_t(3)<<30};
    _exit(!reader.ahead({large}) && !reader.get(large) ? 0 : 1);
  }
  int status=0;
  test_require(waitpid(child,&status,0)==child && WIFEXITED(status) && !WEXITSTATUS(status),"no buffer");
}

// With no thread to be had, ahead() reads in the caller's.
void no_thread() {
  const Fixture file(1u<<20);
  const pid_t child=fork();
  test_require(child>=0,"fork");
  if (!child) {
    const rlimit one{1,1};
    setrlimit(RLIMIT_NPROC,&one);
    const auto opened=test_value(open_regular_file(file.path));
    auto reader=test_value(ReadAhead::create(opened.fd.get(),2));
    test_ok(reader.ahead({{5,1000},{70000,9}}));
    _exit(file.holds(reader,{5,1000}) && file.holds(reader,{70000,9}) ? 0 : 1);
  }
  int status=0;
  test_require(waitpid(child,&status,0)==child && WIFEXITED(status) && !WEXITSTATUS(status),"no new thread");
}
}

int main() {
  ranges_and_tensors();
  shortened_file();
  refused_opens();
  no_thread();
  no_buffer();
}
