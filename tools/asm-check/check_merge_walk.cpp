#include "check_merge_walk.hpp"
#include "asm_cfg.hpp"
#include "asm_lanes_value.hpp"
#include <unordered_map>

namespace zero {
namespace {
constexpr uint64_t kAtEntry=uint64_t{1}<<32;
using Dwords=std::unordered_map<uint32_t,BlockAddress>;

BlockAddress held(const Dwords& dwords, uint32_t at) {
  const auto found=dwords.find(at);
  return found!=dwords.end() ? found->second : BlockAddress{kAtEntry+at,0};
}

// Of a block the address itself. Of a gather or scatter one value for where each lane starts from, and the offset where
// all lanes have the same; lanes with different ones make a value of their own.
BlockAddress address(const Dwords& dwords, uint32_t reg, const AsmMessage& message) {
  if (message.transposed) return held(dwords,reg*8);
  uint64_t from=0xcbf29ce484222325, apart=0x84222325cbf29ce4;
  const int64_t offset=held(dwords,reg*8).offset;
  bool even=true;
  for (uint32_t d=reg*8;d<(reg+message.payload)*8;++d) {
    const auto one=held(dwords,d);
    from=(from^one.origin)*0x100000001b3;
    apart=(apart^one.origin^(uint64_t(one.offset)<<40))*0x100000001b3;
    even=even && one.offset==offset;
  }
  return even ? BlockAddress{from,offset} : BlockAddress{apart,0};
}
// Whether lane i of the instruction reads dword i of the source, or all lanes the same one.
bool dwordwise(const AsmOperand& from) {
  return from.file==AsmFile::grf && !from.indirect && !from.modifier && asm_type_bytes(from.type)==4 &&
      (from.region=="1;1,0" || from.region=="1;0" || from.region=="0;1,0" || from.region=="0;0" || from.region=="0");
}

// The dwords of a0, kept with those of the registers.
constexpr uint32_t kAddressDword=1u<<24, kAddressDwords=16;

// The address a message goes to is one of its surface: the extended descriptor, and where that is a0, what a0 holds.
BlockAddress on_surface(BlockAddress address, const Dwords& dwords, const AsmOperand& extended) {
  uint64_t mix=0xcbf29ce484222325;
  for (const char c:extended.text) mix=(mix^uint64_t(c))*0x100000001b3;
  if (extended.file==AsmFile::address) {
    const auto surface=held(dwords,kAddressDword+extended.sub);
    mix=(mix^surface.origin^(uint64_t(surface.offset)<<40))*0x100000001b3;
  }
  address.origin=(address.origin^mix)*0x100000001b3;
  return address;
}
// a0 keeps the origin of a register copied into it; any other write makes all of it new.
void follow_address(const AsmInstruction& in, uint64_t at, Dwords& dwords) {
  const auto& to=in.operands[0];
  if (in.base=="mov" && in.operands.size()==2 && in.predicate_flag.empty() && in.lanes==1 && asm_type_bytes(to.type)==4) {
    const auto& from=in.operands[1];
    if (from.file==AsmFile::grf && !from.indirect && !from.modifier && asm_type_bytes(from.type)==4) {
      dwords[kAddressDword+to.sub]=held(dwords,from.reg*8+from.sub);
      return;
    }
  }
  for (uint32_t d=0;d<kAddressDwords;++d) dwords[kAddressDword+d]={at,d};
}

// The dwords an instruction writes: a copy or a constant offset keeps the origin, anything else makes a new one.
Status follow(const AsmInstruction& in, uint64_t at, Dwords& dwords) {
  if (in.operands.empty()) return {};
  const auto& to=in.operands[0];
  if (to.indirect) { dwords.clear(); return {}; }
  if (to.file==AsmFile::address) follow_address(in,at,dwords);
  if (to.file!=AsmFile::grf) return {};
  const bool sends=in.base.starts_with("send") || in.base=="dpas" || in.base=="dpasw";
  if (sends) {
    const auto message=asm_message(in);
    const uint32_t registers=message ? message->response : 16;
    for (uint32_t d=to.reg*8;d<(to.reg+registers)*8;++d) dwords[d]={at,0};
    return {};
  }
  const uint32_t lanes=in.lanes ? in.lanes : 1;
  ZERO_ASSIGN(bytes,asm_operand_bytes(to,lanes,true));
  std::vector<BlockAddress> kept;                       // a lane, where the value is a copy or a constant offset
  if (in.predicate_flag.empty() && asm_type_bytes(to.type)==4 && in.operands.size()>=2 && (lanes==1 || to.region=="1")) {
    const auto& from=in.operands[1];
    int64_t by=0;
    bool follows=in.base=="mov" && in.operands.size()==2;
    if ((in.base=="add" || in.base=="addc") && in.operands.size()==3 && in.operands[2].file==AsmFile::immediate) {
      ZERO_ASSIGN(value,asm_lane_source(in.operands[2],{},1,4));
      if (value.constant) by=*value.constant, follows=true;
    }
    const bool scalar=from.region=="0;1,0" || from.region=="0;0" || from.region=="0";
    if (follows && from.file==AsmFile::grf && !from.indirect && !from.modifier && asm_type_bytes(from.type)==4 &&
        (lanes==1 || dwordwise(from)))
      for (uint32_t lane=0;lane<lanes;++lane) {
        kept.push_back(held(dwords,from.reg*8+from.sub+(scalar ? 0 : lane)));
        kept.back().offset+=by;
      }
  }
  for (const uint32_t byte:bytes) dwords[byte/4]=BlockAddress{at,0};
  for (uint32_t lane=0;lane<kept.size();++lane) dwords[to.reg*8+to.sub+lane]=kept[lane];
  return {};
}
}

Status walk_blocks(const AsmProgram& program,
    const std::function<void(const std::vector<BlockMessage>&,const BlockMessage&)>& seen) {
  constexpr uint32_t kFence=0x1F;
  Dwords dwords;
  std::vector<BlockMessage> earlier;
  const auto drop=[&] { std::erase_if(earlier,[](const BlockMessage& m) { return !m.prefetch(); }); };
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if (i && !asm_straight(program,i-1,i)) { earlier.clear(); dwords.clear(); }
    const auto message=asm_message(in);
    if (in.opcode=="sync.bar" || (message && message->code==kFence))
      for (auto& m:earlier) m.fenced=true;
    else if (message && (message->load() || message->store()) && in.operands[1].file==AsmFile::grf) {
      const auto where=on_surface(address(dwords,in.operands[1].reg,*message),dwords,in.operands[3]);
      const BlockMessage now{i,in.line,*message,where,in.operands[3].text,in.predicate,
          in.lanes,message->load() ? in.operands[0].reg : 0,message->store() ? in.operands[2].reg : 0,false};
      seen(earlier,now);
      // A store may change what an earlier load brought and what an earlier store left.
      if (message->store()) drop();
      earlier.push_back(now);
    } else if (in.base.starts_with("send")) drop();
    ZERO_CHECK(follow(in,i,dwords));
  }
  return {};
}
}
