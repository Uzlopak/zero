#include "check_pairs_entry.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>
#include <bit>

namespace zero {
namespace {
uint32_t group_threads(const AsmInfo& info) {
  return info.group ? ((*info.group)[0]*(*info.group)[1]*(*info.group)[2]+info.simd-1)/info.simd : 0;
}
bool paired(const AsmInfo& info) { return info.group && !(group_threads(info)%2); }

// Register r1, r2 or r3 holds the ids along x, y or z. Only when every extent up to that one is a power of two is a
// lane's id a bit field of its linear number 8t + lane, and the pair's bit 3 of that number falls into one dimension.
void local_ids(ThreadUnits& state, const AsmInfo& info, uint32_t reg) {
  uint32_t below=0;
  bool known=paired(info) && info.simd==8;
  for (uint32_t dimension=0;dimension<reg;++dimension) {
    const uint32_t extent=info.group ? (*info.group)[dimension] : 0;
    known=known && std::has_single_bit(extent);
    if (dimension+1<reg && known) below+=std::countr_zero(extent);
  }
  const uint32_t ones=known ? (*info.group)[reg-1]-1 : 0xFFFF, differs=known ? (8u>>below)&ones : 0xFFFF;
  for (uint32_t u=reg*8;u<(reg+1)*8;++u) {
    state.differs[u]=differs|differs<<16;
    state.ones[u]=ones|ones<<16;
  }
}
}

ThreadUnits pair_entry(const AsmProgram& program, const AsmInfo& info) {
  ThreadUnits entry;
  for (const uint32_t u:{kUnitPayload,2u,5u}) entry.taint(u);
  if (paired(info)) {
    entry.differs[2]=0xFFFFFF01;
    entry.ones[2]=0xFFFFFF00|(std::bit_ceil(group_threads(info))-1);
  } else for (const uint32_t u:{1u,6u,7u}) entry.taint(u);
  const bool loads_ids=std::ranges::any_of(program.code,[](const AsmInstruction& in) {
    return std::ranges::any_of(in.operands,[](const AsmOperand& o) {
      return o.file==AsmFile::grf && o.reg==127 && !o.sub && o.region=="0;0" && o.type=="uw";
    });
  });
  if (info.local_ids && !loads_ids) for (uint32_t reg=1;reg<4;++reg) local_ids(entry,info,reg);
  return entry;
}

void pair_loaded_ids(const AsmInstruction& in, const AsmInfo& info, ThreadUnits& state) {
  if (!info.local_ids || in.opcode!="send.dc0" || in.operands.size()<5) return;
  const auto& destination=in.operands[0];
  const auto& address=in.operands[1];
  const auto descriptor=asm_descriptor(in);
  if (!descriptor || destination.file!=AsmFile::grf || !destination.reg || address.file!=AsmFile::grf) return;
  if (!std::ranges::any_of(asm_whole(address.reg,1),[&](uint32_t u) { return state[u]; })) return;
  const uint32_t length=(*descriptor>>20)&31;
  for (uint32_t reg=destination.reg;reg<destination.reg+length && reg<4;++reg) local_ids(state,info,reg);
}
}
