#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <cstdint>
#include <string_view>
#include <vector>

namespace zero {
// One float add, mul or mad that reads registers badly: `first` and `second` share a bank group, or, when they are equal,
// no two collide but all three registers are odd or all even.
struct BankHit { size_t line=0; uint32_t first=0, second=0; bool loop=false; };
struct BankReport {
  uint32_t instructions=0, collisions=0, one_parity=0;
  // Hundredths of a clock a thread loses to these reads when each line runs once. Loop rounds are not known.
  uint32_t lost_in_loops=0, lost_outside=0;
  std::vector<BankHit> hits;
};
// Registers rA and rB collide when A/2 and B/2 are equal mod 16. The clocks are the ones measured on the Arc 140T
// (tune-kernel skill): two registers 1.43 and colliding 2.2; three registers 2.0, with a colliding pair or of one parity
// 2.53, all colliding 3.68.
[[nodiscard]] Result<BankReport> find_bank_reads(std::string_view assembly);
}
