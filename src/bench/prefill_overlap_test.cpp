#include "bench/prefill_overlap.hpp"
#include "core/test_support.hpp"
#include <numeric>
#include <vector>

int main() {
  using namespace zero;
  constexpr uint32_t blocks=512, stride=2052;
  std::vector<uint32_t> cells(2*stride);
  const auto fill=[&](uint32_t row,uint32_t first,uint32_t count) {
    cells[row*stride]=count;
    std::iota(cells.begin()+row*stride+1,cells.begin()+row*stride+1+count,first);
  };
  fill(0,0,2048);
  fill(1,0,2048);
  cells[stride]=2049;
  cells[stride+2049]=2052;
  PrefillOverlap same;
  test_ok(same.add(2051,2,blocks,cells));
  test_require(same.pairs==1 && same.common==512 && same.same==512 && same.in_chunk==512 &&
               same.tiles==32 && same.changed==1,"same selection with a different segment partition");
  fill(1,4,2048);
  cells[stride]=2049;
  PrefillOverlap shifted;
  test_ok(shifted.add(2051,2,blocks,cells));
  test_require(shifted.common==511 && !shifted.same && shifted.in_chunk==480 && !shifted.tiles,
               "a shared block can move to another slot or tile");
  PrefillOverlap crossing;
  test_ok(crossing.add(2050,2,blocks,cells));
  test_require(!crossing.pairs,"exclude dense rows on sparse dispatches");
  cells[2]=cells[1];
  test_require(!crossing.add(2051,2,blocks,cells),"reject out-of-order cells");
  fill(0,0,2048);
  cells[0]=stride;
  test_require(!crossing.add(2051,2,blocks,cells),"reject impossible counts");
  cells.pop_back();
  test_require(!crossing.add(2051,2,blocks,cells),"reject truncated capture");
}
