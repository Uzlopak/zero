// Counter arithmetic is independent of Level Zero and must also work at 64 bits.
#include "ze/batch.hpp"
#include "core/test_support.hpp"
#include <cmath>
using namespace zero;
int main() {
  const auto skipped=ZeBatch::times_from({{0,0},{9,9}},64,1e6);
  test_require(skipped.total_ms==0&&skipped.dispatch_ms==std::vector<double>{0,0}&&
      skipped.dispatch_start_ms==std::vector<double>{0,0},"all-skipped spans have nonzero timings");
  const auto overlap=ZeBatch::times_from({{100,300},{150,400}},64,1e6);
  test_require(overlap.dispatch_ms==std::vector<double>{200,250}&&overlap.dispatch_start_ms==std::vector<double>{0,50}&&
      overlap.total_ms==300,"overlapping independent spans were serialized in the timing calculation");
  const auto wrapped=ZeBatch::times_from({{UINT64_MAX-9,10},{15,25}},64,1e6);
  test_require(wrapped.dispatch_ms==std::vector<double>{20,10}&&wrapped.dispatch_start_ms==std::vector<double>{0,25}&&
      wrapped.total_ms==35,"full-width timestamp wrap was miscalculated");
  const auto invalid=ZeBatch::times_from({{1,(uint64_t(1)<<31)+1},{10,20}},32,1e6);
  test_require(invalid.dispatch_ms==std::vector<double>{0,10}&&invalid.total_ms==10,"span exceeding half the range was counted");
  const auto extreme=ZeBatch::times_from({{0,1},{uint64_t(1)<<63,(uint64_t(1)<<63)+1}},64,1e6);
  test_require(extreme.dispatch_start_ms[0]>=0&&extreme.dispatch_start_ms[1]==0&&std::isfinite(extreme.total_ms)&&
      extreme.total_ms>=extreme.dispatch_start_ms[0],"half-range start offset overflowed signed arithmetic");
  const auto long_span=ZeBatch::times_from({{0,(uint64_t(1)<<63)-1},{1,uint64_t(1)<<63}},64,1e6);
  test_require(long_span.total_ms>0&&std::isfinite(long_span.total_ms),"span end overflowed signed arithmetic");
  const auto empty=ZeBatch::times_from({},64,1e6);
  test_require(empty.dispatch_ms.empty()&&empty.dispatch_start_ms.empty()&&empty.total_ms==0,"empty timings are not empty");
}
