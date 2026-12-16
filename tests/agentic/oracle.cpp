#include <calc.hpp>

#include <iostream>
#include <string_view>
#include <vector>

int main(int argc, char** argv) {
  if (argc != 2) return 2;
  const std::string_view task = argv[1];
  bool ok = false;
  if (task == "bug" || task == "repair") {
    ok = sum_positive({}) == 0 && sum_positive({-9, -1}) == 0 &&
         sum_positive({2, -3, 5, 0}) == 7 && sum_positive({4, 6}) == 10;
  }
#ifdef CHECK_FEATURE
  if (task == "feature") {
    ok = count_even({}) == 0 && count_even({-4, -3, 0, 1, 2}) == 3 &&
         count_even({1, 3, 5}) == 0 && count_even({2, 4, 6, 8}) == 4;
  }
#endif
#ifdef CHECK_WORKFLOW
  if (task == "workflow") {
    ok = sum_positive({-3, 4, 0, 7}) == 11 && adjusted_total({}) == EXPECTED_ADJUSTMENT &&
         adjusted_total({-9, -1}) == EXPECTED_ADJUSTMENT && adjusted_total({2, -3, 5}) == EXPECTED_ADJUSTMENT + 7;
  }
#endif
  if (!ok) std::cerr << "independent checks failed: " << task << '\n';
  return ok ? 0 : 1;
}
