#pragma once
#include "core/status.hpp"
#include <chrono>

namespace zero {
class JinjaRenderClock {
 public:
  JinjaRenderClock();
  ~JinjaRenderClock();
  JinjaRenderClock(const JinjaRenderClock&) = delete;
  JinjaRenderClock& operator=(const JinjaRenderClock&) = delete;
 private:
  std::chrono::system_clock::time_point instant_;
  const std::chrono::system_clock::time_point* previous_;
};
[[nodiscard]] Result<std::string> jinja_strftime_now(std::string_view format);
}
