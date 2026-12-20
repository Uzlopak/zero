#pragma once
#include "core/status.hpp"
#include <algorithm>
#include <cstdint>
#include <functional>
#include <span>

namespace zero {
// Compare complete four-key blocks. The unfinished causal tail can change the
// segment partition even when both queries selected exactly the same blocks.
struct PrefillOverlap {
  uint64_t pairs=0,common=0,same=0,in_chunk=0,tiles=0,changed=0;
  [[nodiscard]] Status add(uint32_t position,uint32_t rows,uint32_t blocks,std::span<const uint32_t> cells) {
    const uint64_t stride=4ull*(blocks+1ull);
    if (!blocks || !rows || stride>UINT32_MAX || cells.size()!=stride*rows || uint64_t(position)+rows>UINT32_MAX)
      return failure("invalid QSA capture shape");
    const auto partition=[](uint32_t count) { return ((count-1)/64)/32+1; };
    for (uint32_t t=1;t<rows;t+=2) {
      if ((position+t)/4<=blocks) continue;
      const auto a=cells.subspan((t-1)*stride,stride),b=cells.subspan(t*stride,stride);
      const auto valid=[&](std::span<const uint32_t> row,uint32_t pos) {
        if (row[0]!=4*blocks+(pos+1)%4 || row[row[0]]>pos) return false;
        const auto keys=row.subspan(1,row[0]);
        if (std::ranges::adjacent_find(keys,std::greater_equal<>())!=keys.end()) return false;
        for (uint32_t i=0;i<4*blocks;i+=4)
          if (keys[i]%4 || keys[i+3]!=keys[i]+3) return false;
        for (uint32_t i=4*blocks;i<keys.size();++i)
          if (keys[i]!=pos+1-row[0]+i) return false;
        return true;
      };
      if (!valid(a,position+t-1) || !valid(b,position+t)) return failure("invalid QSA selection");
      ++pairs;
      changed+=partition(a[0])!=partition(b[0]);
      uint32_t j=0,matched=0;
      for (uint32_t i=0;i<blocks;++i) {
        const auto key=a[1+4*i];
        while (j<blocks && b[1+4*j]<key) ++j;
        if (j<blocks && b[1+4*j]==key) {
          ++common;
          same+=i==j;
          in_chunk+=i/16==j/16;
          matched+=i==j;
        }
        if (i%16==15) {
          tiles+=matched==16;
          matched=0;
        }
      }
    }
    return {};
  }
};
}
