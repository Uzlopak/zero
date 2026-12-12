#include "reference/qwen35_ops.hpp"
#include "core/test_support.hpp"

#include <array>
#include <cmath>
#include <vector>

namespace {
using namespace zero;

void close(std::span<const float> actual, std::initializer_list<float> expected, const char* what) {
  test_require(actual.size()==expected.size(),what);
  size_t i=0;
  for (float value:expected) test_require(std::fabs(actual[i++]-value)<1e-5f,what);
}

void norms() {
  std::array<float,2> x{3,4}; const std::array<float,2> w{2,1};
  // mean square 12.5
  test_value(qwen35_rms_norm(x,w,0));
  close(x,{6/std::sqrt(12.5f),4/std::sqrt(12.5f)},"RMS norm");
  std::array<float,2> q{3,4};
  qwen35_l2_norm(q,0);
  close(q,{.6f,.8f},"L2 norm");
  std::array<float,3> wrong{1,2,3};
  test_require(!qwen35_rms_norm(wrong,w,0),"RMS norm accepted a mismatched weight");
}

void convolution() {
  // Two channels, four taps; tap three weights the newest input.
  const std::array<float,8> kernel{0,0,0,1, 1,10,100,1000};
  std::array<float,6> history{1,2,3, 1,1,1};
  const std::array<float,2> input{4,2};
  std::array<float,2> output{};
  test_value(qwen35_conv_step(history,kernel,input,output));
  const auto silu=[](float v){ return v/(1+std::exp(-v)); };
  close(output,{silu(4),silu(1+10+100+2000)},"depthwise convolution");
  close(history,{2,3,4, 1,1,2},"convolution history");
}

void delta_rule() {
  // state is [value][key] for one head of width two.
  std::array<float,4> state{1,0, 0,1};
  const std::array<float,2> q{1,1},k{1,0},v{3,4};
  std::array<float,2> out{};
  test_value(qwen35_delta_step(state,q,k,v,std::log(.5f),.5f,out));
  // decay: .5I; M k = {.5,0}; delta = (v - M k) * beta = {1.25,2}; M += delta k^T.
  close(state,{1.75f,0, 2,.5f},"delta-rule state");
  close(out,{1.75f/std::sqrt(2.f),2.5f/std::sqrt(2.f)},"delta-rule output");
}

void rotary() {
  // Four rotated dimensions of six: pairs (0,2) and (1,3), the tail unchanged.
  std::array<float,6> x{1,1,0,0,7,8};
  test_value(qwen35_rope(x,2,4,100.f));
  close(x,{std::cos(2.f),std::cos(.2f),std::sin(2.f),std::sin(.2f),7,8},"rotary positions");
  test_require(!qwen35_rope(x,0,8,100.f),"rope accepted more dimensions than the head");
}

void attention() {
  // Two cached positions, one KV head of width two shared by two query heads.
  const std::array<float,4> q{0,0, 100,0},keys{0,1, 1,0},values{2,4, 6,8};
  std::array<float,4> out{};
  test_value(qwen35_attend(q,keys,values,2,1,2,out));
  close(out,{4,6, 6,8},"grouped-query attention");
}

void matrices() {
  // One Q8_0 block with scale 0.5: values 1..32 give weights .5..16.
  std::vector<uint8_t> raw(34);
  raw[0]=0; raw[1]=0x38;
  for (int i=0;i<32;++i) raw[size_t(2+i)]=uint8_t(i+1);
  std::vector<float> x(32,0.f); x[0]=2; x[31]=1;
  std::array<float,1> y{};
  test_value(qwen35_q8_matvec(raw,x,y));
  close(y,{17},"Q8 matrix-vector product");
  std::array<float,2> rows{};
  test_require(!qwen35_q8_matvec(raw,x,rows),"matvec accepted a truncated matrix");
}
}

int main() {
  norms(); convolution(); delta_rule(); rotary(); attention(); matrices();
  return 0;
}
