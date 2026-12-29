#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <string_view>
#include <vector>

namespace zero {
inline constexpr uint32_t kRegisterBytes=32;

// What an operand names. `special` is an architecture register such as sr0, tm0 or cr0.
enum class AsmFile { grf, acc, flag, address, null, immediate, label, special };
// One operand, its modifiers apart from the rest. The views point into the text it was parsed from.
struct AsmOperand {
  AsmFile file=AsmFile::immediate;
  std::string_view text;
  bool indirect=false;       // r[a0.n...]: `sub` is n
  uint32_t reg=0, sub=0;     // the subregister counts in elements of the type
  int32_t offset=0;          // the bytes added to a0 in r[a0.n,offset]
  std::string_view region;   // inside <...>
  std::string_view type;     // after ':'; a send's source has its length there
  char modifier=0;           // '-', '~', 'a' for (abs) or 's' for (sat)
};
[[nodiscard]] Result<AsmOperand> parse_asm_operand(std::string_view text);
[[nodiscard]] uint32_t asm_type_bytes(std::string_view type);
[[nodiscard]] bool asm_floating(std::string_view type);
// The element each lane takes, counted from the operand's first: `v;w,h` and `v;h` for a source, a stride alone for both.
[[nodiscard]] Result<std::vector<uint32_t>> asm_region_elements(std::string_view region, uint32_t lanes, bool destination);
// The bytes of the register file a direct register operand touches, sorted; nothing for every other operand.
[[nodiscard]] Result<std::vector<uint32_t>> asm_operand_bytes(const AsmOperand& operand, uint32_t lanes, bool destination);
}
