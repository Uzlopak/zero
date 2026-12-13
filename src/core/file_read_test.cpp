#include "core/file_read.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <cerrno>
#include <cstring>
#include <limits>
#include <string_view>
#include <system_error>
#include <vector>

namespace {
using namespace zero;

constexpr std::string_view file="0123456789abcdef";
// What the next calls do: a positive step reads at most that many bytes, zero is end of file, a negative one fails
// with that errno.
std::vector<int> steps;
std::vector<off_t> offsets;

ssize_t scripted(int, void* destination, size_t bytes, off_t offset) {
  test_require(offsets.size()<steps.size(),"a read past the script");
  const int step=steps[offsets.size()];
  offsets.push_back(offset);
  if (step<0) { errno=-step; return -1; }
  const size_t count=std::min(size_t(step),bytes);
  std::memcpy(destination,file.data()+offset,count);
  return ssize_t(count);
}

// Reads eight bytes at offset 2 through the script.
Status read(std::vector<int> script, std::vector<uint8_t>& out) {
  steps=std::move(script);
  offsets.clear();
  out.assign(8,0);
  return pread_exact(3,2,out,scripted);
}

void loop() {
  std::vector<uint8_t> out;
  test_ok(read({-EINTR,3,-EINTR,1,8},out));
  test_require(std::string_view(reinterpret_cast<const char*>(out.data()),out.size())=="23456789","short reads are joined");
  test_require(offsets==std::vector<off_t>({2,2,5,5,6}),"a retry repeats its offset, a short read advances it");
  const auto ended=read({3,0},out);
  test_require(!ended && ended.error().code==ErrorCode::io && ended.error().message=="unexpected EOF at 5","early end of file");
  const auto failed=read({3,-EIO},out);
  test_require(!failed && failed.error().code==ErrorCode::io && offsets.size()==2 &&
      failed.error().message=="pread failed at 5: "+std::generic_category().message(EIO),"another error is not retried");
}

void ranges() {
  std::vector<uint8_t> out(8);
  steps.clear();
  offsets.clear();
  const auto limit=uint64_t(std::numeric_limits<off_t>::max());
  test_require(!pread_exact(-1,0,out,scripted),"a closed descriptor");
  test_require(!pread_exact(3,limit+1,{},scripted),"an offset past off_t");
  test_require(!pread_exact(3,limit-7,out,scripted),"a range that ends past off_t");
  test_ok(pread_exact(3,limit,{},scripted));
  test_require(offsets.empty(),"nothing was read");
}
}

int main() {
  loop();
  ranges();
}
