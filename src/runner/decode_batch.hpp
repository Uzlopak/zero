#pragma once
#include <cstdint>
#include <vector>

namespace zero {
// Only the backend knows whether the requests actually shared a target pass.
struct DecodeBatch {
  std::vector<std::vector<uint32_t>> tokens;
  bool shared=false;
};
}
