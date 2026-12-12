#pragma once
#include "core/status.hpp"
#include <cstdlib>
#include <cmath>
#include <iostream>
#include <string_view>

namespace zero {
// Native subgroup reductions may round differently. Inactive rows and guards
// still use exact checks at call sites; live FP32 values use this bounded check.
inline bool test_fp32_close(float actual, float expected) {
  return actual == expected || (std::isfinite(actual) && std::isfinite(expected) &&
      std::abs(actual-expected) <= 2e-6f+1e-5f*std::abs(expected));
}
// Assertion failure ends the test process. Expected input errors are inspected
// through their Result, so production error handling is exercised directly.
inline void test_require(bool valid, std::string_view message) {
  if (valid) return;
  std::cerr<<"FAIL "<<message<<'\n';
  std::exit(EXIT_FAILURE);
}
template<class T> T test_value(Result<T> result) {
  if (!result) {
    std::cerr<<"FAIL "<<result.error().message<<'\n';
    std::exit(EXIT_FAILURE);
  }
  return *std::move(result);
}
inline void test_ok(Status status) {
  if (!status) {
    std::cerr<<"FAIL "<<status.error().message<<'\n';
    std::exit(EXIT_FAILURE);
  }
}
}
