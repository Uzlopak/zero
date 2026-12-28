#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Reads of a register that cannot hold what the line names:
// - a one-lane instruction reads an element no byte of which is written on any way there;
// - it reads rN.S:uw beside a rN.S:ud that is written and never read (a :uw subregister counts words);
// - it reads a thread or group id of the header (r0.1, r0.2, r0.6, r0.7) that is the header's on one way there and
//   replaced by a one-lane write on another.
// Lanes nobody wrote, message payloads, and argument or header registers reused on every way are ordinary and are not
// reported: a payload register that setup code overwrote and then reads cannot be told from a deliberate reuse.
[[nodiscard]] Result<std::vector<Finding>> check_unset(const AsmProgram& program, const AsmInfo& info);
}
