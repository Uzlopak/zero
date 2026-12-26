#include "core/test_support.hpp"
#include "timing.hpp"
#include <cmath>
#include <vector>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  test_require(timed_ops().size()==kTimedOps,"a name for every timed instruction");
  // Three threads, two clocks an instruction and 500 for the loop itself; one thread of the wide kernel is slower.
  std::vector<uint32_t> narrow(3*kThreadWords,0), wide(3*kThreadWords,0);
  const uint32_t block=kIterations*kPerIteration*2;
  for (size_t t=0;t<3;++t) { narrow[t*kThreadWords+1]=500+block; wide[t*kThreadWords+1]=500+2*block; }
  wide[2*kThreadWords+1]=500+3*block;
  const auto alone=clocks(narrow,wide,1,1);
  test_require(alone.has_value() && std::abs(*alone-4.0)<1e-9,"the slowest thread of each, by when all the work is done; the loop itself falls out");
  const auto shared=clocks(narrow,wide,1,8);
  test_require(shared.has_value() && std::abs(*shared-.5)<1e-9,"eight threads of an EU share its clocks");
  test_require(!clocks(narrow,wide,kSlots,1) && !clocks(narrow,wide,0,1),"slot 0 is the empty loop, and slots end");
  test_require(!clocks(narrow,wide,1,0),"at least one thread");
  const std::span<const uint32_t> part(narrow);
  test_require(!clocks(part.first(kThreadWords+1),wide,1,1),"whole threads");
  test_require(!clocks(part.first(kThreadWords),wide,1,1),"as many threads of both kernels");
  test_require(!clocks({},{},1,1),"a thread at all");
}
