#pragma once
#include "asm_info.hpp"
#include "asm_program.hpp"
#include <string_view>

namespace zero {
// The `forms` of messages, the matrix unit and the kernel as a whole. Each returns why the form is wrong, or nothing.
[[nodiscard]] std::string_view refused(const AsmInstruction& in);        // an instruction `ocloc asm` does not take
[[nodiscard]] std::string_view wrong_offset(const AsmInstruction& in);   // of an indirect operand
[[nodiscard]] std::string_view wrong_send(const AsmInstruction& in);
[[nodiscard]] std::string_view wrong_dpas(const AsmInstruction& in);
// A `send` that answers over its own address or data. Intel's compiler emits none for Meteor Lake or later
// (WaDisableSendSrcDstOverlap).
[[nodiscard]] Result<bool> answers_over_payload(const AsmInstruction& in);
// The `dpas` macro around instruction `at`: only a `dpas` carries {Atomic}, and the next of its kind follows.
[[nodiscard]] std::string_view wrong_macro(const AsmProgram& program, size_t at);
// What the kernel's .ze_info rules out for this instruction.
[[nodiscard]] std::string_view wrong_in_kernel(const AsmInstruction& in, const AsmInfo& info);
}
