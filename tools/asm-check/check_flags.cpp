#include "check_flags.hpp"
#include "asm_cfg.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <charconv>
#include <format>

namespace zero {
namespace {
// Bit b of fR.S is bit 32R+16S+b of a mask.
struct State {
  uint64_t set=~uint64_t{0};      // the bits the last write of their flag set, on every way here; all of an unwritten one
  std::array<size_t,4> writer{};  // for each 16-bit flag the line of that write, 0 if there is none
  bool operator==(const State&) const=default;
};
uint64_t bits(uint32_t from, uint32_t count) {
  return from>=64 ? 0 : (count>=64 ? ~uint64_t{0} : (uint64_t{1}<<count)-1)<<from;
}
uint32_t first_bit(std::string_view flag) { return uint32_t(flag[1]-'0')*32+uint32_t(flag[3]-'0')*16; }
uint32_t number_after(std::string_view text, std::string_view key, uint32_t otherwise) {
  const size_t at=text.find(key);
  if (at==text.npos) return otherwise;
  uint32_t value=otherwise;
  std::from_chars(text.data()+at+key.size(),text.data()+text.size(),value);
  return value;
}

uint64_t read_by(const AsmInstruction& in) {
  if (in.predicate_flag.empty()) return 0;
  uint32_t lanes=std::max(in.lanes,1u);
  for (const std::string_view group:{".any",".all"}) lanes=std::max(lanes,number_after(in.predicate,group,0));
  return bits(first_bit(in.predicate_flag)+number_after(in.text,"|M",0),lanes);
}

void write(const AsmInstruction& in, State& state) {
  uint64_t mask=0;
  uint32_t offset=number_after(in.text,"|M",0);
  // `sel` and `csel` take a condition for a minimum or maximum and leave the flag alone.
  if (!in.flag.empty() && in.base!="sel" && in.base!="csel")
    mask=bits(first_bit(in.flag)+offset,std::max(in.lanes,1u));
  else if (!in.operands.empty() && in.operands[0].file==AsmFile::flag) {
    const auto& to=in.operands[0];
    const uint32_t width=asm_type_bytes(to.type)*8;
    mask=bits(to.reg*32+to.sub*width,std::max(in.lanes,1u)*width);
    offset=0;
  }
  // A predicated write and one at a channel offset leave the other bits of the flag as they were.
  const bool whole=in.predicate_flag.empty() && !offset;
  for (uint32_t q=0;q<4;++q) {
    const uint64_t part=mask&bits(q*16,16);
    if (!part) continue;
    if (whole) state.set=(state.set&~bits(q*16,16))|part;
    else state.set|=part;
    if (whole || !state.writer[q]) state.writer[q]=in.line;
  }
}

// What holds on both ways; a flag takes the line of the way that set fewer of its bits.
State meet(const State& a, const State& b) {
  State out=a;
  out.set=a.set&b.set;
  for (uint32_t q=0;q<4;++q)
    if ((a.set&bits(q*16,16))!=(out.set&bits(q*16,16))) out.writer[q]=b.writer[q];
  return out;
}
}

Result<std::vector<Finding>> check_flags(const AsmProgram& program, const AsmInfo&) {
  const size_t count=program.code.size();
  std::vector<State> before(count);
  std::vector<bool> reached(count,false);
  std::vector<size_t> work;
  if (count) { reached[0]=true; work.push_back(0); }
  while (!work.empty()) {
    const size_t at=work.back();
    work.pop_back();
    const auto& in=program.code[at];
    if (in.has_tag("EOT")) continue;
    State after=before[at];
    write(in,after);
    for (const size_t to:asm_successors(program,at)) {
      if (to>=count) continue;
      const State next=reached[to] ? meet(before[to],after) : after;
      if (reached[to] && next==before[to]) continue;
      before[to]=next;
      reached[to]=true;
      work.push_back(to);
    }
  }
  std::vector<Finding> findings;
  for (size_t at=0;at<count;++at) {
    const auto& in=program.code[at];
    const uint64_t read=read_by(in);
    if (!reached[at] || !(read&~before[at].set)) continue;
    const size_t line=before[at].writer[std::min<uint32_t>(uint32_t(std::countr_zero(read))/16,3)];
    findings.push_back({in.line,"flags",AsmLevel::warning,std::format(
        "the predicate reads {} bits of {}, and its last write, at line {}, set only {} of them",std::popcount(read),
        in.predicate_flag,line,std::popcount(read&before[at].set)),line,{}});
  }
  return findings;
}
}
