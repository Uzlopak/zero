#include "asm_web.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <array>
#include <tuple>

namespace zero {
namespace {
constexpr size_t kStart=~size_t(0);   // the write that is no instruction: what the thread starts with

// The bytes of each register among `slots`, and the registers they span.
std::map<uint32_t,uint32_t> by_register(const std::vector<uint32_t>& slots) {
  std::map<uint32_t,uint32_t> out;
  for (const uint32_t slot:slots)
    if (slot<kSlotFlag) out[slot/kRegisterBytes]|=1u<<slot%kRegisterBytes;
  return out;
}
}

Result<AsmWebs> AsmWebs::build(const AsmProgram& program, const std::vector<AsmA0Reach>& reaches, uint32_t payload) {
  ZERO_ASSIGN(uses,asm_uses(program));
  AsmWebs webs(program);
  webs.payload_=payload;
  // One operand's registers hang together; `first` and `last` cover those of every operand that touches a register.
  const auto note=[](std::map<size_t,Access>& accesses, size_t at, uint32_t bytes, uint32_t first, uint32_t last) -> Access& {
    auto [found,added]=accesses.try_emplace(at);
    Access& access=found->second;
    access.first=added ? first : std::min(access.first,first);
    access.last=added ? last : std::max(access.last,last);
    access.bytes|=bytes;
    return access;
  };
  for (size_t at=0;at<program.code.size();++at) {
    for (const AsmRead& read:uses[at].reads) {
      const auto registers=by_register(read.slots);
      for (const auto& [reg,bytes]:registers)
        note(webs.registers_[reg].reads,at,bytes,registers.begin()->first,registers.rbegin()->first);
    }
    const auto registers=by_register(uses[at].writes);
    for (const auto& [reg,bytes]:registers) {
      Access& access=note(webs.registers_[reg].writes,at,bytes,registers.begin()->first,registers.rbegin()->first);
      if (!uses[at].predicated) access.kills=true;
    }
  }
  for (const AsmA0Reach& r:reaches)
    for (uint32_t reg=r.first/kRegisterBytes;reg<=r.last/kRegisterBytes;++reg) {
      auto& accesses=r.write ? webs.registers_[reg].writes : webs.registers_[reg].reads;
      note(accesses,r.at,~0u,reg,reg).indirect=true;
    }
  webs.next_.resize(program.code.size());
  for (size_t at=0;at<program.code.size();++at) webs.next_[at]=asm_successors(program,at);
  webs.skips_=asm_skips(program);
  return webs;
}

// Which writes each read can get: each write's bytes are followed until they are written over.
const AsmWebs::Chains& AsmWebs::chains(uint32_t reg) {
  const auto [known,added]=chains_.try_emplace(reg);
  Chains& chains=known->second;
  if (!added) return chains;
  const Register& one=registers_.find(reg)->second;
  const auto follow=[&](size_t write, std::vector<std::pair<size_t,uint32_t>> work) {
    std::vector<uint32_t> seen(next_.size(),0);
    while (!work.empty()) {
      const auto [at,bytes]=work.back();
      work.pop_back();
      const uint32_t fresh=bytes&~seen[at];
      if (!fresh) continue;
      seen[at]|=fresh;
      if (const auto read=one.reads.find(at);read!=one.reads.end() && read->second.bytes&fresh) {
        chains.writes_of[at].insert(write);
        chains.reads_of[write].insert(at);
      }
      uint32_t left=fresh;
      if (const auto over=one.writes.find(at);over!=one.writes.end() && over->second.kills) left&=~over->second.bytes;
      if (left) for (const size_t next:next_[at]) work.push_back({next,left});
    }
  };
  follow(kStart,{{0,~0u}});
  for (const auto& [at,write]:one.writes) {
    std::vector<std::pair<size_t,uint32_t>> work;
    for (const size_t next:next_[at]) work.push_back({next,write.bytes});
    follow(at,std::move(work));
  }
  return chains;
}

// From the writes to the reads, and through the stretches that waiting lanes skip on the way.
std::vector<bool> AsmWebs::range(uint32_t reg, const std::set<size_t>& defs, const std::set<size_t>& uses) const {
  const Register& one=registers_.find(reg)->second;
  const size_t size=next_.size();
  // For each instruction, the bytes any write of it replaces, those the value's writes make and its reads take.
  std::vector<uint32_t> over(size,0), made(size,0), taken(size,0);
  for (const auto& [at,write]:one.writes)
    if (write.kills) over[at]=write.bytes;
  for (const size_t at:defs) made[at]=one.writes.find(at)->second.bytes;
  for (const size_t at:uses) taken[at]=one.reads.find(at)->second.bytes;
  // The bytes that have been written on the way to an instruction, and those that are read from it on.
  std::vector<uint32_t> in(size,0), out(size,0), live_in(size,0), live_out(size,0);
  for (bool again=true;again;) {
    again=false;
    for (size_t at=0;at<size;++at) {
      const uint32_t here=(in[at]&~over[at])|made[at];
      if (here!=out[at]) { out[at]=here; again=true; }
      for (const size_t next:next_[at])
        if ((in[next]|here)!=in[next]) { in[next]|=here; again=true; }
    }
    for (size_t at=size;at-->0;) {
      uint32_t after=0;
      for (const size_t next:next_[at]) after|=live_in[next];
      const uint32_t here=(after&~over[at])|taken[at];
      if (after!=live_out[at] || here!=live_in[at]) { live_out[at]=after; live_in[at]=here; again=true; }
    }
  }
  std::vector<bool> range(size,false);
  for (size_t at=0;at<size;++at) range[at]=made[at] || taken[at] || (in[at]&live_in[at]) || (out[at]&live_out[at]);
  for (const AsmSkip& skip:skips_)
    if (in[skip.arrival]&live_in[skip.arrival])
      for (size_t at=skip.first;at<=skip.last;++at) range[at]=true;
  return range;
}

// A message, math or dpas is not done with its registers until its token is waited for.
void AsmWebs::in_flight(size_t at, bool result, std::vector<bool>& range) const {
  const AsmInstruction& in=program_->code[at];
  if (!in.base.starts_with("send") && in.base!="math" && !in.base.starts_with("dpas")) return;
  const uint32_t token=in.token.value_or(31);   // without one only `sync.allwr` ends it
  std::vector<bool> seen(next_.size(),false);
  std::vector<size_t> work=next_[at];
  while (!work.empty()) {
    const size_t i=work.back();
    work.pop_back();
    const AsmInstruction& later=program_->code[i];
    if (seen[i] || later.token==token || std::ranges::contains(later.result_waits,token) ||
        (!result && std::ranges::contains(later.source_waits,token))) continue;
    seen[i]=true;
    range[i]=true;
    work.insert(work.end(),next_[i].begin(),next_[i].end());
  }
}

AsmWeb AsmWebs::of(size_t at, uint32_t reg) {
  AsmWeb web;
  struct Member { std::set<size_t> defs, uses; };
  std::map<uint32_t,Member> members;
  std::vector<std::tuple<uint32_t,size_t,bool>> work{{reg,at,false}};     // register, instruction, whether it writes
  // The whole value is followed even where it cannot move: the caller remembers all its reads.
  const auto refuse=[&](std::string_view why) { if (web.why.empty()) web.why=why; };
  while (!work.empty()) {
    const auto [r,i,write]=work.back();
    work.pop_back();
    Member& member=members[r];
    if (!(write ? member.defs : member.uses).insert(i).second) continue;
    const auto found=registers_.find(r);
    const Access* access=nullptr;
    if (found!=registers_.end()) {
      const auto& accesses=write ? found->second.writes : found->second.reads;
      if (const auto one=accesses.find(i);one!=accesses.end()) access=&one->second;
    }
    if (!access) { refuse("is not read there"); continue; }
    if (access->indirect) refuse("read or written through a0");
    if (!write && program_->code[i].has_tag("EOT")) refuse("goes out with the end message");
    const Chains& chain=chains(r);
    const auto& others=write ? chain.reads_of : chain.writes_of;
    if (const auto linked=others.find(i);linked!=others.end())
      for (const size_t other:linked->second) {
        if (other!=kStart) work.push_back({r,other,!write});
        // Above the payload an unwritten register holds nothing that the program could want.
        else if (r<payload_) refuse("holds what the thread started with");
      }
    // The registers beside it in the same operand.
    for (uint32_t beside=access->first;beside<=access->last;++beside)
      if (beside!=r) work.push_back({beside,i,write});
  }
  for (const auto& [r,member]:members) {
    AsmWebRegister one{r,{},member.uses};
    if (web.why.empty()) {
      one.range=range(r,member.defs,member.uses);
      for (const size_t i:member.defs) in_flight(i,true,one.range);
      for (const size_t i:member.uses) in_flight(i,false,one.range);
    }
    web.registers.push_back(std::move(one));
  }
  return web;
}
}
