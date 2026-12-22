#pragma once
#include "serve/generate.hpp"

#include <cstdint>
#include <optional>
#include <string>

namespace zero::serve {
// One sequence slot, as /slots and the terminal overview report it.
struct SlotState {
  size_t id = 0;
  bool busy = false;
  std::string request;  // empty when idle
  const char* phase = "idle";
  uint32_t context = 0, total = 0, processed = 0, cached = 0, decoded = 0;
  std::optional<Start> start;
};
}
