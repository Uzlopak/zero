#include "calc.hpp"
#include <iostream>

int main() {
  if (sum_positive({2, 3}) != 5 || sum_positive({}) != 0) {
    std::cerr << "sum_positive failed\n";
    return 1;
  }
  return 0;
}
