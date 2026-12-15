#include "serve/draft_budget.hpp"
#include <algorithm>

namespace zero::serve {
std::vector<uint32_t> share_drafts(uint32_t rows,std::span<const uint32_t> ceilings,uint64_t round) {
  std::vector<uint32_t> out(ceilings.size());
  if(ceilings.empty()||rows<=ceilings.size())return out;
  size_t remaining=rows-ceilings.size();
  while(remaining) {
    bool progress=false;
    for(size_t i=0;i<out.size()&&remaining;++i) {
      const auto slot=(i+round%out.size())%out.size();
      if(out[slot]<ceilings[slot]){++out[slot];--remaining;progress=true;}
    }
    if(!progress)break;
  }
  return out;
}
uint32_t draft_budget(uint32_t rows,uint32_t ready,uint64_t turn,uint32_t configured) {
  if (!rows)return configured;
  if (!ready||ready>rows)return 0;
  const uint32_t rank=uint32_t((turn%ready+(turn/ready)%ready)%ready);
  const uint32_t share=rows/ready-1+(rank<rows%ready);
  return std::min(configured,share);
}
}
