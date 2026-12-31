#pragma once
#include "asm_a0.hpp"
#include "asm_program.hpp"
#include <string>

namespace zero {
// What each register does on a stretch of lines, by the worst that holds on any of them:
//   'l' a load or math may still write it     's' a message may still read it
//   'u' read or written there                 'v' holds a value that is used later, or that waiting lanes keep
//   'a' no line names it, but an access through a0 may: one there writes it, or one there or later reads its value
//   '.' holds nothing: free for another value
// An access through a0 whose registers are `first` to `last` (asm_a0.hpp).
struct MapA0Access { size_t line=0; uint32_t first=0, last=0; bool operator==(const MapA0Access&) const=default; };
struct RegisterMap {
  size_t first=0, last=0;                                  // the lines
  std::string state;                                       // one character a register
  std::vector<std::pair<uint32_t,uint32_t>> open;          // (register, token) that a load or math may still write
  std::vector<size_t> unknown;                             // lines of messages whose length is in a register: not counted
  std::vector<MapA0Access> a0;                             // the accesses that reach a register marked 'a'
};
[[nodiscard]] Result<RegisterMap> register_map(const AsmProgram& program, uint32_t grf, size_t first, size_t last);
// The map as text: 16 registers a row, then the free ones with their bank.
[[nodiscard]] std::string describe_map(const RegisterMap& map);

// The same, instruction by instruction.
struct RegisterStates {
  std::vector<std::string> at;                             // the states of an instruction, one character a register
  std::vector<std::vector<std::pair<uint32_t,uint32_t>>> open;   // (register, token) still to be written there
  std::vector<size_t> unknown;                             // as above, over the whole program
  std::vector<AsmA0Reach> reaches;                         // every access through a0
};
[[nodiscard]] Result<RegisterStates> register_states(const AsmProgram& program, uint32_t grf);
}
