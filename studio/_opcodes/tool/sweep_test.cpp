#include "core/test_support.hpp"
#include "sweep.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <limits>
#include <string>

int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const float inf=std::numeric_limits<float>::infinity(), nan=std::numeric_limits<float>::quiet_NaN();
  test_require(ulp_error(1.f,1.0)==0 && ulp_error(std::nextafter(1.f,2.f),1.0)==1,"one step is one ulp");
  test_require(ulp_error(1.f,1.0+std::ldexp(1.0,-24))==0.5,"half a step");
  test_require(ulp_error(nan,nan)==0 && ulp_error(inf,1e39)==0 && ulp_error(0.f,std::ldexp(1.0,-149))==1,"ends of the range");
  test_require(std::isinf(ulp_error(nan,1.0)) && std::isinf(ulp_error(1.f,nan)) && std::isinf(ulp_error(inf,1.0)),"wrong kind");

  Tally one, two;
  one.add(2,0,1.f,1.0);
  two.add(3,0,std::nextafter(std::nextafter(1.f,2.f),2.f),1.0);
  two.add(4,0,nan,1.0);
  one.merge(two);
  test_require(one.count==3 && one.rounded==1 && one.over_one==1 && one.wrong==1 && one.worst==2,"counts");
  test_require(one.worst_x==std::bit_cast<uint32_t>(3.f) && one.wrong_x==std::bit_cast<uint32_t>(4.f),"examples");
  test_require(one.worst_got==std::bit_cast<uint32_t>(std::nextafter(std::nextafter(1.f,2.f),2.f)),"what came out there");
  test_require(one.off==std::ldexp(1.0,-22) && one.off_x==std::bit_cast<uint32_t>(3.f),"the largest difference itself");

  const auto all=columns();
  const auto named=[&](const std::string& name) -> const Column& {
    const auto it=std::find_if(all.begin(),all.end(),[&](const Column& c) { return name==c.name; });
    test_require(it!=all.end(),"no column "+name);
    return *it;
  };
  test_require(all.size()==11 && named("x/y").exact(1,4)==.25 && named("exp").exact(3,0)==8,"columns");
  test_require(kind_name(named("sin"),kind_of(named("sin"),50,0,0))==std::string("|x|<=2^16"),"periodic kinds");
  test_require(kind_name(named("sin"),kind_of(named("sin"),100000,0,0))==std::string("|x|<=2^17"),"just past them");
  test_require(kind_name(named("log"),kind_of(named("log"),-2,0,nan))==std::string("negative"),"no real result");
  test_require(kind_name(named("x/y"),kind_of(named("x/y"),1,0,inf))==std::string("zero/inf/nan"),"a special divisor");
  test_require(kind_name(named("sqt"),kind_of(named("sqt"),3,0,1.7))==std::string("moderate"),"an ordinary size");
  test_require(kind_name(named("sqt"),kind_of(named("sqt"),1e30f,0,1e15))==std::string("extreme"),"a huge one");
  test_require(kind_name(named("x/y"),kind_of(named("x/y"),1,1e-30f,1e30))==std::string("extreme"),"a tiny divisor");

  // Eight inputs, x = 4 and y = 2 in every lane, and a kernel that answers correctly rounded.
  std::vector<float> x(8,4.f), y(8,2.f), out(8*kSweepSlots,0.f);
  for (const auto& column:all)
    for (size_t n=0;n<8;++n) out[column.slot*8+n]=float(column.exact(4,2));
  out[kFlagSlot*8]=std::bit_cast<float>(1u);
  out[kRawInvmSlot*8]=.5f;
  Score score;
  score.add(x,y,out,0,8);
  for (size_t c=0;c<all.size();++c) {
    Tally sum;
    for (const auto& tally:score.tallies[c]) sum.merge(tally);
    test_require(sum.count==8 && sum.rounded==(all[c].slot==kRawInvmSlot?7u:8u),std::string(all[c].name)+": read from its slot");
  }
  test_require(score.flags==1 && score.flags_y_over_x==1,"the flag and what was written under it");

  // The variant `codes`: math functions 0 and 8, spliced in where sqt and rsqt were.
  const auto codes=code_columns();
  test_require(codes.size()==3 && codes[0].slot==2 && codes[1].slot==3 && codes[1].twin==4 && codes[2].slot==4,"code columns");
  // Function 0 takes the root of |x| as if the exponent were odd: of twice x for an even one. Function 8 is 1/x but for 0.
  test_require(codes[0].exact(2,0)==std::sqrt(2.0) && codes[0].exact(.5,0)==std::sqrt(.5),"an odd exponent: the root");
  test_require(codes[0].exact(4,0)==std::sqrt(8.0) && codes[0].exact(1,0)==std::sqrt(2.0),"an even one: of twice x");
  test_require(codes[0].exact(-4,0)==std::sqrt(8.0) && codes[0].exact(-8,0)==std::sqrt(8.0),"the sign does not count");
  test_require(codes[0].exact(-0.0,0)==0 && !std::signbit(codes[0].exact(-0.0,0)) && std::isnan(codes[0].exact(nan,0)),"ends");
  test_require(codes[0].exact(inf,0)==std::ldexp(std::sqrt(2.0),64),"infinity is read as 2^128");
  test_require(codes[1].exact(4,0)==.25 && codes[1].exact(0,0)==0 && std::signbit(codes[1].exact(-0.0,0)),"1/0 is 0");
  std::vector<float> answers(8*kSweepSlots,0.f);
  for (size_t n=0;n<8;++n) { answers[2*8+n]=float(codes[0].exact(4,2)); answers[3*8+n]=.25f; answers[4*8+n]=.25f; }
  answers[3*8+5]=std::nextafter(.25f,1.f);
  Score against(codes);
  against.add(x,y,answers,0,8);
  Tally eight;
  for (const auto& tally:against.tallies[1]) eight.merge(tally);
  test_require(eight.count==8 && eight.rounded==7 && eight.differs==1,"one lane unlike math.inv");
}
