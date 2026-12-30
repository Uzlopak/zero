#pragma once
#include <cstddef>
#include <string>
#include <string_view>

namespace zero {
// An error is a proven mistake and fails, a warning may be right and is only printed, as is a speed finding, which costs
// clocks and no results. A report is a lead that may well be right code. Worst first: the view colours a line by its worst.
enum class AsmLevel { error, warning, speed, report };
struct Finding {
  size_t line=0;
  std::string_view rule;
  AsmLevel level=AsmLevel::error;
  std::string message;
  size_t other=0;          // a second line the finding is about, 0 if none
  std::string marked;      // the reason of a `check-ok` mark on the line, empty if none
};
[[nodiscard]] inline std::string_view asm_level_name(AsmLevel level) {
  return level==AsmLevel::error ? "error" : level==AsmLevel::warning ? "warning" : level==AsmLevel::speed ? "speed" : "report";
}
}
