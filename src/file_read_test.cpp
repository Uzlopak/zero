#include "file_read.hpp"
#include "staging_read.hpp"
#include "gguf.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <sstream>
#include <sys/mman.h>
#include <unistd.h>

namespace {
int interruptions=0;
bool fail=false;
ssize_t partial(int,void* output,size_t size,off_t offset) {
  if (interruptions) { --interruptions; errno=EINTR; return -1; }
  if (fail) { errno=EIO; return -1; }
  if (offset>=19) return 0;
  const auto count=std::min({size,size_t(3),size_t(19-offset)});
  for (size_t i=0;i<count;++i) static_cast<uint8_t*>(output)[i]=uint8_t(size_t(offset)+i);
  return ssize_t(count);
}
}
int main() {
  using namespace zero;
  for (const size_t length : {0u, 8192u, 16385u}) {
    std::string bytes(length,'x');
    if (length) bytes[length/2]='\0';
    std::istringstream input(bytes);
    test_require(test_value(read_text(input,"fixture"))==bytes,"text read changed the file contents");
  }
  std::istringstream broken;
  broken.setstate(std::ios::badbit);
  const auto error=read_text(broken,"fixture");
  test_require(!error && error.error().code==ErrorCode::io,"failed text read returned data");
  std::array<uint8_t,19> out{};
  interruptions=2; test_ok(pread_exact(7,0,out,partial));
  for (size_t i=0;i<out.size();++i) test_require(out[i]==i,"partial pread/EINTR changed bytes");
  test_require(!pread_exact(7,1,out,partial),"short file read accepted");
  fail=true; test_require(!pread_exact(7,0,out,partial),"pread IO error ignored");
  test_require(!pread_exact(-1,0,out) && !pread_exact(7,UINT64_MAX,out),"invalid read bounds accepted");

  // Keep the cache-eviction fixture on the repository/build filesystem:
  // /tmp may be tmpfs, where file pages are the backing store itself.
  char path[]="zero-pread-XXXXXX";
  const int fd=mkstemp(path); test_require(fd>=0,"read fixture open failed");
  std::vector<uint8_t> bytes(131109);
  for (size_t i=0;i<bytes.size();++i) bytes[i]=uint8_t(i*73+i/7);
  std::fill_n(bytes.begin(),24,0); std::memcpy(bytes.data(),"GGUF\3\0\0\0",8);
  test_require(write(fd,bytes.data(),bytes.size())==ssize_t(bytes.size()),"read fixture write failed");
  test_require(fdatasync(fd)==0,"read fixture sync failed");
  auto file=test_value(GgufFile::open(path)); test_require(unlink(path)==0,"read fixture unlink failed");
  // Parsing the tiny fixture can fault-around its whole payload. Emulate the
  // untouched quantized ranges used by production pread, without live source PTEs.
  test_require(madvise(const_cast<uint8_t*>(file.data()),file.mapped_length(),MADV_DONTNEED)==0,"fixture PTE reset failed");
  std::vector<uint8_t> read(bytes.size()+64,0xa5);
  auto worker=test_value(StagingRead::create());
  test_ok(worker->start(file,13,std::span(read).first(bytes.size()-13))); test_ok(worker->wait());
  test_require(std::equal(bytes.begin()+13,bytes.end(),read.begin()),"async pread changed bytes");
  const auto guard=std::span(read).subspan(bytes.size()-13);
  test_require(std::ranges::all_of(guard,[](auto v){return v==0xa5;}),"pread guard overwritten");
  // Use a full aligned window for the residency assertion. Border pages of an
  // unaligned window may belong to a larger folio retained by the kernel.
  test_ok(file.read_into(0,std::span(read).first(bytes.size())));
  const auto system_page=sysconf(_SC_PAGESIZE);
  test_require(system_page>0,"fixture page size unavailable");
  const auto page=size_t(system_page);
  std::vector<unsigned char> resident(file.mapped_length()/page);
  test_require(mincore(const_cast<uint8_t*>(file.data()),file.mapped_length(),resident.data())==0,"read cache query failed");
  for (size_t i=1;i<bytes.size()/page;++i)
    test_require(!(resident[i]&1u),"consumed pread pages stayed in the clean file cache");
  test_require(!file.read_into(file.mapped_size(),out),"read beyond file accepted");
  test_require(ftruncate(fd,0)==0,"fixture truncate failed");
  test_ok(worker->start(file,0,out));
  const auto truncated=worker->wait();
  test_require(!truncated && truncated.error().code==ErrorCode::io,"async EOF did not propagate");
  test_require(close(fd)==0,"read fixture close failed");
}
