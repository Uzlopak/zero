#include "reference/dflash2/conv.hpp"
#include "core/test_support.hpp"

namespace zero {
namespace {
// hidden 4 in two groups of 2, kernel 2, three rows. Every value is chosen so a swapped side, tap or group
// changes the result.
void hand_computed() {
  const std::vector<float> x{1,2,3,4,  5,6,7,8,  9,10,11,12};
  std::vector<float> base(2*2*4);
  for (size_t i=0;i<base.size();++i) base[i]=0.5f*float(i);
  std::vector<float> dynamic(3*8);
  for (size_t i=0;i<dynamic.size();++i) dynamic[i]=0.25f*float(i%7)-0.5f;
  for (uint32_t side=0;side<2;++side) {
    const auto out=test_value(dflash2_conv(x,dynamic,base,3,4,2,2,side));
    test_require(out.size()==12,"output size");
    for (uint32_t t=0;t<3;++t) for (uint32_t c=0;c<4;++c) {
      float expected=0;
      for (uint32_t k=0;k<2 && k<=t;++k)
        expected+=(base[(side*2+k)*4+c]+dynamic[t*8+side*4+k*2+c/2])*x[(t-k)*4+c];
      test_require(out[t*4+c]==expected,"side "+std::to_string(side)+" row "+std::to_string(t)+" channel "+
                   std::to_string(c));
    }
  }
}
// The first row has no predecessor: only tap 0 contributes.
void first_row() {
  const std::vector<float> x{2,3};
  const std::vector<float> base{1,1, 100,100, 0,0, 0,0};
  const std::vector<float> dynamic(4,0.f);
  const auto out=test_value(dflash2_conv(x,dynamic,base,1,2,2,2,0));
  test_require(out[0]==2 && out[1]==3,"the tap before the block reads zeros");
}
void rejects() {
  const std::vector<float> x(8,1.f), base(16,1.f), dynamic(16,1.f);
  test_require(!dflash2_conv(x,dynamic,base,2,4,2,3,0),"hidden not a multiple of the group");
  test_require(!dflash2_conv(x,dynamic,base,2,4,2,2,2),"side past 1");
  test_require(!dflash2_conv(x,dynamic,base,3,4,2,2,0),"x too short");
  test_require(!dflash2_conv(x,std::span<const float>(dynamic).first(8),base,2,4,2,2,0),"dynamic too short");
  test_require(!dflash2_conv(x,dynamic,std::span<const float>(base).first(8),2,4,2,2,0),"base too short");
  test_require(!dflash2_conv(x,dynamic,base,2,4,0,2,0),"kernel 0");
}
}
}
int main() {
  zero::hand_computed();
  zero::first_row();
  zero::rejects();
}
