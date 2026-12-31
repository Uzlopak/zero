#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Registers of a `send`, `math` or `dpas` touched before the instruction was waited for. These run beside the other
// instructions and hold a token: until a `$n.src` or `$n.dst` wait (or giving the token to a new instruction, which waits
// for the old one) its sources must not be written, and until a `$n.dst` wait its result must not be read or written.
//
// A forward may-analysis per register dword that keeps paths apart by the flags of scalar jumps and sends. A finding is an
// error when no route from the instruction to the use waits for it: the use is then wrong on whatever way the program
// gets there. It is a warning when some route does wait, as then it depends on which way the jumps go
// (check_tokens_route.hpp). The same holds for a source still open in the end message's register when the thread ends.
// An end of the thread with a load open is a warning, and so is a fence of shared memory sent while a load from it is open:
// Intel's compiler waits for such loads first on this chip. A `math` without a token is an error where its result is used, as
// nothing can wait for it. Report level: what cannot be checked, and a read of another dword of a register a `math` is
// still writing, which Intel's compiler waits for on this chip.
[[nodiscard]] Result<std::vector<Finding>> check_tokens(const AsmProgram& program, const AsmInfo& info);
}
