#include "asm_message.hpp"
#include <array>
#include <bit>
#include <charconv>

namespace zero {
std::optional<AsmMessage> asm_message(const AsmInstruction& in) {
  AsmMessage out;
  if (in.opcode=="send.ugm") out.memory=AsmMemory::ugm;
  else if (in.opcode=="send.slm") out.memory=AsmMemory::slm;
  else if (in.opcode=="send.tgm") out.memory=AsmMemory::tgm;
  else return {};
  // dst address data extended-descriptor descriptor
  if (in.operands.size()!=5) return {};
  auto text=in.operands[4].text;
  if (!text.starts_with("0x")) return {};
  text.remove_prefix(2);
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),out.descriptor,16);
  if (error!=std::errc{} || end!=text.data()+text.size()) return {};
  const uint32_t descriptor=out.descriptor;
  constexpr std::array<uint32_t,4> kAddress{0,2,4,8};
  constexpr std::array<uint32_t,8> kElement{1,2,4,8,1,2,2,0}, kCount{1,2,3,4,8,16,32,64};
  out.code=descriptor&0x3F;
  out.address_bytes=kAddress[(descriptor>>7)&3];
  out.element_bytes=kElement[(descriptor>>9)&7];
  // load_quad and store_quad name their channels in bits 12-15; the rest a vector size and the transpose bit.
  if (out.code==0x02 || out.code==0x06) out.count=uint32_t(std::popcount((descriptor>>12)&0xF));
  else {
    out.count=kCount[(descriptor>>12)&7];
    out.transposed=(descriptor>>15)&1;
  }
  out.response=(descriptor>>20)&0x1F;
  out.payload=(descriptor>>25)&0xF;
  const auto length=in.operands[2].type;
  std::from_chars(length.data(),length.data()+length.size(),out.data);
  return out;
}
}
