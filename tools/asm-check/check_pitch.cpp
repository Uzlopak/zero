#include "check_pitch.hpp"
#include "asm_lanes_value.hpp"
#include "asm_message.hpp"
#include <algorithm>
#include <format>
#include <map>
#include <set>

namespace zero {
namespace {
constexpr int64_t kLine=64, kPage=4096;
constexpr uint32_t kDeepest=8;

// The last instruction above `at` that writes the first dword of `value`.
Result<std::optional<size_t>> writer(const AsmProgram& program, size_t at, const AsmOperand& value) {
  if (value.file!=AsmFile::grf || value.indirect) return std::optional<size_t>{};
  ZERO_ASSIGN(read,asm_operand_bytes(value,1,false));
  if (read.empty()) return std::optional<size_t>{};
  for (size_t k=at;k-->0;) {
    const auto& in=program.code[k];
    if (in.operands.empty() || in.operands[0].file!=AsmFile::grf || in.base.starts_with("send")) continue;
    ZERO_ASSIGN(written,asm_operand_bytes(in.operands[0],std::max(in.lanes,1u),true));
    if (std::ranges::binary_search(written,read.front())) return std::optional{k};
  }
  return std::optional<size_t>{};
}

Result<std::optional<int64_t>> immediate(const AsmOperand& source) {
  if (source.file!=AsmFile::immediate || asm_floating(source.type)) return std::optional<int64_t>{};
  ZERO_ASSIGN(value,asm_lane_source(source,{},1,4));
  std::optional<int64_t> number;
  if (value.constant) number=*value.constant;
  return number;
}

// The constant steps of an address: the multiplies behind what `value` holds before instruction `at`, each with the
// later shifts applied. Each register leads back to the last instruction above that writes it.
Status steps(const AsmProgram& program, size_t at, const AsmOperand& value, int64_t shift, uint32_t depth,
    std::map<size_t,int64_t>& found, std::set<size_t>& seen) {
  if (depth>kDeepest) return {};
  ZERO_ASSIGN(from,writer(program,at,value));
  if (!from) return {};
  const auto& in=program.code[*from];
  if (!seen.insert(*from).second || asm_floating(in.operands[0].type)) return {};
  const bool multiplies=in.base=="mul" || in.base=="mad";
  // A `mad` adds its first source; only a factor is a step.
  for (size_t i=1;multiplies && i<in.operands.size();++i) {
    if (in.base=="mad" && i==1) continue;
    ZERO_ASSIGN(constant,immediate(in.operands[i]));
    if (constant) found.emplace(*from,*constant<<shift);
  }
  if (in.base=="shl" && in.operands.size()==3) {
    ZERO_ASSIGN(by,immediate(in.operands[2]));
    if (by) shift+=*by&31;
  }
  for (size_t i=1;i<in.operands.size();++i)
    ZERO_CHECK(steps(program,*from,in.operands[i],shift,depth+1,found,seen));
  return {};
}

// An address: the register dword it starts at and the instruction it came from.
using Address=std::pair<size_t,std::optional<size_t>>;
struct Row { size_t message; Address base; int64_t bytes; };

// Where `value`, read before `at`, is another address plus a large power of two.
Status row(const AsmProgram& program, size_t message, size_t at, std::vector<Row>& rows) {
  const auto& in=program.code[at];
  if (in.base!="add" || in.operands.size()!=3) return {};
  for (size_t i=1;i<3;++i) {
    ZERO_ASSIGN(bytes,immediate(in.operands[i]));
    const auto& other=in.operands[3-i];
    if (!bytes || *bytes<kPage || (*bytes&(*bytes-1)) || other.file!=AsmFile::grf) continue;
    if (other.reg==in.operands[0].reg) continue;       // a pointer that moves on
    ZERO_ASSIGN(read,asm_operand_bytes(other,1,false));
    ZERO_ASSIGN(from,writer(program,at,other));
    if (!read.empty()) rows.push_back({message,{read.front(),from},*bytes});
  }
  return {};
}
}

Result<std::vector<Finding>> check_pitch(const AsmProgram& program, const AsmInfo&) {
  std::map<size_t,int64_t> found;                       // the multiply and the bytes it steps by
  std::set<size_t> seen;
  std::set<Address> read;                               // by block messages
  std::vector<Row> rows;
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    if (!message || message->memory!=AsmMemory::ugm || !message->transposed ||
        int64_t(message->element_bytes)*message->count<kLine) continue;
    auto address=program.code[i].operands[1];
    address.type="ud";                                  // a send's source names its length there
    ZERO_CHECK(steps(program,i,address,0,0,found,seen));
    ZERO_ASSIGN(bytes,asm_operand_bytes(address,1,false));
    ZERO_ASSIGN(from,writer(program,i,address));
    if (bytes.empty()) continue;
    read.emplace(bytes.front(),from);
    if (from) ZERO_CHECK(row(program,i,*from,rows));
  }
  std::vector<Finding> findings;
  for (const auto& [at,bytes]:found)
    if (bytes>=kLine && bytes%kLine)
      findings.push_back({program.code[at].line,"pitch",AsmLevel::report,
          std::format("an address of block messages steps by {} bytes, no multiple of 64: pieces straddle cache lines",
              bytes),0,{}});
  for (const auto& [at,base,bytes]:rows)
    if (read.contains(base))
      findings.push_back({program.code[at].line,"pitch",AsmLevel::report,
          std::format("block messages {} bytes apart, a large power of two: rows that far apart share cache sets",bytes),
          0,{}});
  return findings;
}
}
