#include "mtp_window.hpp"
#include "test_support.hpp"
#include <array>

int main() {
  using namespace zero;
  MtpWindow policy;
  const std::array low{0.01,0.01,0.01}, high{0.99,0.99,0.99};
  test_require(!policy.extend(low,7,10),"low-confidence tail should not run");
  test_require(policy.extend(high,7,10),"high-confidence tail should be explored");
  test_require(!policy.extend(high,7,10,1000),"future tail work was priced as already spent");
  test_require(!policy.extend(high,3,10),"cannot extend past requested count");
  test_require(policy.choose(low,10)<=3,"low confidence grew the verifier");
  policy.observe(3,0,100);
  policy.observe(7,0,1000);
  test_require(!policy.extend(high,7,10),"measured expensive tail was ignored");
  policy.reset();
  test_require(policy.extend(high,7,10),"reset retained previous request cost");
  test_require(policy.choose({},10)==0,"empty proposal window");
  for (unsigned i=0;i<100;++i) policy.observe(3,0,1,high);
  test_require(!policy.extend(high,7,10),"confidence ignored observed rejection outcomes");
  MtpWindow two;
  two.observe(2,0,100);
  test_require(two.choose(std::span(high).first(2),10)==2,"two-row cost did not calibrate unmeasured sizes");
}
