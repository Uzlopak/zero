#include "runner/model_sampler.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <limits>

namespace {
using namespace zero;

// inverse_fraction * 2^inverse_exponent is 1/temperature, kept split so that no temperature leaves FP32's range.
void reciprocal() {
  for (const double temperature:{1.0,0.5,0.7,2.0,1e-310,1e308}) {
    const auto p=test_value(sample_params(temperature,0.9,0.25));
    test_require(p.inverse_fraction>0.5f && p.inverse_fraction<=1.f,"a normalized fraction");
    const double product=std::ldexp(temperature,p.inverse_exponent)*p.inverse_fraction;
    test_require(std::abs(product-1)<1e-6,"the reciprocal of the temperature");
    test_require(p.top_p==0.9f && p.draw==0.25f,"top-p and the draw");
  }
  test_require(test_value(sample_params(1,1,std::nextafter(1.0,0.0))).draw<1.f,"a draw stays below one in FP32");
}

void ranges() {
  const double nan=std::numeric_limits<double>::quiet_NaN(), inf=std::numeric_limits<double>::infinity();
  for (const double temperature:{0.0,-1.0,nan,inf}) test_require(!sample_params(temperature,0.9,0),"a bad temperature");
  for (const double top_p:{0.0,-0.1,1.5,nan}) test_require(!sample_params(1,top_p,0),"a bad top-p");
  for (const double draw:{-0.1,1.0,nan}) test_require(!sample_params(1,0.9,draw),"a bad draw");
  test_require(sample_params(-2,0.9,0).error().message.ends_with(": -2"),"the bad temperature is named");
  test_require(sample_params(1,1.5,0).error().message.ends_with(": 1.5"),"the bad top-p is named");
  test_require(sample_params(1,0.9,7).error().message.ends_with(": 7"),"the bad draw is named");
}
}

int main() {
  reciprocal();
  ranges();
}
