#include "qwen-image/noise.hpp"
#include "core/test_support.hpp"
#include <vector>

using namespace zero;
using namespace zero::qwen_image;

int main() {
  // Random123's known answer for Philox 4x32-10 with a zero counter and key is 6627e8d5 e169c58d ...
  const float u=static_cast<float>(0x6627e8d5u)*2.3283064e-10f+2.3283064e-10f/2;
  const float v=static_cast<float>(0xe169c58du)*(2.3283064e-10f*6.2831855f)+2.3283064e-10f*6.2831855f/2;
  std::vector<float> noise(20000);
  philox_normal(0,noise);
  test_require(noise[0]==std::sqrt(-2.0f*std::log(u))*std::sin(v),"Philox known answer");
  float mean=0, variance=0;
  for (const float x:noise) { mean+=x; variance+=x*x; }
  mean/=static_cast<float>(noise.size());
  variance/=static_cast<float>(noise.size());
  test_require(std::abs(mean)<0.03f && std::abs(variance-1)<0.05f,"standard normal");
  std::vector<float> other(4);
  philox_normal(1,other);
  test_require(other[0]!=noise[0],"the seed changes the noise");
}
