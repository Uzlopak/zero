#include "core/advanced.hpp"

#include <algorithm>
#include <array>
#include <limits>

namespace zero {
namespace {
constexpr std::array<std::string_view,10> flags{"--typical","--typical-p","--xtc-probability","--xtc-threshold",
  "--dry-multiplier","--dry-base","--dry-allowed-length","--dry-penalty-last-n","--dry-sequence-breaker","--samplers"};
constexpr std::array<std::string_view,5> order{"dry","top_k","min_p","typical_p","xtc"};
[[nodiscard]] Result<std::vector<std::string>> parse_order(std::string_view list) {
  std::vector<std::string> result;
  for (;;) {
    const auto at=list.find_first_of(",;");
    auto name=list.substr(0,at);
    if (name=="typical") name="typical_p";
    if (!std::ranges::contains(order,name) || std::ranges::contains(result,name))
      return failure("unknown or repeated sampler: "+std::string(name));
    result.emplace_back(name);
    if (at==list.npos) break;
    list.remove_prefix(at+1);
  }
  for (const auto name:order) if (!std::ranges::contains(result,name)) result.emplace_back(name);
  return result;
}
}

Status AdvancedSampling::validate() const {
  if (!(typical_p>=0 && typical_p<=1)) return failure("typical_p must be in [0,1]");
  if (!(xtc_probability>=0 && xtc_probability<=1)) return failure("xtc_probability must be in [0,1]");
  if (!(xtc_threshold>=0 && xtc_threshold<=.5)) return failure("xtc_threshold must be in [0,0.5]");
  constexpr double max=std::numeric_limits<float>::max();
  if (!(dry_multiplier>=0 && dry_multiplier<=max) || (dry_multiplier>0 && float(dry_multiplier)==0))
    return failure("dry_multiplier must be nonnegative and fit FP32");
  if (!(dry_base>=1 && dry_base<=max)) return failure("dry_base must be at least one and fit FP32");
  if (dry_allowed_length<1 || dry_penalty_last_n<-1) return failure("invalid DRY window or allowed length");
  if (dry_sequence_breakers.size()>64) return failure("at most 64 DRY sequence breakers are supported");
  for (const auto& breaker:dry_sequence_breakers)
    if (breaker.empty() || breaker.size()>256) return failure("DRY breakers must contain 1..256 bytes");
  for (const auto name:order) if (std::ranges::count(samplers,name)!=1)
    return failure("samplers must specify each filter exactly once");
  if (samplers.size()!=order.size()) return failure("invalid sampler list");
  return {};
}
bool is_advanced_flag(std::string_view flag) { return std::ranges::contains(flags,flag); }

Status set_advanced_flag(AdvancedSampling& current,std::string_view flag,std::string_view value) {
  if (!is_advanced_flag(flag)) return failure("unknown sampler option: "+std::string(flag));
  auto options=current;
  if (flag=="--samplers") {
    ZERO_ASSIGN(parsed,parse_order(value));
    options.samplers=std::move(parsed);
  } else if (flag=="--dry-sequence-breaker") {
    if (!options.explicit_breakers || value=="none") options.dry_sequence_breakers.clear();
    options.explicit_breakers=true;
    if (value!="none") options.dry_sequence_breakers.emplace_back(value);
  } else if (flag=="--dry-allowed-length" || flag=="--dry-penalty-last-n") {
    ZERO_ASSIGN(n,parse_number<int32_t>(value,flag));
    if (flag=="--dry-allowed-length") options.dry_allowed_length=n;
    else options.dry_penalty_last_n=n;
  } else {
    ZERO_ASSIGN(n,parse_number<double>(value,flag));
    if (flag=="--xtc-probability") options.xtc_probability=n;
    else if (flag=="--xtc-threshold") options.xtc_threshold=n;
    else if (flag=="--dry-base") options.dry_base=n;
    else if (flag=="--dry-multiplier") options.dry_multiplier=n;
    else options.typical_p=n;
  }
  ZERO_CHECK(options.validate());
  current=std::move(options);
  return {};
}
}
