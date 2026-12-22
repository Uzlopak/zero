#include "studio/accuracy.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
namespace {
// Floats in order as integers, -0 and +0 both at zero.
int64_t ordinal(const std::vector<char>& bytes, size_t at) {
  int32_t bits;
  std::memcpy(&bits,bytes.data()+at,4);
  return bits<0 ? int64_t(std::numeric_limits<int32_t>::min())-bits : int64_t(bits);
}
}

StudioAccuracy studio_accuracy(const std::vector<char>& got, const std::vector<char>& cpu, const std::vector<char>& truth) {
  StudioAccuracy out;
  for (size_t at=0;at+4<=std::min({got.size(),cpu.size(),truth.size()});at+=4) {
    const int64_t want=ordinal(truth,at), a=ordinal(got,at), b=ordinal(cpu,at);
    const uint64_t mine=uint64_t(a>want?a-want:want-a), theirs=uint64_t(b>want?b-want:want-b);
    out.max_ulp=std::max(out.max_ulp,mine);
    out.off+=mine!=0;
    out.closer+=mine<theirs;
    out.farther+=mine>theirs;
  }
  return out;
}
}
