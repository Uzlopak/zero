#pragma once
#include "status.hpp"
#include <cstdlib>
#include <iostream>
#include <string_view>

namespace zero {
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
