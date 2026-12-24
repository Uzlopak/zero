#include "qwen-image/schedule.hpp"
#include "core/test_support.hpp"
#include <array>

using namespace zero;
using namespace zero::qwen_image;

int main() {
  const auto turbo=turbo_sigmas();
  test_require(turbo.size()==9 && turbo.front()==1.0f && turbo.back()==0.0f,"Turbo has 8 steps");
  const auto shifted=test_value(shifted_sigmas(20,4096));
  test_require(shifted.size()==21 && shifted.front()==1.0f && shifted.back()==0.0f,"schedule ends");
  test_require(test_fp32_close(shifted[19],0.02f),"the last evaluation is at the terminal sigma");
  for (size_t i=1;i<shifted.size();++i) test_require(shifted[i]<shifted[i-1],"sigmas fall");
  test_require(!shifted_sigmas(0,4096) && !shifted_sigmas(8,0),"empty schedules are rejected");
  std::array<float,2> latent{1,2};
  const std::array<float,2> velocity{4,-8};
  test_ok(euler_step(latent,velocity,1.0f,0.75f));
  test_require(latent[0]==0.0f && latent[1]==4.0f,"Euler step");
  test_require(!euler_step(latent,std::span(velocity).first(1),1.0f,0.5f),"size mismatch is rejected");
}
