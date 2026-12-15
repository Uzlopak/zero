#include "serve/draft_budget.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>

using namespace zero;
using namespace zero::serve;
int main() {
  test_require(share_drafts(8,std::array<uint32_t,2>{7,7},0)==std::vector<uint32_t>{3,3},"two complete verifier windows");
  test_require(share_drafts(8,std::array<uint32_t,3>{7,7,7},1)==std::vector<uint32_t>{1,2,2},"rotated remainder in a joint batch");
  test_require(share_drafts(8,std::array<uint32_t,2>{0,7},0)==std::vector<uint32_t>{0,6},"unused draft capacity goes to a willing peer");
  for(uint32_t i=0;i<8;++i) {
    test_require(draft_budget(8,1,i,7)==7,"one ready sequence uses seven drafts");
    test_require(draft_budget(8,2,i,7)==3,"two sequences use three drafts each");
    test_require(draft_budget(8,4,i,7)==1,"four sequences use one draft each");
    test_require(draft_budget(8,8,i,7)==0,"mandatory rows consume the whole budget");
    test_require(draft_budget(0,8,i,7)==7,"disabled policy preserves the configured limit");
    test_require(draft_budget(8,1,i,3)==3,"respect the MTP/CLI maximum");
  }
  const std::array<uint32_t,9> three{2,2,1,2,1,2,1,2,2};
  for(size_t i=0;i<three.size();++i)test_require(draft_budget(8,3,i,7)==three[i],"rotate the remainder fairly");
  for(uint32_t count=1;count<=8;++count) {
    std::array<uint32_t,8> totals{};
    for(uint32_t round=0;round<count;++round) {
      uint32_t rows=count;
      for(uint32_t slot=0;slot<count;++slot) {
        const auto cap=draft_budget(8,count,uint64_t(round)*count+slot,7);
        rows+=cap;totals[slot]+=cap;
      }
      test_require(rows==8,"mandatory tokens plus drafts must fit each virtual round");
    }
    for(uint32_t slot=0;slot<count;++slot)test_require(totals[slot]==8-count,"equal long-run shares at equal readiness");
  }
  test_require(draft_budget(8,0,0,7)==0&&draft_budget(8,9,0,7)==0,"invalid/oversubscribed readiness never adds drafts");
  test_require(draft_budget(8,3,std::numeric_limits<uint64_t>::max(),7)<=2,"ordinal arithmetic must not overflow");
}
