#include "core/grammar.hpp"

namespace zero {
// The GPU follows word offsets directly. Check every branch, including
// unreachable instructions and the global list of token exclusions.
bool ByteGrammar::valid_stack(uint32_t vocab) const {
  if (!stack() || words.size()>4194304 || words[3]<4 || words[3]>=words.size()) return false;
  const size_t end=words[3];
  const auto ranges=[&](size_t at,size_t count) {
    for (size_t i=0;i<count;++i,at+=2)
      if (words[at]>words[at+1] || words[at+1]>=vocab) return false;
    return true;
  };
  if (end+1+2*size_t(words[end])!=words.size() || !ranges(end+1,words[end])) return false;
  std::vector<bool> start(end);
  start[0]=true;
  for (size_t pc=4;pc<end;) {
    start[pc]=true;
    if (words[pc]==1 || words[pc]==2) pc+=3;
    else if (words[pc]==3) pc+=258;
    else if (words[pc]==4) {
      if (end-pc<4 || words[pc+2]>1 || !words[pc+3]) return false;
      const size_t n=words[pc+3];
      if (n>(end-pc-4)/2 || !ranges(pc+4,n)) return false;
      pc+=4+2*n;
    } else return false;
    if (pc>end) return false;
  }
  const auto target=[&](uint32_t pc){return pc<end && start[pc];};
  if (!target(words[1])) return false;
  for (size_t pc=4;pc<end;) {
    const auto op=words[pc];
    if (!(op==3 && words[pc+1]==UINT32_MAX) && !target(words[pc+1])) return false;
    if (op==3) {
      for (size_t i=0;i<256;++i) if (!target(words[pc+2+i])) return false;
      pc+=258;
    } else if (op==4) pc+=4+2*size_t(words[pc+3]);
    else {
      if (!target(words[pc+2])) return false;
      pc+=3;
    }
  }
  return true;
}
}
