#include "xmx_decode_screen.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <limits>

int main() {
  using namespace zero;
  const std::array reference{1.0f, -2.0f, 0.0f};
  const auto same=test_value(compare_xmx_decode(reference,reference));
  test_require(same.values==3 && same.exact(),"identical finite handoff must pass");
  auto candidate=reference;
  candidate[0]=std::nextafter(candidate[0],2.0f);
  const auto small=test_value(compare_xmx_decode(reference,candidate));
  test_require(small.acceptable(),"finite rounding within 2e-5 must qualify without bit identity");
  test_require(!small.exact() && small.differing_values==1 && small.first_difference==0 &&
      small.max_abs_error>0 && small.max_abs_error<2e-5f,
      "one-ULP difference must fail exactness even inside the oracle tolerance");
  candidate=reference;
  candidate[2]=-0.0f;
  const auto zero=test_value(compare_xmx_decode(reference,candidate));
  test_require(zero.acceptable(),"signed-zero differences must not fail the numerical gate");
  test_require(!zero.exact() && zero.differing_values==1 && zero.max_abs_error==0,
      "signed-zero bytes are part of the production contract");
  candidate=reference;
  candidate[1]=std::numeric_limits<float>::quiet_NaN();
  const auto nan=test_value(compare_xmx_decode(reference,candidate));
  test_require(!nan.acceptable(),"tolerance cannot admit NaN");
  test_require(!nan.exact() && nan.nonfinite_values==1,"NaN cannot qualify a candidate");
  const std::array infinity{std::numeric_limits<float>::infinity()};
  test_require(!test_value(compare_xmx_decode(infinity,infinity)).exact(),
      "matching nonfinite values cannot establish numerical feasibility");
  test_require(!compare_xmx_decode(reference,std::span<const float>(reference).first(2)),
      "incomplete handoff must be rejected before access");
  test_require(!compare_xmx_decode({},{}),"empty output must not pass vacuously");
  const std::array origin{0.0f},above{std::nextafter(float(kXmxDecodeMaxAbsError),1.0f)};
  test_require(!test_value(compare_xmx_decode(origin,above)).acceptable(),"error above the fixed bound must fail");
  test_require(!XmxDecodeComparison{}.acceptable(),"empty report cannot qualify");
}
