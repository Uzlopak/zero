#pragma once
#include "core/status.hpp"

namespace zero {
struct PenaltyParams {
  float repeat_penalty=1;
  int32_t repeat_last_n=64;
  float presence_penalty=0, frequency_penalty=0;

  [[nodiscard]] static Result<PenaltyParams> create(double repeat,double window,double presence,double frequency);
  bool enabled() const {
    return repeat_last_n!=0 && (repeat_penalty!=1 || presence_penalty!=0 || frequency_penalty!=0);
  }
};

bool is_penalty_flag(std::string_view flag);
class PenaltyFlags {
 public:
  [[nodiscard]] Status set(PenaltyParams&,std::string_view flag,std::string_view value);
 private:
  unsigned seen_=0;
};
}
