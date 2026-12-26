#include "core/test_support.hpp"
#include "pow.hpp"
#include <cfloat>
#include <cmath>
#include <string_view>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const auto names=pow_classes();
  test_require(names.size()==kPowClasses,"a name for every class of inputs");
  for (size_t c=0;c<kPowClasses;++c)
    for (uint64_t i=0;i<200000;++i) {
      const auto [x,y]=pow_pair(c,i);
      const std::string_view name=names[c];
      const double exact=std::pow(double(x),double(y));
      test_require(std::isnormal(x) && x>0 && std::isfinite(y),"a positive normal base");
      // Results inside the float range, so that every error is one of precision and none of an end of the range.
      test_require(exact>=double(FLT_MIN) && exact<=double(FLT_MAX),std::string(name)+": a normal result");
      test_require(c!=kPowTen || y==10,"y = 10");
      test_require(c!=kPowNearOne || std::abs(x-1)<=0x1p-8f,"x near 1");
    }
  const auto first=pow_pair(0,7), again=pow_pair(0,7), next=pow_pair(0,8);
  test_require(first==again && first!=next,"the same pairs in every run");

  PowTally one, two;
  one.add(2,2,4.f,4.0);
  two.add(2,3,8.5f,8.0);
  two.add(2,4,15.f,16.0);
  one.merge(two);
  test_require(one.ulps.count==3 && one.ulps.rounded==1 && one.ulps.over_one==2,"counted in ulps");
  test_require(one.relative==0.0625 && one.x==2 && one.y==3,"the largest deviation from the value, and where");
}
