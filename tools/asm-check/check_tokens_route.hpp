#pragma once
#include "asm_program.hpp"
#include <functional>
#include <map>

namespace zero {
// The ways through a program, to ask whether a wait lies on any of them between a message and a use of its registers.
class AsmRoutes {
 public:
  explicit AsmRoutes(const AsmProgram& program);
  // Whether some route from `sender` reaches `use` behind an instruction for which `ends` holds. A route stops where it
  // first reaches the use. The routes inside the smallest loop that holds both lines are asked first: the next round of
  // that loop meets the use before anything outside the loop can wait. A predicated `sender` is also passed, as it may
  // not run; an unpredicated one ends the route, having started a new message.
  [[nodiscard]] bool waited(size_t sender, size_t use, const std::function<bool(size_t)>& ends) const;

 private:
  std::vector<std::vector<size_t>> next_;
  std::vector<bool> predicated_, stops_;
  std::map<size_t,size_t> loops_;   // a jump's target to the last jump back to it
};
}
