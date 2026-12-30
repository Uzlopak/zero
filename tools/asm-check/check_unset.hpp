#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Reads of a register that cannot hold what the line names:
// - a one-lane instruction reads an element no byte of which is written on any way there;
// - an instruction reads a single narrower element, such as the word rN.S:uw, while a one-lane rN.S:ud holds a value
//   that nothing reads before it is replaced, except to update it in place (a :uw subregister counts words), and no line
//   reads that wider name for more than such an update or writes the narrower one;
// - it reads a single value narrower than a dword that is part of a pointer argument on every way there, as r4.7:uw for
//   the dword r4.7 (the pointers that arrive as inline data, and `mov` copies of them; the low 16 bits only warn);
// - it reads a thread or group id of the header (r0.1, r0.2, r0.6, r0.7) that is the header's on one way there and
//   replaced by a one-lane write on another.
// Lanes nobody wrote, message payloads, and argument or header registers reused on every way are ordinary and are not
// reported: a payload register that setup code overwrote and then reads cannot be told from a deliberate reuse.
[[nodiscard]] Result<std::vector<Finding>> check_unset(const AsmProgram& program, const AsmInfo& info);
}
