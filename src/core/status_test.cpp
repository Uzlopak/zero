#include "core/status.hpp"
#include "core/test_support.hpp"
#include <limits>
#include <vector>

namespace zero {
namespace {
struct Lifetime {
  std::vector<int>& events;
  int value;
  ~Lifetime() { events.push_back(value); }
};
Status failed_operation(std::vector<int>& events) {
  Lifetime first{events,1}, second{events,2};
  ZERO_CHECK(Status(failure("expected failure",ErrorCode::io)));
  events.push_back(3);
  return {};
}
Result<int> forwarded_number(std::string_view text) {
  ZERO_ASSIGN(number,parse_number<int>(text,"integer"));
  return number+1;
}
}
bool run_status_tests() {
  test_require(test_value(parse_number<uint32_t>("4294967295","u32"))==std::numeric_limits<uint32_t>::max(),"u32 maximum");
  for (auto invalid:{"","-1","4294967296","12x"," 12","+12"})
    test_require(!parse_number<uint32_t>(invalid,"u32"),"invalid unsigned number accepted");
  test_require(test_value(forwarded_number("41"))==42,"Result value propagation");
  auto invalid=forwarded_number("bad");
  test_require(!invalid && invalid.error().code==ErrorCode::invalid_argument,"Result error propagation");
  std::vector<int> events;
  auto status=failed_operation(events);
  test_require(!status && status.error().code==ErrorCode::io,"Status category propagation");
  test_require(events==std::vector<int>({2,1}),"error return skipped RAII cleanup");
  test_require(test_value(parse_number<double>("1e-5","f64"))==1e-5 && test_value(parse_number<double>("-2.5","f64"))==-2.5,
      "floating-point numbers");
  for (auto text:{"","1.5x"," 1","+1","nan","inf","-inf","infinity"}) test_require(!parse_number<double>(text,"f64"),"invalid floating-point number accepted");
  test_require(!parse_number<float>("nan","f32") && !parse_number<float>("inf","f32"),"a float that is not finite");
  const Error native=failure("native",ErrorCode::level_zero,-7).error();
  test_require(native.code==ErrorCode::level_zero && native.native_code==-7 && !failure("plain").error().native_code,
      "native code");
  return true;
}
}
