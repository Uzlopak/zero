#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <iostream>
#include <limits>
#include <vector>

int main() {
  using namespace zero;
  std::vector<float> input;
  for (int i=-32768;i<=32768;++i) input.push_back(float(i)/2048.f);
  for (int exponent=-149;exponent<=127;++exponent) {
    const float value=std::ldexp(1.f,exponent);
    for (const float v:{value,std::nextafter(value,0.f),std::nextafter(value,INFINITY)}) {
      input.push_back(v);input.push_back(-v);
    }
  }
  for (const float v:{0.0625f,std::nextafter(0.0625f,0.f),std::nextafter(0.0625f,1.f)}) {
    input.push_back(v);input.push_back(-v);
  }
  input.insert(input.end(),{0.f,-0.f,INFINITY,-INFINITY,std::numeric_limits<float>::quiet_NaN()});
  auto ctx=test_value(VkDeviceContext::create(false));
  auto x=test_value(kernel_upload<float>(ctx,input));
  constexpr size_t guard=16;
  auto y=test_value(kernel_upload<float>(ctx,std::vector<float>(input.size()+guard,1234.f)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("M1 tanh numerical screen","xmx_decode_nonlinear",
      {1,uint32_t(input.size()),1,1,0,true,16},{uint32_t((input.size()+127)/128),1,1},
      {{0,x},{1,y,true}}));
  test_ok(batch.prepare());test_ok(batch.run());
  double max_error=0;
  for (size_t i=0;i<input.size();++i) {
    const float actual=y.data<float>()[i];
    if (std::isnan(input[i])) {test_require(std::isnan(actual),"tanh lost NaN");continue;}
    const double expected=std::tanh(double(input[i]));
    const double error=std::abs(double(actual)-expected);
    max_error=std::max(max_error,error);
    test_require(std::isfinite(actual) && error<=2e-7,"tanh exceeds its independent 2e-7 absolute bound");
    if (input[i]==0.f)
      test_require(std::bit_cast<uint32_t>(actual)==std::bit_cast<uint32_t>(input[i]),"tanh lost signed zero");
  }
  for (size_t i=input.size();i<input.size()+guard;++i)
    test_require(y.data<float>()[i]==1234.f,"tanh probe overwrote its guard");
  test_ok(ctx.validation_status());
  std::cout<<"tanh_values="<<input.size()<<" max_abs="<<max_error<<'\n';
}
