#include "core/penalties.hpp"
#include "core/test_support.hpp"
#include <limits>

using namespace zero;
int main() {
  test_require(!PenaltyParams{}.enabled(),"neutral by default");
  test_require(!test_value(PenaltyParams::create(0.5,0,1,-1)).enabled(),"zero window disables all");
  test_require(test_value(PenaltyParams::create(0.5,-1,0,0)).enabled(),"reward repeated tokens");
  test_require(test_value(PenaltyParams::create(1,INT32_MAX,-2,2)).enabled(),"inclusive limits");
  test_require(bool(PenaltyParams::create(double(std::numeric_limits<float>::min()),64,0,0)),"smallest multiplier");
  for (double r:{0.,-1.,1e-80,1e-39,1e99,double(INFINITY),double(NAN)})
    test_require(!PenaltyParams::create(r,64,0,0),"invalid repeat multiplier");
  for (double n:{-2.,1.1,2147483648.,double(NAN)})
    test_require(!PenaltyParams::create(1,n,0,0),"invalid window");
  for (double p:{-2.1,2.1,double(NAN),double(INFINITY)})
    test_require(!PenaltyParams::create(1,0,p,0)&&!PenaltyParams::create(1,0,0,p),"invalid additive term");
  PenaltyFlags flags;
  PenaltyParams params;
  test_ok(flags.set(params,"--repeat-last-n","-1"));
  test_require(!flags.set(params,"--repeat-last-n","0")&&params.repeat_last_n==-1,"duplicate window");
  test_require(!flags.set(params,"--frequency-penalty","1z"),"trailing junk");
  test_require(!flags.set(params,"--unknown","1"),"unknown option");
}
