#include "check_affine.hpp"
#include "asm_cfg.hpp"
#include "check_thread.hpp"
#include "check_tokens_access.hpp"
#include <map>

namespace zero {
namespace {
struct Loop { size_t head=0, tail=0; std::vector<uint32_t> written; };

AffineRegisters entry(const AsmProgram& program, const AsmInfo& info) {
  AffineRegisters registers(kAffineValues);
  for (uint32_t d=0;d<kAffineDwords;++d) registers[d]=affine_unknown(7,d);
  // r0.2 holds the thread number, r0.3 and r0.5 are each thread's own too.
  registers[2]=Affine{0,0,0,AffineKind::header};
  registers[3]=registers[5]=std::nullopt;
  if (asm_loads_ids(program)) registers[127*8]=Affine{0,0,0,AffineKind::header};
  else if (info.local_ids)
    for (uint32_t d=8;d<32;++d) registers[d]=Affine{0,0,0,AffineKind::ids};
  return registers;
}
// Where two ways bring different values that all threads have alike, a new such value stands for both.
void join(AffineRegisters& into, const AffineRegisters& from, size_t at) {
  for (size_t d=0;d<into.size();++d) {
    if (into[d]==from[d]) continue;
    if (!into[d] || !from[d] || !into[d]->uniform() || !from[d]->uniform()) { into[d]=std::nullopt; continue; }
    into[d]=affine_unknown(at+13,d);
    into[d]->joined=true;
  }
}

// The registers each jump back spans writes: what they hold behind the loop is not what the first round left.
Result<std::vector<Loop>> loops(const AsmProgram& program) {
  std::vector<Loop> found;
  TokenNotes notes;
  for (size_t tail=0;tail<program.code.size();++tail)
    for (const size_t head:asm_successors(program,tail)) {
      if (head>tail) continue;
      Loop loop{head,tail,{}};
      for (size_t i=head;i<=tail;++i) {
        ZERO_ASSIGN(access,token_access(program.code[i],notes));
        for (const uint32_t unit:access.written) if (unit<kAffineDwords) loop.written.push_back(unit);
      }
      found.push_back(std::move(loop));
    }
  return found;
}

// The address of each lane of a message, or nothing.
std::vector<Affine> addresses(const AsmInstruction& in, const AsmMessage& message, const AffineRegisters& registers) {
  std::vector<Affine> lanes;
  const auto& from=in.operands[1];
  if (from.file!=AsmFile::grf || (message.address_bytes!=4 && message.address_bytes!=8)) return lanes;
  for (uint32_t lane=0;lane<(message.transposed ? 1u : in.lanes);++lane) {
    const uint32_t d=from.reg*8+lane*message.address_bytes/4;   // a 64-bit address by its low dword
    if (d>=kAffineDwords || !registers[d] || registers[d]->kind!=AffineKind::plain) return {};
    lanes.push_back(*registers[d]);
  }
  return lanes;
}

// What a message brings. What all threads load from one address they have alike; local memory and atomics they may not.
void answer(const AsmInstruction& in, size_t at, const AsmInfo& info, AffineRegisters& registers) {
  if (in.operands.size()!=5 || in.operands[0].file!=AsmFile::grf) return;
  const auto descriptor=asm_descriptor(in);
  const uint32_t first=in.operands[0].reg*8, end=first+(descriptor ? (*descriptor>>20)&31 : 0)*8;
  const auto message=asm_message(in);
  const auto& from=in.operands[1];
  AffineValue address;
  // A block message to stateless memory takes its address from dword 2 of a header.
  if (const uint32_t d=from.reg*8+(in.opcode=="send.dc0" ? 2 : 0); from.file==AsmFile::grf && d<kAffineDwords)
    address=registers[d];
  const bool alike=in.opcode!="send.slm" && (!message || message->load()) && address && address->uniform();
  // The local ids, loaded from a place for each thread.
  const bool ids=info.local_ids && in.opcode=="send.dc0" && address && !address->uniform();
  for (uint32_t d=first;d<(descriptor ? end : kAffineDwords) && d<kAffineDwords;++d) {
    affine_clear(registers,d);
    if (ids && d>=8 && d<32) registers[d]=Affine{0,0,0,AffineKind::ids};
    else if (alike) registers[d]=affine_unknown(at+11,d);
  }
}
}

uint64_t affine_mix(uint64_t a, uint64_t b) {
  a^=b+0x9e3779b97f4a7c15+(a<<6)+(a>>2);
  return a*0xff51afd7ed558ccd;
}
Affine affine_unknown(uint64_t a, uint64_t b) { return {affine_mix(a,b)|1,0,0,AffineKind::plain}; }
void affine_clear(AffineRegisters& registers, uint32_t d) {
  if (d>=kAffineDwords) return;
  registers[d]=std::nullopt;
  registers[kAffineDwords+2*d]=std::nullopt;
  registers[kAffineDwords+2*d+1]=std::nullopt;
}

Result<AffineFacts> asm_thread_facts(const AsmProgram& program, const AsmInfo& info) {
  AffineFacts found;
  found.addresses.resize(program.code.size());
  found.compared.resize(program.code.size());
  if (program.code.empty()) return found;
  ZERO_ASSIGN(spans,loops(program));
  std::map<size_t,AffineRegisters> waiting;             // what jumps bring to the instructions ahead
  std::optional<AffineRegisters> current=entry(program,info);
  for (size_t i=0;i<program.code.size();++i) {
    if (const auto met=waiting.find(i);met!=waiting.end()) {
      if (current) join(*current,met->second,i); else current=std::move(met->second);
      waiting.erase(met);
    }
    if (!current) continue;
    const auto& in=program.code[i];
    if (const auto message=asm_message(in)) found.addresses[i]=addresses(in,*message,*current);
    // Also an `and` that sets a flag: the low bits of a thread number say which threads go on.
    if (in.base=="cmp" || in.base=="cmpn" || (in.base=="and" && !in.flag.empty())) {
      ZERO_ASSIGN(values,affine_compared(in,info,*current));
      found.compared[i]=std::move(values);
    }
    if (in.base=="send" || in.base=="sendc") answer(in,i,info,*current);
    else ZERO_CHECK(affine_step(in,i,info,*current));
    std::optional<AffineRegisters> fallen;
    for (const size_t next:asm_successors(program,i)) {
      if (next<=i) continue;
      AffineRegisters out=*current;
      for (const auto& loop:spans)
        if (i>=loop.head && i<=loop.tail && (next<loop.head || next>loop.tail))
          for (const uint32_t d:loop.written) affine_clear(out,d);
      if (next==i+1) fallen=std::move(out);
      else if (const auto [at,added]=waiting.try_emplace(next,out);!added) join(at->second,out,next);
    }
    current=std::move(fallen);
  }
  return found;
}
}
