#pragma once
#include "asm_message.hpp"
#include "asm_program.hpp"
#include <functional>
#include <string_view>
#include <vector>

namespace zero {
// An address as far as constant offsets tell it: two with one origin lie `offset` apart.
struct BlockAddress {
  uint64_t origin=0;
  int64_t offset=0;
  bool operator==(const BlockAddress&) const=default;
};
// A load, store or prefetch, of a block or with an address a lane.
struct BlockMessage {
  size_t at=0, line=0;
  AsmMessage message;
  BlockAddress address;        // of a block; of a gather or scatter only equal or not
  std::string_view extended;   // the extended descriptor: the surface
  std::string_view predicate;
  uint32_t lanes=0;
  uint32_t into=0, from=0;     // the first register loaded, or stored
  bool fenced=false;           // a barrier or a fence has passed since
  [[nodiscard]] bool prefetch() const { return message.load() && !message.response; }
  [[nodiscard]] uint32_t bytes() const { return message.element_bytes*message.count*(message.transposed ? 1 : lanes); }
};
// Calls `seen` for every load and store with those before it in the same straight stretch of code. A store or an atomic
// drops the loads and stores before it, a prefetch stays.
[[nodiscard]] Status walk_blocks(const AsmProgram& program,
    const std::function<void(const std::vector<BlockMessage>&,const BlockMessage&)>& seen);
}
