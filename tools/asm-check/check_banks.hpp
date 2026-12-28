#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// One float add, mul, mad, sel (a minimum or maximum), csel or cmp that reads registers badly: `first` and `second`
// share a bank group, or, when they are equal, no two collide but all three registers are odd or all even (not counted
// for csel, which loses nothing to that). `lost` is in hundredths of a clock.
struct BankHit { size_t line=0; uint32_t first=0, second=0; bool loop=false; uint32_t lost=0; };
struct BankReport {
  uint32_t instructions=0, collisions=0, one_parity=0;
  // Hundredths of a clock a thread loses to these reads when each line runs once. Loop rounds are not known.
  uint32_t lost_in_loops=0, lost_outside=0;
  std::vector<BankHit> hits;
};
// Registers rA and rB collide when A/2 and B/2 are equal mod 16. The clocks are the ones measured on the Arc 140T
// (tune-kernel skill): two registers 1.43 and colliding 2.2; three registers 2.0, with a colliding pair or of one parity
// 2.53, all colliding 3.68. A sel and a cmp of two registers lost at least what an add lost, a csel with a pair on one
// bank about what a mad loses (studio/_opcodes/timing.md).
[[nodiscard]] Result<BankReport> find_bank_reads(const AsmProgram& program);
// The hits as findings of level speed: shown, never failing.
[[nodiscard]] Result<std::vector<Finding>> check_banks(const AsmProgram& program, const AsmInfo& info);
}
