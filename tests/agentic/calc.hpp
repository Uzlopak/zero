#pragma once
#include <vector>

inline int sum_positive(const std::vector<int>& values) {
  int total = 0;
  for (int value : values) total += value;
  return total;
}
