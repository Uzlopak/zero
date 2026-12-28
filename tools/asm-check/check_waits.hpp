#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Every use of a register within 11 instructions of one that writes it (or, across units, reads it) that no `X@n` wait covers.
// Eight instructions apart has gone wrong once in 10,000 runs (dense_q5k_gdn_verify); Intel's compiler also covers 11 and no more.
// The distance is counted in layout order, as Intel's compiler counts it: past labels and past jumps not taken. Such a
// finding is an error. The way of a taken jump is followed too, at level report: Intel's compiler puts no wait on it, and in
// a probe (studio/_opcodes/wait_jump, Arc 140T, one kernel alone) a read behind a taken `jmpi`, `while` or `goto` was right
// without one, while the same read with up to 4 instructions and no jump between was not.
// Reading a flag needs no wait; overtaking one from another pipe does, and so does any use of an accumulator from another
// pipe. What a message or dpas sends counts as a use. Not seen: a message or dpas as the writer (its token is the tokens
// rule), and `$n` tokens. a0 is not followed: the hardware tracks it, but for the write the pointer rule checks.
[[nodiscard]] Result<std::vector<Finding>> check_waits(const AsmProgram& program, const AsmInfo& info);
}
