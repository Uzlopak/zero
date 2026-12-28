#include "check_banks.hpp"
#include "asm_access.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace {
bool collide(uint32_t a, uint32_t b) { return a!=b && (a/2)%16==(b/2)%16; }

// What one half of an instruction loses to its reads; `hit` gets the first pair that collides, or one register twice.
// Three registers of one parity cost a `mad` time, and nothing a `csel`.
uint32_t lost(const std::vector<uint32_t>& regs, bool parity, BankHit& hit) {
  uint32_t pairs=0;
  for (size_t i=0;i<regs.size();++i)
    for (size_t j=i+1;j<regs.size();++j)
      if (collide(regs[i],regs[j]) && !pairs++) { hit.first=regs[i]; hit.second=regs[j]; }
  if (regs.size()==2) return pairs ? 77 : 0;
  if (pairs) return pairs==3 ? 168 : 53;
  if (!parity || regs[0]%2!=regs[1]%2 || regs[0]%2!=regs[2]%2) return 0;
  hit.first=hit.second=regs[0];
  return 53;
}
}

Result<BankReport> find_bank_reads(const AsmProgram& program) {
  BankReport report;
  const auto loops=asm_in_loops(program);
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    auto access=asm_access(in);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    if (!access->banked || access->unit!=AsmUnit::floating) continue;
    const auto& sources=access->sources;
    // An operand over two registers makes a second half, which reads the second one.
    const bool two=std::ranges::any_of(sources,[](const AsmAccess::Source& s) { return s.last!=s.first; });
    BankHit hit{in.line,0,0,loops[i],0};
    bool counted=false, collided=false;
    for (uint32_t half=0;half<(two ? 2u : 1u);++half) {
      // Each register the half reads, once.
      std::vector<uint32_t> regs;
      for (const auto& source:sources) {
        const uint32_t reg=std::min(source.first+half,source.last);
        if (!std::ranges::contains(regs,reg)) regs.push_back(reg);
      }
      if (regs.size()<2 || regs.size()>3) continue;
      counted=true;
      BankHit found=hit;
      const uint32_t cost=lost(regs,in.base!="csel",found);
      if (!cost) continue;
      if (!hit.lost) { hit.first=found.first; hit.second=found.second; }
      hit.lost+=cost;
      collided=collided || found.first!=found.second;
    }
    if (counted) ++report.instructions;
    if (!hit.lost) continue;
    ++(collided ? report.collisions : report.one_parity);
    (hit.loop ? report.lost_in_loops : report.lost_outside)+=hit.lost;
    report.hits.push_back(hit);
  }
  return report;
}

Result<std::vector<Finding>> check_banks(const AsmProgram& program, const AsmInfo&) {
  ZERO_ASSIGN(report,find_bank_reads(program));
  std::vector<Finding> findings;
  for (const auto& h:report.hits) {
    const auto what=h.first==h.second ? std::string("three registers of one parity")
        : std::format("r{} and r{} collide",h.first,h.second);
    findings.push_back({h.line,"banks",AsmLevel::speed,
        std::format("{}{}: {:.2f} clocks a pass",what,h.loop ? ", in a loop" : "",h.lost/100.0),0,{}});
  }
  // Integer instructions read the same banks and lose about a third of what floats lose, and address arithmetic is full of
  // them: places to look at, in loops. mad of integers was not timed.
  const auto loops=asm_in_loops(program);
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (!loops[i] || in.lanes<8) continue;
    auto access=asm_access(in);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    if (!access->banked || access->unit==AsmUnit::floating) continue;
    std::vector<uint32_t> regs;
    for (const auto& source:access->sources)
      if (!std::ranges::contains(regs,source.first)) regs.push_back(source.first);
    BankHit hit;
    if (regs.size()<2 || regs.size()>3 || !lost(regs,false,hit)) continue;
    findings.push_back({in.line,"banks",AsmLevel::report,std::format(
        "r{} and r{} collide in an integer {} in a loop (they lose less than floats do)",hit.first,hit.second,in.base),0,{}});
  }
  return findings;
}
}
