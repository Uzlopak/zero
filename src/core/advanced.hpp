#pragma once
#include "core/status.hpp"

#include <vector>

namespace zero {
struct AdvancedSampling {
  double typical_p=1,xtc_probability=0,xtc_threshold=.1,dry_multiplier=0,dry_base=1.75;
  int32_t dry_allowed_length=2,dry_penalty_last_n=-1;
  std::vector<std::string> dry_sequence_breakers={"\n",":","\"","*"};
  std::vector<std::string> samplers={"dry","top_k","min_p","typical_p","xtc"};
  uint64_t seed=0;
  bool explicit_breakers=false;
  bool dry_enabled() const { return dry_multiplier>0 && dry_penalty_last_n!=0; }
  bool enabled() const {
    return typical_p<1 || xtc_probability>0 || dry_enabled() || samplers.size()!=5 ||
      samplers[0]!="dry" || samplers[1]!="top_k" || samplers[2]!="min_p" || samplers[3]!="typical_p" || samplers[4]!="xtc";
  }
  [[nodiscard]] Status validate() const;
};
bool is_advanced_flag(std::string_view flag);
[[nodiscard]] Status set_advanced_flag(AdvancedSampling&,std::string_view flag,std::string_view value);
}
