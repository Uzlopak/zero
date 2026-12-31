#include "asm_uses.hpp"
#include "asm_access.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "asm_message.hpp"
#include "check_tokens_access.hpp"
#include <algorithm>

namespace zero {
namespace {
// The bytes asm_access names, in the dense numbering.
std::vector<uint32_t> slots(const std::vector<uint32_t>& bytes) {
  std::vector<uint32_t> out;
  for (const uint32_t b:bytes) {
    if (b<kSlotFlag) out.push_back(b);
    else if (b>=kAsmFlag && b-kAsmFlag<kSlotAcc-kSlotFlag) out.push_back(kSlotFlag+b-kAsmFlag);
    else if (b>=kAsmAccumulator && b-kAsmAccumulator<kSlotAddress-kSlotAcc) out.push_back(kSlotAcc+b-kAsmAccumulator);
    else if (b>=kAsmAddress && b-kAsmAddress<kSlots-kSlotAddress) out.push_back(kSlotAddress+b-kAsmAddress);
  }
  return out;
}

std::vector<uint32_t> bytes_of(const std::vector<uint32_t>& dwords) {
  std::vector<uint32_t> out;
  for (const uint32_t d:dwords)
    for (uint32_t b=0;b<4;++b) if (d*4+b<kSlotFlag) out.push_back(d*4+b);
  return out;
}

// The instruction with every register source but `keep` taken away.
AsmInstruction only(const AsmInstruction& in, size_t keep, bool destination) {
  AsmInstruction one=in;
  for (size_t o=destination ? 1 : 0;o<one.operands.size();++o)
    if (o!=keep && one.operands[o].file==AsmFile::grf) one.operands[o].file=AsmFile::null;
  return one;
}

// send, dpas: operand by operand, each at the length its message or matrix shape gives it.
Status message_use(const AsmInstruction& in, AsmUse& use) {
  TokenNotes notes;
  ZERO_ASSIGN(written,token_access(only(in,0,false),notes));
  use.writes=bytes_of(written.written);
  const auto message=asm_message(in);
  const bool send=in.base.starts_with("send");
  // A block load writes its elements and no more, other loads only their lanes of each register: the rest is kept.
  if (message && message->load() && !use.writes.empty()) {
    const bool block=message->code==0x00 && message->transposed;
    const uint32_t part=block ? message->count*message->element_bytes
        : std::max(in.lanes,1u)*std::max(message->element_bytes,4u);
    const uint32_t first=use.writes.front(), span=block ? kSlotFlag : (part+31)/32*32;
    if (part) std::erase_if(use.writes,[&](uint32_t byte) { return (byte-first)%span>=part; });
  }
  for (size_t o=1;o<in.operands.size();++o) {
    const AsmOperand& operand=in.operands[o];
    if (operand.file==AsmFile::address) {
      AsmRead read{uint32_t(o),{}};
      for (uint32_t b=0;b<4;++b) read.slots.push_back(kSlotAddress+operand.sub*4+b);
      use.reads.push_back(std::move(read));
    }
    if (operand.file!=AsmFile::grf) continue;
    AsmInstruction one=only(in,o,false);
    one.operands[0].file=AsmFile::null;
    ZERO_ASSIGN(access,token_access(one,notes));
    AsmRead read{uint32_t(o),bytes_of(access.read)};
    // A store of a short block takes only that many bytes, and one lane only its own address and elements.
    if (message) {
      const uint32_t data=message->count*message->element_bytes;
      if (o==2 && message->store() && message->transposed && data<read.slots.size()) read.slots.resize(data);
      if (std::max(in.lanes,1u)==1 && !message->transposed) {
        const uint32_t used=o==1 ? message->address_bytes : data;
        if (used && used<read.slots.size()) read.slots.resize(used);
      }
    }
    use.reads.push_back(std::move(read));
  }
  use.unknown=send && !asm_descriptor(in);
  return {};
}

// Everything else: what asm_access sees, told apart by source.
Status plain_use(const AsmInstruction& in, const AsmAccess& access, AsmUse& use) {
  use.writes=slots(access.writes);
  std::vector<uint32_t> named;
  for (size_t o=1;o<in.operands.size();++o) {
    AsmInstruction one=in;
    one.base="mov";
    one.predicate_flag={};
    one.flag={};
    one.tags.clear();
    one.operands={AsmOperand{},in.operands[o]};
    one.operands[0].file=AsmFile::null;
    ZERO_ASSIGN(source,asm_access(one));
    AsmRead read{uint32_t(o),slots(source.reads)};
    if (read.slots.empty()) continue;
    named.insert(named.end(),read.slots.begin(),read.slots.end());
    use.reads.push_back(std::move(read));
  }
  std::ranges::sort(named);
  AsmRead implicit{kReadImplicit,{}};
  const auto all=slots(access.reads);
  std::ranges::set_difference(all,named,std::back_inserter(implicit.slots));
  if (!implicit.slots.empty()) use.reads.push_back(std::move(implicit));
  return {};
}
}

Result<std::vector<AsmUse>> asm_uses(const AsmProgram& program) {
  std::vector<AsmUse> uses(program.code.size());
  for (size_t i=0;i<program.code.size();++i) {
    const AsmInstruction& in=program.code[i];
    AsmUse& use=uses[i];
    auto access=asm_access(in);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    Status done;
    if (in.base.starts_with("send") || in.base.starts_with("dpas")) done=message_use(in,use);
    else if (!access->opaque && !access->boundary) done=plain_use(in,*access,use);
    if (!done) return failure("line "+std::to_string(in.line)+": "+done.error().message);
    if (auto guard=slots(access->guard);!guard.empty()) use.reads.push_back({kReadGuard,std::move(guard)});
    use.predicated=!in.predicate_flag.empty() && in.base!="sel";
    use.unknown=use.unknown || std::ranges::any_of(in.operands,[](const AsmOperand& o) { return o.indirect; });
  }
  return uses;
}

size_t asm_block_end(const AsmProgram& program, size_t first) {
  size_t last=first;
  while (last+1<program.code.size() && !program.code[last+1].labelled &&
         asm_successors(program,last)==std::vector<size_t>{last+1}) ++last;
  return last;
}

std::vector<AsmSkip> asm_skips(const AsmProgram& program) {
  std::vector<AsmSkip> skips;
  for (size_t at=0;at<program.code.size();++at) {
    const AsmInstruction& in=program.code[at];
    if (in.base!="goto" || in.operands.size()!=2) continue;
    const auto found=program.labels.find(in.operands[1].text);
    if (found==program.labels.end()) continue;
    const size_t target=found->second;
    if (target>at+1 && target<program.code.size()) skips.push_back({at,target,at+1,target-1});
    else if (target<=at && at+1<program.code.size()) skips.push_back({at,at+1,target,at});
  }
  return skips;
}

bool asm_result_read(const AsmProgram& program, const std::vector<AsmUse>& uses, size_t at, size_t except) {
  AsmList brought;
  for (const uint32_t slot:uses[at].writes)
    if (slot<kSlotFlag) brought.push_back(slot);
  if (brought.empty() || at+1>=program.code.size()) return false;
  bool read=false;
  std::unordered_map<uint64_t,AsmList> states;
  asm_flow(states,at+1,brought,[&](uint64_t node, const AsmList& incoming, const auto& emit) {
    const auto held=[&](uint32_t slot) { return std::ranges::binary_search(incoming,slot); };
    const auto& in=program.code[node];
    // An indirect source may name any register.
    for (size_t i=1;i<in.operands.size() && node!=except;++i) read=read || in.operands[i].indirect;
    if (node!=except) for (const auto& source:uses[node].reads) read=read || std::ranges::any_of(source.slots,held);
    AsmList left;
    for (const uint64_t slot:incoming)
      if (uses[node].predicated || !std::ranges::binary_search(uses[node].writes,uint32_t(slot))) left.push_back(slot);
    if (left.empty()) return;
    for (const size_t next:asm_successors(program,node)) emit(next,left);
  });
  return read;
}
}
