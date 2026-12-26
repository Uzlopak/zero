#include "core/penalties.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>

namespace zero {
namespace {
constexpr std::array<std::string_view,4> names{
    "--repeat-penalty","--repeat-last-n","--presence-penalty","--frequency-penalty"};
}

Result<PenaltyParams> PenaltyParams::create(double repeat,double window,double presence,double frequency) {
  // A normal number: the reciprocal of a smaller one overflows FP32.
  if (!(repeat>=std::numeric_limits<float>::min() && repeat<=std::numeric_limits<float>::max()))
    return failure("repeat_penalty must be a positive finite FP32 number");
  if (!(window>=-1 && window<=INT32_MAX && std::trunc(window)==window))
    return failure("repeat_last_n must be an integer from -1 to 2147483647");
  if (!(presence>=-2 && presence<=2)) return failure("presence_penalty must be in [-2, 2]");
  if (!(frequency>=-2 && frequency<=2)) return failure("frequency_penalty must be in [-2, 2]");
  return PenaltyParams{float(repeat),int32_t(window),float(presence),float(frequency)};
}

bool is_penalty_flag(std::string_view flag) { return std::ranges::contains(names,flag); }

Status PenaltyFlags::set(PenaltyParams& p,std::string_view flag,std::string_view value) {
  const auto it=std::ranges::find(names,flag);
  if (it==names.end()) return failure("unknown penalty option: "+std::string(flag));
  const size_t index=size_t(it-names.begin());
  const unsigned bit=1u<<index;
  if (seen_&bit) return failure("duplicate "+std::string(flag));
  double values[]{p.repeat_penalty,double(p.repeat_last_n),p.presence_penalty,p.frequency_penalty};
  if (flag=="--repeat-last-n") {
    ZERO_ASSIGN(n,parse_number<int32_t>(value,flag));
    values[index]=n;
  } else {
    ZERO_ASSIGN(n,parse_number<double>(value,flag));
    values[index]=n;
  }
  auto parsed=PenaltyParams::create(values[0],values[1],values[2],values[3]);
  if (!parsed) return failure(std::string(flag)+": "+parsed.error().message);
  p=*parsed;
  seen_|=bit;
  return {};
}
}
