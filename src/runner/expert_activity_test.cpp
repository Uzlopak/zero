#include "runner/expert_activity.hpp"
#include "core/test_support.hpp"
#include <array>

using namespace zero;
int main() {
  test_require(!ExpertActivity::create(2,3,4), "invalid top-k");
  auto activity=test_value(ExpertActivity::create(2,4,2));
  const uint32_t grouped[]{2,1,1,0,99,99,99,99, 0,1,1,2,99,99,99,99};
  test_ok(activity->groups(grouped,8,2));
  // One prompt tail co-scheduled with a decode row. Ignore the floating-point weight words.
  const uint32_t routes[]{1,3,100,101, 2,3,33,44, 2,0,99,98, 3,1,99,98};
  test_ok(activity->routes(routes,8,2,1));
  const auto snapshot=activity->snapshot();
  test_require(snapshot.prefill.rows==3 && snapshot.decode.rows==1, "joint rows assigned to their own phase");
  test_require(snapshot.prefill.counts==std::vector<uint64_t>{2,2,1,1,1,1,2,2}, "group and prefix counts by layer");
  test_require(snapshot.decode.counts==std::vector<uint64_t>{0,0,1,1,0,1,0,1}, "decode experts");
  test_ok(activity->routes(routes,8,2,0));
  const auto next=activity->snapshot();
  test_require(next.decode.rows==3 && next.decode.latest_rows==2 &&
      next.decode.latest==std::vector<uint32_t>{0,1,1,2,1,1,1,1}, "last pass replaces earlier activity");
  test_require(next.prefill.latest_rows==1 && next.prefill.latest==snapshot.prefill.latest,
      "decode leaves last prefill intact");
  test_require(!activity->routes(routes,8,3,0) && !activity->routes(grouped,8,2,0) &&
      !activity->groups(grouped,8,3), "refuse short strides, invalid IDs and incorrect totals");
  test_require(activity->snapshot().decode.counts==next.decode.counts,"invalid measurements are atomic");
  // A cache hit lives in a physical slot. Overflow stays in expert order.
  uint32_t slots[]{2,0,1,0,99, 0,1,0,0,99};
  const uint32_t split[]{0,1,0,0, 1,2,0,0, 0,0,1,2, 1,0,0,0};
  test_ok(activity->streamed(slots,5,split,2));
  const auto mapped=activity->snapshot().prefill;
  test_require(mapped.latest==std::vector<uint32_t>{2,1,1,0,0,1,1,2},"restore logical IDs after slot remap");
  slots[0]=5;
  test_require(!activity->streamed(slots,5,split,2) && !activity->streamed(slots,3,split,2) &&
               !activity->streamed(slots,5,{},2) && activity->snapshot().prefill.counts==mapped.counts,
               "invalid streamed activity cannot publish a partial pass");
}
