#include "core/status.hpp"
#include "core/test_support.hpp"
#include <array>
#include <limits>
#include <span>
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
  std::array<int,2> values{4,9};
  test_require(*test_value(checked_at(values,1))==9,"checked array access");
  test_require(!checked_at(values,values.size()),"out-of-range array access accepted");
  std::span<const int> empty;
  test_require(!checked_at(empty,0),"empty span access accepted");
  return true;
}
}
