#include "check_tokens_route.hpp"
#include "asm_cfg.hpp"
#include <algorithm>

namespace zero {
AsmRoutes::AsmRoutes(const AsmProgram& program) {
  for (size_t at=0; at<program.code.size(); ++at) {
    const auto& in=program.code[at];
    auto next=asm_successors(program,at);
    // A join jumps only when no lane is left.
    if (in.base=="join" && at+1<program.code.size()) next={at+1};
    for (const size_t n:next)
      if (n<=at) loops_[n]=std::max(loops_[n],at);
    next_.push_back(std::move(next));
    predicated_.push_back(!in.predicate_flag.empty());
    stops_.push_back(in.has_tag("EOT"));
  }
}

bool AsmRoutes::waited(size_t sender, size_t use, const std::function<bool(size_t)>& ends) const {
  size_t low=0, high=next_.size()-1;
  for (const auto& [top,back]:loops_)
    if (top<=std::min(sender,use) && back>=std::max(sender,use) && back-top<high-low) { low=top; high=back; }
  // {the use is reached, it is reached behind a wait}, on routes that stay in [first, last].
  const auto search=[&](size_t first, size_t last) {
    std::vector<uint8_t> seen(next_.size(),0);
    std::vector<std::pair<size_t,bool>> work;
    const auto go=[&](size_t from, bool behind) {
      const uint8_t bit=behind ? 2 : 1;
      for (const size_t n:next_[from])
        if (n>=first && n<=last && !(seen[n]&bit)) { seen[n]|=bit; work.push_back({n,behind}); }
    };
    std::pair<bool,bool> found{false,false};
    go(sender,false);
    while (!work.empty()) {
      const auto [at,behind]=work.back();
      work.pop_back();
      if (at==use) { found.first=true; found.second|=behind; continue; }
      if (stops_[at]) continue;
      if (at==sender) { if (predicated_[at]) go(at,behind); continue; }
      go(at,behind || ends(at));
    }
    return found;
  };
  const auto inside=search(low,high);
  return inside.first ? inside.second : search(0,next_.size()-1).second;
}
}
