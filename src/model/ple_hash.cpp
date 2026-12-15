// The engram's n-gram hash, as llama.cpp's qwen4exp computes it.
#include "model/ple_hash.hpp"

namespace zero {
Status qwen4_ple_rows(const Qwen4Ple& p, std::span<const uint32_t> tokens, size_t first,
                      std::vector<uint32_t>& rows) {
  if (first>tokens.size() || p.multipliers.size()!=p.ngram || p.sizes.size()!=p.offsets.size() ||
      p.ngram<2 || !p.heads_per_gram || p.offsets.size()!=size_t(p.ngram-1)*p.heads_per_gram)
    return failure("Qwen4: invalid engram hash request");
  // A row index is mixed % size + offset, in 32 bits.
  for (size_t h=0;h<p.sizes.size();++h)
    if (!p.sizes[h] || p.sizes[h]>UINT32_MAX || p.offsets[h]>UINT32_MAX-p.sizes[h])
      return failure("Qwen4: unusable engram head range");
  rows.reserve(rows.size()+(tokens.size()-first)*p.heads());
  for (size_t at=first;at<tokens.size();++at) {
    uint64_t mixed=uint64_t(tokens[at])*p.multipliers[0];
    bool cut=false;
    for (uint32_t back=1;back<p.ngram;++back) {
      cut=cut || back>at || tokens[at-back]==p.eos;
      mixed^=uint64_t(cut?p.eos:tokens[at-back])*p.multipliers[back];
      // The (back+1)-gram feeds its own group of heads.
      const size_t group=size_t(back-1)*p.heads_per_gram;
      for (size_t h=group;h<group+p.heads_per_gram;++h) {
        rows.push_back(uint32_t(mixed%p.sizes[h]+p.offsets[h]));
      }
    }
  }
  return {};
}
}
