#pragma once
#include "asm_info.hpp"
#include "asm_message.hpp"
#include "asm_program.hpp"
#include "core/status.hpp"
#include <optional>
#include <vector>

namespace zero {
// A dword as the thread number moves it: `sym + constant + step * thread`. `sym` stands for what all threads of a group
// have alike but the file does not say (arguments, group ids, what they load from one address): 0 for none, and the same
// sum of the same unknowns has the same `sym`. `kind` marks the values that are not of this form themselves: the two
// payload registers, and a dword of which only the low byte is known, the thread number.
enum class AffineKind : uint8_t { plain, header, ids, low_byte };
struct Affine {
  uint64_t sym=0;
  int64_t constant=0, step=0;
  AffineKind kind=AffineKind::plain;
  bool joined=false;       // two ways brought different values, which all threads have alike only if they went the same way
  bool operator==(const Affine&) const=default;
  [[nodiscard]] bool uniform() const { return !step && kind==AffineKind::plain; }
  [[nodiscard]] bool number() const { return uniform() && !sym; }
};
using AffineValue=std::optional<Affine>;
// A value for each dword of the register file, then for each word that was written as one, then for the accumulators.
using AffineRegisters=std::vector<AffineValue>;
inline constexpr uint32_t kAffineDwords=256*8, kAffineAcc=kAffineDwords*3, kAffineValues=kAffineAcc+32;
// Forgets what dword `d` holds, its two words with it.
void affine_clear(AffineRegisters& registers, uint32_t d);

[[nodiscard]] uint64_t affine_mix(uint64_t a, uint64_t b);
// What a new unknown that every thread has alike is called.
[[nodiscard]] Affine affine_unknown(uint64_t a, uint64_t b);
// Applies one instruction that is no message: `at` names the unknowns it makes.
[[nodiscard]] Status affine_step(const AsmInstruction& in, size_t at, const AsmInfo& info, AffineRegisters& registers);
// The two values each lane of a `cmp`, or of an `and` that sets a flag, takes. Empty where one of them is not of the form
// above.
[[nodiscard]] Result<std::vector<std::pair<Affine,Affine>>> affine_compared(const AsmInstruction& in, const AsmInfo& info,
    const AffineRegisters& registers);
// For every instruction: the address of each lane of its local or global message, and what a `cmp` or `and` takes, the first
// time the code gets there (no way back is followed, and what a loop writes is unknown behind it). Empty for every other
// instruction, and where a lane is not of the form above.
struct AffineFacts {
  std::vector<std::vector<Affine>> addresses;
  std::vector<std::vector<std::pair<Affine,Affine>>> compared;
};
[[nodiscard]] Result<AffineFacts> asm_thread_facts(const AsmProgram& program, const AsmInfo& info);
}
