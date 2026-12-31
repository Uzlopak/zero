#pragma once
#include "asm_program.hpp"
#include "asm_units.hpp"
#include <set>

namespace zero {
// The descriptor of a `send` when it is an immediate.
[[nodiscard]] std::optional<uint32_t> asm_descriptor(const AsmInstruction& in);
// What cannot be checked: (line, message).
using TokenNotes=std::set<std::pair<size_t,std::string>>;
// The registers one instruction writes and reads, in dwords: for send, math and dpas its result and its sources.
struct TokenAccess { std::vector<uint32_t> written, read; };
[[nodiscard]] Result<TokenAccess> token_access(const AsmInstruction& in, TokenNotes& notes);
// The register an instruction reads beside a `math` result: another dword of a register the result is in. Nothing when
// it touches a dword of the result itself, which the ordinary hazard says.
[[nodiscard]] std::optional<uint32_t> asm_beside(const TokenAccess& access, const std::vector<uint32_t>& result);
}
