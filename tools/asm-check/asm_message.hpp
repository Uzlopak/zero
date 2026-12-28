#pragma once
#include "asm_program.hpp"
#include <optional>

namespace zero {
enum class AsmMemory { ugm, slm, tgm };
// An LSC message, read off the descriptor of a `send` to ugm, slm or tgm.
struct AsmMessage {
  AsmMemory memory=AsmMemory::ugm;
  uint32_t code=0;                    // bits 0-5 of the descriptor
  uint32_t address_bytes=0;           // 2, 4 or 8
  uint32_t element_bytes=0;           // one element in memory: 1, 2, 4 or 8
  uint32_t count=0;                   // elements a lane, or a block
  bool transposed=false;              // one address for a whole block
  uint32_t response=0, payload=0, data=0;   // registers of the destination, the address and the data
  uint32_t descriptor=0;
  [[nodiscard]] bool load() const { return code==0x00 || code==0x02; }
  [[nodiscard]] bool store() const { return code==0x04 || code==0x06; }
  [[nodiscard]] bool atomic() const { return code>=0x08 && code<=0x1A; }
};
// Nothing for another instruction, and none for a descriptor held in a register.
[[nodiscard]] std::optional<AsmMessage> asm_message(const AsmInstruction& instruction);
}
