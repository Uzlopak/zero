#include "check_banks.hpp"
#include "asm_cfg.hpp"
#include "check_banks_free.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace {
bool collide(uint32_t a, uint32_t b) { return a!=b && (a/2)%16==(b/2)%16; }

// What one half of an instruction loses to its reads; `hit` gets the registers that collide, or one register twice.
// Three registers of one parity cost a `mad` time, and nothing a `csel`.
uint32_t lost(const std::vector<uint32_t>& regs, bool parity, BankHit& hit) {
  uint32_t pairs=0;
  for (size_t i=0;i<regs.size();++i) {
    std::vector<uint32_t> bank{regs[i]};
    bool led=false;                       // an earlier register leads this set
    for (size_t j=0;j<regs.size();++j) {
      if (!collide(regs[i],regs[j])) continue;
      led=led || j<i;
      bank.push_back(regs[j]);
      pairs+=j>i;
    }
    if (led || bank.size()<2) continue;
    if (hit.shared.empty()) { hit.first=bank[0]; hit.second=bank[1]; }
    if (!std::ranges::contains(hit.shared,bank)) hit.shared.push_back(std::move(bank));
  }
  if (regs.size()==2) return pairs ? 77 : 0;
  if (pairs) return pairs==3 ? 168 : 53;
  if (!parity || regs[0]%2!=regs[1]%2 || regs[0]%2!=regs[2]%2) return 0;
  if (hit.shared.empty()) hit.first=hit.second=regs[0];
  return 53;
}

// "r1, r33 and r65 collide" for each set.
std::string colliding(const std::vector<std::vector<uint32_t>>& shared) {
  std::string out;
  for (const auto& bank:shared) {
    out+=out.empty() ? "" : ", ";
    for (size_t i=0;i<bank.size();++i)
      out+=std::format("{}r{}",!i ? "" : i+1<bank.size() ? ", " : " and ",bank[i]);
    out+=" collide";
  }
  return out;
}
// An instruction's reads, half by half, added to `hit`; false when it has none that count.
bool halves(std::span<const AsmAccess::Source> sources, bool parity, BankHit& hit) {
  // An operand over two registers makes a second half, which reads the second one.
  const bool two=std::ranges::any_of(sources,[](const AsmAccess::Source& s) { return s.last!=s.first; });
  bool counted=false;
  for (uint32_t half=0;half<(two ? 2u : 1u);++half) {
    // Each register the half reads, once.
    std::vector<uint32_t> regs;
    for (const auto& source:sources) {
      const uint32_t reg=std::min(source.first+half,source.last);
      if (!std::ranges::contains(regs,reg)) regs.push_back(reg);
    }
    if (regs.size()<2 || regs.size()>3) continue;
    counted=true;
    hit.lost+=lost(regs,parity,hit);
  }
  return counted;
}
}

uint32_t bank_loss(std::span<const AsmAccess::Source> sources, bool parity) {
  BankHit hit;
  halves(sources,parity,hit);
  return hit.lost;
}

Result<BankReport> find_bank_reads(const AsmProgram& program) {
  BankReport report;
  const auto loops=asm_in_loops(program);
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    auto access=asm_access(in);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    if (!access->banked || access->unit!=AsmUnit::floating) continue;
    BankHit hit{in.line,0,0,loops[i],0,{}};
    if (halves(access->sources,in.base!="csel",hit)) ++report.instructions;
    if (!hit.lost) continue;
    ++(hit.shared.empty() ? report.one_parity : report.collisions);
    (hit.loop ? report.lost_in_loops : report.lost_outside)+=hit.lost;
    report.hits.push_back(std::move(hit));
  }
  return report;
}

Result<std::vector<Finding>> check_banks(const AsmProgram& program, const AsmInfo& info) {
  ZERO_ASSIGN(report,find_bank_reads(program));
  std::vector<Finding> findings;
  // What would clear each, where the program can be followed far enough to say.
  std::optional<BankAdvisor> advisor;
  std::string unfollowed;
  if (!report.hits.empty()) {
    if (auto built=BankAdvisor::build(program,info)) advisor=std::move(*built);
    else unfollowed=built.error().message;
  }
  for (const auto& h:report.hits) {
    const auto what=h.shared.empty() ? std::string("three registers of one parity") : colliding(h.shared);
    std::string advice="; no move looked for: "+unfollowed;
    if (advisor) {
      ZERO_ASSIGN(found,advisor->advise(h.line));
      advice=describe_advice(found);
    }
    findings.push_back({h.line,"banks",AsmLevel::speed,
        std::format("{}{}: {:.2f} clocks a pass{}",what,h.loop ? ", in a loop" : "",h.lost/100.0,advice),0,{}});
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
        "{} in an integer {} in a loop (they lose less than floats do)",colliding(hit.shared),in.base),0,{}});
  }
  return findings;
}
}
