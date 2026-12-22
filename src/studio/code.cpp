#include "studio/code.hpp"

namespace zero {
namespace {
std::string_view word(std::string_view& line) {
  const size_t first=line.find_first_not_of(" \t");
  if (first==line.npos) return line={};
  line.remove_prefix(first);
  const size_t size=std::min(line.find_first_of(" \t"),line.size());
  const auto out=line.substr(0,size);
  line.remove_prefix(size);
  return out;
}
}

StudioCode count_studio_code(std::string_view assembly) {
  StudioCode code;
  while (!assembly.empty()) {
    const size_t end=std::min(assembly.find('\n'),assembly.size());
    auto line=assembly.substr(0,end);
    assembly.remove_prefix(std::min(end+1,assembly.size()));
    line=line.substr(0,line.find("//"));
    auto op=word(line);
    if (op.starts_with('(')) op=word(line);  // (W), a predicate
    if (op.empty() || op.ends_with(':') || op=="nop" || op=="illegal") continue;
    if (op=="mov" && line.find("null<1>:ud")!=line.npos) continue;  // the trailer's markers
    ++code.instructions;
    if (op=="mov" || op.starts_with("mov.") || op=="movi") ++code.moves;
    if (op.starts_with("dpas")) ++code.dpas;
    if (op=="sync.bar") ++code.barriers;
    else if (op.starts_with("sync.")) ++code.syncs;
    else if (op.starts_with("send")) {
      word(line);  // the execution size
      const bool memory=op.ends_with(".ugm") || op.ends_with(".ugml") || op.ends_with(".slm") || op.ends_with(".tgm");
      if (!memory) ++code.other_sends;
      else if (word(line).starts_with("null")) ++code.stores;
      else ++code.loads;
    }
  }
  return code;
}
}
