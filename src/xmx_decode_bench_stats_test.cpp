#include "xmx_decode_bench_stats.hpp"
#include "test_support.hpp"
#include <array>
#include <limits>
int main() {
  using namespace zero;
  const std::array pairs{XmxBenchPair{30,15,40,25},XmxBenchPair{10,5,20,15},XmxBenchPair{20,10,30,20}};
  const auto s=test_value(summarize_xmx_bench(pairs));
  test_require(s.baseline_gpu==20 && s.candidate_gpu==10 && s.ratio==0.5 && s.q1==0.5 && s.q3==0.5,
      "paired GPU summary must retain units and candidate/control direction");
  test_require(s.baseline_wall==30 && s.candidate_wall==20,"host completion is a separate timing scope");
  test_require(!summarize_xmx_bench({}),"empty timing cannot establish a result");
  auto bad=pairs;
  bad[1].baseline_gpu=0;
  test_require(!summarize_xmx_bench(bad),"nonpositive GPU samples invalidate a pair");
  bad=pairs;
  bad[2].candidate_wall=std::numeric_limits<double>::quiet_NaN();
  test_require(!summarize_xmx_bench(bad),"invalid wall samples must not be silently dropped");
}
