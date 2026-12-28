#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include "check_finding.hpp"

namespace zero {
// Conditional jumps that may go differently in the two threads of a fused pair: the PRM forbids it for `jmpi` in any
// fused kernel and for any divergence around `dpasw` (docs/references/README.md). Kernels without EU fusion have none.
//
// A forward may-analysis over the control-flow graph tracks, for every value, which bits can differ between the two
// threads of a pair and which can be set (check_pairs_values.hpp): the thread number differs in its lowest bit, local
// ids in one bit of their linear number. So `thread >> 1`, `row & ~1` and a compare with a bound that is provably a
// multiple of the pair's block are silent. Atomic results, sr0/tm0 and whatever is loaded from an address that differs
// are unknown in every bit. A jump it does not report is the same in both threads, by induction, if both read the same
// value from the same address. A jump it does report has to be read: a bound the host passes may be even without the
// kernel showing it, and data picked through a0 is not followed. The message says how the thread number reaches the jump.
//
// Listed by --report only: a `(W) send` in the region of such a `goto`, which the other thread of the pair may run with its
// lanes off. Most are harmless loads, and Intel's compiler emits them too; a store or an atomic there is worth reading.
[[nodiscard]] Result<std::vector<Finding>> check_pairs(const AsmProgram& program, const AsmInfo& info);
}
