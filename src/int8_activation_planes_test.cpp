#include "int8_activation_planes.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>

int main() {
  using namespace zero;
  std::vector<float> input(32);
  const std::array<float,8> ties{127,-127,0.5f,-0.5f,1.5f,-1.5f,126.5f,-126.5f};
  std::ranges::copy(ties,input.begin());
  const auto rounded=test_value(split_int8_activations(input,1));
  const std::array<int8_t,8> expected{127,-127,0,0,2,-2,126,-126};
  test_require(rounded.exponent.size()==1 && rounded.exponent[0]==0 && rounded.values.size()==32,
      "INT8 group scale or extent changed");
  for (size_t i=0;i<expected.size();++i) test_require(rounded.values[i]==expected[i],"rounding is not nearest-even");
  input.resize(64);
  for (uint32_t i=0;i<64;++i) input[i]=float(int((i*7)%41)-20)/127.f;
  for (uint32_t count=1;count<=4;++count) {
    const auto split=test_value(split_int8_activations(input,count));
    test_require(split.exponent.size()==2 && split.values.size()==64*count,"plane extent mismatch");
    for (uint32_t i=0;i<64;++i) {
      double reconstructed=0;
      for (uint32_t p=0;p<count;++p) {
        const auto q=split.values[((i/32)*count+p)*32+i%32];
        test_require(q>=-127,"INT8 plane uses an unsupported magnitude");
        reconstructed+=std::ldexp(double(q),split.exponent[i/32]-7*int(p));
      }
      const auto bound=std::ldexp(0.5,split.exponent[i/32]-7*int(count-1));
      test_require(std::abs(reconstructed-input[i])<=bound,"activation error exceeds plane bound");
      if (count==4) test_require(reconstructed==double(input[i]),"four planes lost a normal fixture's FP32 bits");
    }
  }
  std::fill(input.begin(),input.end(),0.f);
  test_require(test_value(split_int8_activations(input,3)).values==std::vector<int8_t>(192,0),"zero block is not zero");
  test_require(!split_int8_activations(input,0) && !split_int8_activations(input,5) &&
      !split_int8_activations(std::span(input).first(31),3) && !split_int8_activations({},3),"invalid shape accepted");
  for (float bad:{std::numeric_limits<float>::quiet_NaN(),std::numeric_limits<float>::infinity()}) {
    input[0]=bad;
    test_require(!split_int8_activations(input,3),"nonfinite activation accepted");
  }
}
