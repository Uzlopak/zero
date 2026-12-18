#include "serve/advanced_request.hpp"

namespace zero::serve {
Status parse_advanced(simdjson::dom::element root,SamplingFilters& filters) {
  auto& a=filters.advanced;
  const auto number=[&](std::string_view key,auto& value)->Status {
    simdjson::dom::element field;
    if (root[key].get(field) || field.is_null()) return {};
    if constexpr (std::is_same_v<decltype(value),int32_t&>) {
      int64_t n;
      if (field.get(n) || n<INT32_MIN || n>INT32_MAX) return failure(std::string(key)+" must be an integer");
      value=int32_t(n);
    } else if (field.get(value)) return failure(std::string(key)+" must be a number");
    return {};
  };
  ZERO_CHECK(number("typical_p",a.typical_p));
  ZERO_CHECK(number("xtc_probability",a.xtc_probability));
  ZERO_CHECK(number("xtc_threshold",a.xtc_threshold));
  ZERO_CHECK(number("dry_multiplier",a.dry_multiplier));
  ZERO_CHECK(number("dry_base",a.dry_base));
  ZERO_CHECK(number("dry_allowed_length",a.dry_allowed_length));
  ZERO_CHECK(number("dry_penalty_last_n",a.dry_penalty_last_n));
  for (std::string_view key:{"dry_sequence_breakers","samplers"}) {
    simdjson::dom::element field;
    if (root[key].get(field) || field.is_null()) continue;
    simdjson::dom::array list;
    if (field.get(list) || list.size()>64) return failure(std::string(key)+" must be an array of up to 64 strings");
    const bool order=key=="samplers";
    if (!order) a.dry_sequence_breakers.clear();
    std::string csv;
    for (auto item:list) {
      std::string_view text;
      if (item.get(text) || text.empty() || text.size()>256)
        return failure(std::string(key)+" entries must be strings of 1..256 bytes");
      if (order) {
        if (text.find_first_of(",;")!=text.npos) return failure("expected one sampler per entry");
        if (!csv.empty()) csv+=',';
        csv+=text;
      } else a.dry_sequence_breakers.emplace_back(text);
    }
    if (order) ZERO_CHECK(set_advanced_flag(a,"--samplers",csv));
  }
  return a.validate();
}
}
