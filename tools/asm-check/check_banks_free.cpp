#include "check_banks_free.hpp"
#include "check_banks.hpp"
#include "check_map.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace {
constexpr size_t kShown=4;           // registers listed for one move
constexpr int32_t kBanks=32;         // registers this far apart share bank group and parity
constexpr uint32_t kElsewhere=256;   // added to a moved register: the same bank, and no register that stays
int32_t residue(int32_t by) { return (by%kBanks+kBanks)%kBanks; }
}

Result<BankAdvisor> BankAdvisor::build(const AsmProgram& program, const AsmInfo& info) {
  ZERO_ASSIGN(states,register_states(program,info.grf));
  // r0 and r1, and three local ids of a word a lane.
  const uint32_t payload=2+(info.local_ids ? 3*((info.simd*2+kRegisterBytes-1)/kRegisterBytes) : 0);
  ZERO_ASSIGN(webs,AsmWebs::build(program,states.reaches,payload));
  BankAdvisor advisor(program,std::move(webs));
  if (!states.unknown.empty())
    advisor.refused_=std::format("line {} has a message whose length is in a register",states.unknown.front());
  for (const std::string& at:states.at) {
    Registers busy;
    for (size_t reg=0;reg<at.size();++reg) busy[reg]=at[reg]!='.';
    advisor.busy_.push_back(busy);
    advisor.grf_=uint32_t(at.size());
  }
  for (const AsmInstruction& in:program.code) {
    ZERO_ASSIGN(access,asm_access(in));
    Reader reader;
    if (access.banked && access.unit==AsmUnit::floating) reader={std::move(access.sources),in.base!="csel",0};
    reader.loses=bank_loss(reader.sources,reader.parity);
    advisor.readers_.push_back(std::move(reader));
  }
  return advisor;
}

// The value that instruction `at` reads in `reg`; its other reads are remembered with it.
size_t BankAdvisor::value(size_t at, uint32_t reg) {
  if (const auto found=known_.find({at,reg});found!=known_.end()) return found->second;
  Value value{webs_.of(at,reg),{},{},{}};
  const size_t index=values_.size();
  known_.emplace(std::pair{at,reg},index);
  for (const AsmWebRegister& one:value.web.registers)
    for (const size_t read:one.reads) {
      known_.try_emplace({read,one.reg},index);
      value.readers.insert(read);
    }
  if (value.web.why.empty()) value.free=free_moves(value.web);
  values_.push_back(std::move(value));
  return index;
}

std::vector<int32_t> BankAdvisor::free_moves(const AsmWeb& web) const {
  std::vector<Registers> taken;      // for each register of the value, what is not free while it lives
  for (const AsmWebRegister& one:web.registers) {
    auto& busy=taken.emplace_back();
    for (size_t at=0;at<one.range.size();++at)
      if (one.range[at]) busy|=busy_[at];
  }
  std::vector<int32_t> out;
  const int32_t grf=int32_t(grf_);
  for (int32_t by=1-grf;by<grf;++by) {
    // A block keeps the parity of its registers, as operands over two registers may ask for it.
    if (!by || (web.registers.size()>1 && by%2)) continue;
    bool fits=true;
    for (size_t i=0;fits && i<taken.size();++i) {
      const int32_t to=int32_t(web.registers[i].reg)+by;
      fits=to>=0 && to<grf && !taken[i][size_t(to)];
    }
    if (fits) out.push_back(by);
  }
  return out;
}

// What the instruction at `at` loses with the values moved.
uint32_t BankAdvisor::loses(size_t at, std::span<const Shift> shifts) const {
  auto sources=readers_[at].sources;
  for (AsmAccess::Source& source:sources)
    for (uint32_t* reg:{&source.first,&source.last})
      for (const Shift& shift:shifts)
        for (const AsmWebRegister& one:shift.value->web.registers)
          if (*reg==one.reg && one.reads.contains(at)) *reg+=kElsewhere+uint32_t(residue(shift.by));
  return bank_loss(sources,readers_[at].parity);
}

bool BankAdvisor::harmless(Value& value, int32_t by) const {
  auto& known=value.harmless[size_t(residue(by))];
  if (!known) {
    const Shift shift{&value,by};
    known=std::ranges::all_of(value.readers,[&](size_t at) { return loses(at,{&shift,1})<=readers_[at].loses; });
  }
  return *known;
}

