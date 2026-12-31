#include "check_map.hpp"
#include "asm_a0.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_uses.hpp"
#include <algorithm>
#include <bitset>
#include <format>
#include <map>

namespace zero {
namespace {
using Bytes=std::bitset<kSlotFlag>;   // of the register file
constexpr std::string_view kStates=".avusl";

Bytes after(const AsmProgram& program, const std::vector<Bytes>& live, size_t i) {
  Bytes out;
  for (const size_t n:asm_successors(program,i)) out|=live[n];
  return out;
}

// The bytes whose value is used later, at each instruction. In a stretch a lane may have skipped, what that lane still
// reads where it waits counts too.
std::vector<Bytes> live_bytes(const AsmProgram& program, const std::vector<AsmUse>& uses) {
  std::vector<Bytes> live(program.code.size());
  for (bool again=true;again;) {
    again=false;
    for (size_t i=program.code.size();i-->0;) {
      Bytes here=after(program,live,i);
      if (!uses[i].predicated)
        for (const uint32_t s:uses[i].writes) if (s<kSlotFlag) here.reset(s);
      for (const AsmRead& read:uses[i].reads)
        for (const uint32_t s:read.slots) if (s<kSlotFlag) here.set(s);
      if (here!=live[i]) { live[i]=here; again=true; }
    }
  }
  std::vector<Bytes> held=live;
  for (size_t i=0;i<program.code.size();++i) held[i]|=after(program,live,i);
  for (const AsmSkip& skip:asm_skips(program))
    for (size_t i=skip.first;i<=skip.last;++i) held[i]|=live[skip.arrival];
  return held;
}

// The bytes that hold something at each instruction: written on some way there, its own writes among them.
std::vector<Bytes> written_bytes(const AsmProgram& program, const std::vector<AsmUse>& uses,
    const std::vector<AsmA0Reach>& reaches) {
  std::vector<Bytes> own(program.code.size()), before(program.code.size());
  for (size_t i=0;i<program.code.size();++i)
    for (const uint32_t s:uses[i].writes) if (s<kSlotFlag) own[i].set(s);
  for (const AsmA0Reach& r:reaches)
    if (r.write) for (uint32_t b=r.first;b<=r.last;++b) own[r.at].set(b);
  for (bool again=true;again;) {
    again=false;
    for (size_t i=0;i<program.code.size();++i) {
      const Bytes out=before[i]|own[i];
      for (const size_t n:asm_successors(program,i))
        if (const Bytes joined=before[n]|out;joined!=before[n]) { before[n]=joined; again=true; }
    }
  }
  for (size_t i=0;i<program.code.size();++i) before[i]|=own[i];
  return before;
}

// An open register of a message, math or dpas: which, the token, and whether it is written.
uint64_t entry(uint32_t reg, uint32_t token, bool result) { return reg<<8 | token<<1 | uint32_t(result); }

// For each instruction, what is still open when it has made its own waits.
std::vector<AsmList> open_registers(const AsmProgram& program, const std::vector<AsmUse>& uses) {
  std::vector<AsmList> open(program.code.size());
  if (program.code.empty()) return open;
  std::unordered_map<uint64_t,AsmList> states;
  asm_flow(states,0,AsmList{},[&](uint64_t at, const AsmList& incoming, const auto& emit) {
    const AsmInstruction& in=program.code[at];
    AsmList state=incoming;
    std::erase_if(state,[&](uint64_t e) {
      const uint32_t token=uint32_t(e>>1)&31;
      return std::ranges::contains(in.result_waits,token) || (in.token==token) ||
          (!(e&1) && std::ranges::contains(in.source_waits,token));
    });
    open[at]=state;
    const bool send=in.base.starts_with("send") && !in.has_tag("EOT");
    if (in.token || send) {
      AsmList own;
      const uint32_t token=in.token.value_or(31);   // without one only `sync.allwr` ends it
      // The instructions of a macro have no token: its last one stands for them.
      size_t first=at;
      while (first && !program.code[first-1].token && program.code[first-1].has_tag("Atomic")) --first;
      for (size_t i=first;i<=at;++i) {
        for (const uint32_t s:uses[i].writes) if (s<kSlotFlag) own.push_back(entry(s/32,token,true));
        for (const AsmRead& read:uses[i].reads)
          for (const uint32_t s:read.slots) if (s<kSlotFlag) own.push_back(entry(s/32,token,false));
      }
      std::ranges::sort(own);
      own.erase(std::ranges::unique(own).begin(),own.end());
      static_cast<void>(asm_join(state,own));
    }
    for (const size_t n:asm_successors(program,size_t(at))) emit(n,state);
  });
  return open;
}

std::string bank_list(const std::string& state, char what) {
  std::string out;
  for (size_t r=0;r<state.size();++r) if (state[r]==what) out+=std::format(" r{}({})",r,(r/2)%16);
  return out;
}

// For each token a line with its registers, neighbours as one range. `open` is sorted by register.
std::string by_token(const std::vector<std::pair<uint32_t,uint32_t>>& open) {
  std::map<uint32_t,std::vector<uint32_t>> tokens;
  for (const auto& [reg,token]:open) tokens[token].push_back(reg);
  std::string out;
  for (const auto& [token,registers]:tokens) {
    out+=std::format("  ${}:",token);
    for (size_t first=0,next=0;first<registers.size();first=next) {
      for (next=first+1;next<registers.size() && registers[next]==registers[next-1]+1;++next) {}
      out+=std::format(" r{}",registers[first]);
      if (next>first+1) out+=std::format("-{}",registers[next-1]);
    }
    out+='\n';
  }
  return out;
}
}

Result<RegisterStates> register_states(const AsmProgram& program, uint32_t grf) {
  ZERO_ASSIGN(uses,asm_uses(program));
  const uint32_t registers=std::min(grf,kSlotFlag/32);
  RegisterStates states{std::vector<std::string>(program.code.size(),std::string(registers,'.')),{},{},{}};
  const auto held=live_bytes(program,uses);
  // The same again with what a0 reads counted as read: what that adds, no line names.
  ZERO_ASSIGN(reaches,asm_a0_reaches(program,registers));
  auto through=uses;
  for (const AsmA0Reach& r:reaches) {
    if (r.write) continue;
    AsmRead read{r.operand,{}};
    for (uint32_t b=r.first;b<=r.last;++b) read.slots.push_back(b);
    through[r.at].reads.push_back(std::move(read));
  }
  const auto held_a0=live_bytes(program,through);
  const auto written=written_bytes(program,uses,reaches);
  const auto open=open_registers(program,uses);
  states.open.resize(program.code.size());
  for (size_t i=0;i<program.code.size();++i) {
    const auto mark=[&](uint32_t reg, char what) {
      if (reg<registers && kStates.find(what)>kStates.find(states.at[i][reg])) states.at[i][reg]=what;
    };
    if (uses[i].unknown && program.code[i].base.starts_with("send")) states.unknown.push_back(program.code[i].line);
    for (uint32_t s=0;s<kSlotFlag;++s) if (held[i][s]) mark(s/32,'v');
    for (const uint32_t s:uses[i].writes) if (s<kSlotFlag) mark(s/32,'u');
    for (const AsmRead& read:uses[i].reads)
      for (const uint32_t s:read.slots) if (s<kSlotFlag) mark(s/32,'u');
    for (const uint64_t e:open[i]) {
      const uint32_t reg=uint32_t(e>>8);
      mark(reg,e&1 ? 'l' : 's');
      if (e&1) states.open[i].push_back({reg,uint32_t(e>>1)&31});
    }
    const Bytes only=held_a0[i]&written[i]&~held[i];
    for (uint32_t s=0;s<kSlotFlag;++s) if (only[s]) mark(s/32,'a');
    for (const AsmA0Reach& r:reaches)
      if (r.at==i && r.write) for (uint32_t reg=r.first/32;reg<=r.last/32;++reg) mark(reg,'a');
  }
  states.reaches=std::move(reaches);
  return states;
}

Result<RegisterMap> register_map(const AsmProgram& program, uint32_t grf, size_t first, size_t last) {
  ZERO_ASSIGN(states,register_states(program,grf));
  RegisterMap map{first,last,std::string(std::min(grf,kSlotFlag/32),'.'),{},std::move(states.unknown),{}};
  bool found=false;
  for (size_t i=0;i<program.code.size();++i) {
    const size_t line=program.code[i].line;
    if (line<first || line>last) continue;
    found=true;
    for (size_t reg=0;reg<map.state.size();++reg)
      if (kStates.find(states.at[i][reg])>kStates.find(map.state[reg])) map.state[reg]=states.at[i][reg];
    map.open.insert(map.open.end(),states.open[i].begin(),states.open[i].end());
  }
  if (!found) return failure(std::format("no instruction on lines {}-{}",first,last));
  std::ranges::sort(map.open);
  map.open.erase(std::ranges::unique(map.open).begin(),map.open.end());
  // The accesses behind the marks: the writes on these lines, and the reads of anything marked.
  for (const AsmA0Reach& r:states.reaches) {
    const size_t line=program.code[r.at].line;
    if (r.write && (line<first || line>last)) continue;
    const MapA0Access access{line,r.first/32,r.last/32};
    bool marked=false;
    for (uint32_t reg=access.first;reg<=access.last && reg<map.state.size();++reg) marked=marked || map.state[reg]=='a';
    if (marked && !std::ranges::contains(map.a0,access)) map.a0.push_back(access);
  }
  return map;
}

std::string describe_map(const RegisterMap& map) {
  std::string out=std::format("lines {}-{}:  . holds nothing  a only a0 may use it  v holds a value used later"
      "  u read or written here  s a message may still read it  l a load may still write it\n",map.first,map.last);
  for (size_t r=0;r<map.state.size();r+=16)
    out+=std::format("r{:<4}{} {}\n",r,map.state.substr(r,8),r+8<map.state.size() ? map.state.substr(r+8,8) : "");
  out+="free, with its bank:"+bank_list(map.state,'.')+'\n';
  if (!map.open.empty()) out+="a load or math may still write, by token:\n"+by_token(map.open);
  if (!map.a0.empty()) {
    out+="named by no line here, but only a0 may use them; read the accesses before taking one:"+
        bank_list(map.state,'a')+'\n';
    std::map<std::pair<uint32_t,uint32_t>,std::vector<size_t>> ranges;
    for (const MapA0Access& a:map.a0) ranges[{a.first,a.last}].push_back(a.line);
    for (const auto& [range,lines]:ranges) {
      out+=std::format("  r{}",range.first);
      if (range.second>range.first) out+=std::format("-{}",range.second);
      out+=':';
      for (const size_t line:lines) out+=std::format(" {}",line);
      out+='\n';
    }
  }
  if (!map.unknown.empty()) {
    out+="messages with their length in a register are not counted, on lines:";
    for (const size_t line:map.unknown) out+=std::format(" {}",line);
    out+='\n';
  }
  return out;
}
}
