#include "asm_banks.hpp"
#include "asm_line.hpp"
#include "asm_loops.hpp"
#include <algorithm>

namespace zero {
namespace {
bool collide(uint32_t a, uint32_t b) { return a!=b && (a/2)%16==(b/2)%16; }

// What one half of an instruction loses to its reads; `hit` gets the first pair that collides, or one register twice.
uint32_t lost(const std::vector<uint32_t>& regs, BankHit& hit) {
  uint32_t pairs=0;
  for (size_t i=0;i<regs.size();++i)
    for (size_t j=i+1;j<regs.size();++j)
      if (collide(regs[i],regs[j]) && !pairs++) { hit.first=regs[i]; hit.second=regs[j]; }
  if (regs.size()==2) return pairs ? 77 : 0;
  if (pairs) return pairs==3 ? 168 : 53;
  if (regs[0]%2!=regs[1]%2 || regs[0]%2!=regs[2]%2) return 0;
  hit.first=hit.second=regs[0];
  return 53;
}
}

Result<BankReport> find_bank_reads(std::string_view assembly) {
  BankReport report;
  const auto loops=lines_in_loops(assembly);
  size_t number=0;
  while (!assembly.empty()) {
    const size_t end=std::min(assembly.find('\n'),assembly.size());
    ZERO_ASSIGN(line,parse_asm_line(assembly.substr(0,end)));
    assembly.remove_prefix(std::min(end+1,assembly.size()));
    ++number;
    if (!line.banked || line.unit!=AsmUnit::floating) continue;
    // An operand over two registers makes a second half, which reads the second one.
    const bool two=std::ranges::any_of(line.sources,[](const AsmLine::Source& s) { return s.last!=s.first; });
    BankHit hit{number,0,0,loops[number-1]};
    uint32_t sum=0;
    bool counted=false, collided=false;
    for (uint32_t half=0;half<(two ? 2u : 1u);++half) {
      // Each register the half reads, once.
      std::vector<uint32_t> regs;
      for (const auto& source:line.sources) {
        const uint32_t reg=std::min(source.first+half,source.last);
        if (!std::ranges::contains(regs,reg)) regs.push_back(reg);
      }
      if (regs.size()<2 || regs.size()>3) continue;
      counted=true;
      BankHit found=hit;
      const uint32_t cost=lost(regs,found);
      if (!cost) continue;
      if (!sum) hit=found;
      sum+=cost;
      collided=collided || found.first!=found.second;
    }
    if (counted) ++report.instructions;
    if (!sum) continue;
    ++(collided ? report.collisions : report.one_parity);
    (hit.loop ? report.lost_in_loops : report.lost_outside)+=sum;
    report.hits.push_back(hit);
  }
  return report;
}
}