// Two moves that clear the instruction at `at`.
std::optional<BankTwo> BankAdvisor::two(size_t at, const std::vector<Moved>& moved) const {
  // The free distances of a value, those of one bank together.
  const auto apart=[](const Value& value) {
    std::array<std::vector<int32_t>,kBanks> out;
    for (const int32_t by:value.free) out[size_t(residue(by))].push_back(by);
    return out;
  };
  // Whether the two would land on one register while both live.
  const auto meet=[](const Value& x, int32_t by, const Value& y, int32_t other) {
    for (const AsmWebRegister& p:x.web.registers)
      for (const AsmWebRegister& q:y.web.registers) {
        if (int32_t(p.reg)+by!=int32_t(q.reg)+other) continue;
        for (size_t i=0;i<p.range.size();++i)
          if (p.range[i] && q.range[i]) return true;
      }
    return false;
  };
  for (size_t a=0;a<moved.size();++a)
    for (size_t b=a+1;b<moved.size();++b) {
      const Value &x=values_[moved[a].value], &y=values_[moved[b].value];
      const auto first=apart(x), second=apart(y);
      std::set<size_t> readers=x.readers;
      readers.insert(y.readers.begin(),y.readers.end());
      for (int32_t i=0;i<kBanks;++i)
        for (int32_t j=0;j<kBanks;++j) {
          if (first[size_t(i)].empty() || second[size_t(j)].empty()) continue;
          const std::array<Shift,2> both{{{&x,i},{&y,j}}};
          if (loses(at,both) || !std::ranges::all_of(readers,[&](size_t r) { return loses(r,both)<=readers_[r].loses; }))
            continue;
          for (const int32_t by:first[size_t(i)])
            for (const int32_t other:second[size_t(j)])
              if (!meet(x,by,y,other))
                return BankTwo{moved[a].reg,uint32_t(int32_t(moved[a].reg)+by),moved[b].reg,uint32_t(int32_t(moved[b].reg)+other)};
        }
    }
  return {};
}

Result<BankAdvice> BankAdvisor::advise(size_t line) {
  const auto found=std::ranges::find(program_->code,line,&AsmInstruction::line);
  if (found==program_->code.end()) return failure(std::format("no instruction on line {}",line));
  const size_t at=size_t(found-program_->code.begin());
  std::vector<uint32_t> sources;
  for (const auto& source:readers_[at].sources)
    for (uint32_t reg=source.first;reg<=source.last;++reg)
      if (!std::ranges::contains(sources,reg)) sources.push_back(reg);
  BankAdvice advice;
  std::vector<Moved> moved;
  for (const uint32_t reg:sources) {
    BankMove move{reg,{reg},{},refused_};
    if (refused_.empty()) {
      const size_t index=value(at,reg);
      // A source that an earlier one's value already holds moves with it.
      if (std::ranges::contains(moved,index,&Moved::value)) continue;
      Value& one=values_[index];
      move.why=one.web.why;
      if (move.why.empty()) {
        move.registers.clear();
        for (const AsmWebRegister& member:one.web.registers) move.registers.push_back(member.reg);
        moved.push_back({index,reg});
        std::array<std::optional<bool>,kBanks> clears;
        for (const int32_t by:one.free) {
          auto& clear=clears[size_t(residue(by))];
          if (!clear) {
            const Shift shift{&one,by};
            clear=!loses(at,{&shift,1}) && harmless(one,by);
          }
          if (*clear) move.to.push_back(uint32_t(int32_t(reg)+by));
        }
        if (move.to.empty()) move.why="none free";
      }
    }
    advice.moves.push_back(std::move(move));
  }
  // No one move: two of them, as where all three sources are on one bank.
  if (std::ranges::all_of(advice.moves,[](const BankMove& move) { return move.to.empty(); })) advice.both=two(at,moved);
  return advice;
}

std::string describe_advice(const BankAdvice& advice) {
  // "r4", or "r4 (with r5 r6)".
  const auto name=[](const BankMove& move) {
    std::string out=std::format("r{}",move.reg);
    if (move.registers.size()<2) return out;
    out+=" (with";
    for (const uint32_t reg:move.registers)
      if (reg!=move.reg) out+=std::format(" r{}",reg);
    return out+")";
  };
  std::string moves;
  for (const BankMove& move:advice.moves) {
    if (move.to.empty()) continue;
    moves+=(moves.empty() ? "; clears it: " : ", or ")+name(move)+" ->";
    for (size_t i=0;i<std::min(move.to.size(),kShown);++i) moves+=std::format(" r{}",move.to[i]);
    if (move.to.size()>kShown) moves+=std::format(" (+{})",move.to.size()-kShown);
  }
  if (!moves.empty()) return moves;
  if (advice.both)
    return std::format("; no one move clears it, two do: r{} -> r{} and r{} -> r{}",advice.both->reg,advice.both->to,
        advice.both->second,advice.both->second_to);
  std::string why;
  for (const BankMove& move:advice.moves) why+=(why.empty() ? "" : "; ")+name(move)+": "+move.why;
  return "; no free register clears it ("+why+")";
}
}
