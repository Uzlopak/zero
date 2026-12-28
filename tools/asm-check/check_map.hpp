#pragma once
#include "asm_program.hpp"
#include <string>

namespace zero {
// What each register does on a stretch of lines, by the worst that holds on any of them:
//   'l' a load or math may still write it     's' a message may still read it
//   'u' read or written there                 'v' holds a value that is used later, or that waiting lanes keep
//   '.' holds nothing: free for another value
struct RegisterMap {
  size_t first=0, last=0;                                  // the lines
  std::string state;                                       // one character a register
  std::vector<std::pair<uint32_t,uint32_t>> open;          // (register, token) that a load or math may still write
  std::vector<size_t> unknown;                             // lines that name registers through a0: not counted
};
[[nodiscard]] Result<RegisterMap> register_map(const AsmProgram& program, uint32_t grf, size_t first, size_t last);
// The map as text: 16 registers a row, then the free ones with their bank.
[[nodiscard]] std::string describe_map(const RegisterMap& map);
}
