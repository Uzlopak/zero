#include "qwen4/reference/qwen4_ops.hpp"
#include "core/test_support.hpp"
#include <cmath>
#include <vector>

namespace {
using namespace zero;
bool near(float a, float b) { return std::abs(a-b)<1e-5f; }
float sigmoid(float x) { return 1/(1+std::exp(-x)); }
}
int main() {
  std::vector<float> x{3,4, 30,40}, w{1,1, 2,1};
  test_ok(qwen4_stream_norm(x,w,2,0));
  const float rms=std::sqrt(12.5f);
  test_require(near(x[0],3/rms) && near(x[2],2*3/rms) && near(x[3],4/rms),"streams must be normed separately");
  std::vector<float> mixed(2);
  test_ok(qwen4_hc_mix(std::vector<float>{1,2, 3,4},std::vector<float>{0,0, 0,100},mixed));
  test_require(near(mixed[0],(1*.5f+3*.5f)/2) && near(mixed[1],(2*.5f+4)/2),"hyper-connection mix");
  std::vector<float> residual{1,1, 1,1};
  test_ok(qwen4_hc_combine(residual,std::vector<float>{2,3},std::vector<float>{0,100}));
  test_require(near(residual[0],3) && near(residual[1],4) && near(residual[2],5) && near(residual[3],7),"combine");
  const auto routes=test_value(qwen4_route(std::vector<float>{0,std::log(3.f),std::log(6.f),-9},2));
  test_require(routes.size()==2 && routes[0].expert==2 && routes[1].expert==1 && near(routes[0].weight,2.f/3) &&
      near(routes[1].weight,1.f/3),"routing must renormalize the kept experts");
  test_require(!qwen4_route(std::vector<float>{1},2),"accepted more experts than exist");
  // Stream dots 8 and -2 over width 4: s = 4 and -1, signed roots 2 and -1.
  std::vector<float> both(8);
  test_ok(qwen4_ple_gate(std::vector<float>{2,2,2,2, 1,1,0,0},std::vector<float>{1,1,1,1, -1,-1,5,5},
      std::vector<float>{1,2,3,4},both));
  test_require(near(both[1],2*sigmoid(2)) && near(both[6],3*sigmoid(-1)),"engram gate");
  // Two taps, dilation 2: output = silu(w0*x[t-2] + w1*x[t]).
  std::vector<float> history{0,0}, kernel{10,1}, out(1);
  const float inputs[]{1,2,3};
  const float sums[]{1,2,13};
  for (int t=0;t<3;++t) {
    test_ok(qwen4_dilated_conv(history,kernel,std::span(&inputs[t],1),2,out));
    test_require(near(out[0],sums[t]*sigmoid(sums[t])),"dilated convolution");
  }
}
