#include "check_shuffle.hpp"
#include "asm_cfg.hpp"
#include <format>
#include <set>

namespace zero {
namespace {
constexpr size_t kMany=8;
// A copy that changes where data lies and nothing else.
bool copy(const AsmInstruction& in) {
  if (in.base!="mov" || in.operands.size()!=2 || !in.predicate_flag.empty()) return false;
  const auto &to=in.operands[0], &from=in.operands[1];
  return to.file==AsmFile::grf && from.file==AsmFile::grf && !to.indirect && !from.indirect && !to.modifier &&
      !from.modifier && to.type==from.type && from.region!="0;1,0" && from.region!="0;0" && from.region!="0";
}
}

Result<std::vector<Finding>> check_shuffle(const AsmProgram& program, const AsmInfo&) {
  std::set<size_t> feeding;
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    if ((in.base!="dpas" && in.base!="dpasw") || in.operands.size()!=4) continue;
    // The two inputs of the product; a dpas takes up to eight registers of each.
    for (const size_t operand:{2u,3u}) {
      const uint32_t first=in.operands[operand].reg;
      for (size_t k=i;k-->0 && asm_straight(program,k,i);) {
        const auto& before=program.code[k];
        if (copy(before) && before.operands[0].reg>=first && before.operands[0].reg<first+8) feeding.insert(k);
      }
    }
  }
  std::vector<Finding> findings;
  if (feeding.size()>=kMany)
    findings.push_back({program.code[*feeding.begin()].line,"shuffle",AsmLevel::report,std::format("{} copies only move "
        "data into dpas operands: a message layout or weight order that brings it there saves them; the first here",
        feeding.size()),0,{}});
  return findings;
}
}
