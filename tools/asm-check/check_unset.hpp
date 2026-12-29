#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Reads of a register that cannot hold what the line names:
// - a one-lane instruction reads an element no byte of which is written on any way there;
// - an instruction reads the single word rN.S:uw while a one-lane rN.S:ud holds a value that nothing reads before it
//   is replaced (a :uw subregister counts words), and no line reads that dword name or writes that word name;
// - it reads a thread or group id of the header (r0.1, r0.2, r0.6, r0.7) that is the header's on one way there and
//   replaced by a one-lane write on another.
// Lanes nobody wrote, message payloads, and argument or header registers reused on every way are ordinary and are not
// reported: a payload register that setup code overwrote and then reads cannot be told from a deliberate reuse.
[[nodiscard]] Result<std::vector<Finding>> check_unset(const AsmProgram& program, const AsmInfo& info);
}
