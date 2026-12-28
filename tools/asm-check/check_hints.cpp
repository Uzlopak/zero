#include "check_hints.hpp"
#include "asm_cfg.hpp"
#include "asm_message.hpp"
#include <algorithm>
#include <format>
#include <unordered_set>

namespace zero {
namespace {
constexpr size_t kTiny=30, kProduct=32;
constexpr uint32_t kFence=0x1F;

std::vector<Finding> one(std::string_view rule, size_t line, std::string message) {
  return {{line,rule,AsmLevel::report,std::move(message),0,{}}};
}
}

Result<std::vector<Finding>> check_cache(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  size_t count=0, first=0;
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    // Bits 17-19 of the descriptor.
    if (!looped[i] || !message || message->memory!=AsmMemory::ugm || !(message->load() || message->store()) ||
        ((message->descriptor>>17)&7)) continue;
    if (!count++) first=program.code[i].line;
  }
  if (!count) return std::vector<Finding>{};
  return one("cache",first,std::format("{} global messages in loops take the default cache setting",count));
}

Result<std::vector<Finding>> check_exact_math(const AsmProgram& program, const AsmInfo&) {
  for (const auto& in:program.code)
    if (in.opcode=="math.invm" || in.opcode=="math.rsqtm" || in.base=="madm")
      return one("exactmath",in.line,"correctly rounded division or root: math.inv or math.rsqt is faster, at other bits");
  return std::vector<Finding>{};
}

Result<std::vector<Finding>> check_matrix(const AsmProgram& program, const AsmInfo& info) {
  const auto dpas=std::ranges::find_if(program.code,[](const AsmInstruction& in) {
    return in.base=="dpas" || in.base=="dpasw";
  });
  if (dpas!=program.code.end())
    return info.grf==128 ? one("matrix",dpas->line,"a matrix-unit kernel with 128 registers: 256 keep more tiles loaded")
        : std::vector<Finding>{};
  const auto looped=asm_in_loops(program);
  size_t count=0, first=0;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const bool scalar=std::ranges::any_of(in.operands,[](const AsmOperand& o) {
      return o.file==AsmFile::grf && (o.region=="0" || o.region=="0;0" || o.region=="0;1,0");
    });
    if (!looped[i] || in.base!="mad" || !scalar) continue;
    if (!count++) first=in.line;
  }
  if (count<kProduct) return std::vector<Finding>{};
  return one("matrix",first,std::format("{} multiply-adds by a scalar in loops: a matrix product for the matrix unit",count));
}

Result<std::vector<Finding>> check_passes(const AsmProgram& program, const AsmInfo&) {
  const auto dpas=std::ranges::find_if(program.code,[](const AsmInstruction& in) {
    return in.base=="dpas" || in.base=="dpasw";
  });
  if (dpas==program.code.end()) return std::vector<Finding>{};
  // r0.6 and r0.7 are the group ids along y and z, in r0 or a copy of it.
  std::unordered_set<uint32_t> headers{0};
  bool second=false;
  for (const auto& in:program.code) {
    if (in.base=="mov" && in.lanes==8 && in.operands.size()==2 && in.operands[0].file==AsmFile::grf &&
        in.operands[1].file==AsmFile::grf && headers.contains(in.operands[1].reg) && !in.operands[1].sub &&
        in.operands[1].region!="0;1,0") {
      headers.insert(in.operands[0].reg);
      continue;
    }
    for (size_t i=1;i<in.operands.size();++i) {
      const auto& o=in.operands[i];
      if (o.file!=AsmFile::grf || !headers.contains(o.reg) || asm_type_bytes(o.type)!=4) continue;
      if (o.sub==7) return std::vector<Finding>{};
      second|=o.sub==6;
    }
  }
  if (!second) return std::vector<Finding>{};
  return one("passes",dpas->line,
      "a matrix kernel with a two-dimensional grid: inputs past the L2 are read again, a third dimension takes them in passes");
}

Result<std::vector<Finding>> check_fences(const AsmProgram& program, const AsmInfo&) {
  const auto looped=asm_in_loops(program);
  size_t count=0, first=0;
  for (size_t i=0;i<program.code.size();++i) {
    const auto message=asm_message(program.code[i]);
    if (!looped[i] || !message || message->memory!=AsmMemory::ugm || message->code!=kFence) continue;
    if (!count++) first=program.code[i].line;
  }
  if (!count) return std::vector<Finding>{};
  return one("fence",first,std::format("{} fences on global memory in loops: each waits for the writes before it",count));
}

Result<std::vector<Finding>> check_tiny(const AsmProgram& program, const AsmInfo&) {
  if (program.code.empty() || program.code.size()>kTiny || std::ranges::contains(asm_in_loops(program),true))
    return std::vector<Finding>{};
  return one("tiny",program.code.front().line,
      std::format("a kernel of {} instructions: starting it costs more than it does, fuse it",program.code.size()));
}
}
