#include "check_merge.hpp"
#include "asm_lanes.hpp"
#include "check_merge_walk.hpp"
#include <algorithm>
#include <array>
#include <cstdlib>
#include <format>
#include <string>

namespace zero {
namespace {
constexpr uint32_t kLongest=512, kCacheLine=64, kVector=4;       // elements a lane of a gather
// A thread issues an instruction every 2.6 clocks; a load from L2 or memory takes 150 to 500.
constexpr size_t kAhead=16;

// Alike in everything but the number of elements.
bool alike(const BlockMessage& a, const BlockMessage& b) {
  constexpr uint32_t kSizes=(0x7u<<12) | (0x1Fu<<20) | (0xFu<<25);   // vector size, response and payload lengths
  return a.message.memory==b.message.memory && (a.message.descriptor&~kSizes)==(b.message.descriptor&~kSizes) &&
      a.extended==b.extended;
}
}

Result<std::vector<Finding>> check_merge(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  ZERO_CHECK(walk_blocks(program,[&](const std::vector<BlockMessage>& earlier, const BlockMessage& now) {
    constexpr std::array<uint32_t,8> kCounts{1,2,3,4,8,16,32,64};
    const bool block=now.message.transposed;
    // load_quad and store_quad name channels, and a gather of d8 or d16 takes a dword a lane.
    if (now.prefetch() || (!block && (now.message.code==0x02 || now.message.code==0x06 || now.message.element_bytes<4)))
      return;
    for (const auto& before:earlier) {
      // What the earlier message covers: all of a block, or so many bytes of each lane.
      const uint32_t bytes=block ? before.bytes() : before.message.element_bytes*before.message.count;
      const uint32_t count=before.message.count+now.message.count;
      if (before.message.transposed!=block || before.prefetch() || before.fenced || !alike(before,now) ||
          now.address.origin!=before.address.origin || now.address.offset!=before.address.offset+bytes ||
          bytes+(block ? now.bytes() : now.message.element_bytes*now.message.count)>kLongest ||
          !std::ranges::contains(kCounts,count) ||
          (!block && (count>kVector || now.lanes!=before.lanes || now.predicate!=before.predicate))) continue;
      const bool follows=now.message.load() ? now.into==before.into+before.message.response
          : now.from==before.from+before.message.data;
      if (!follows) continue;
      findings.push_back({now.line,"merge",AsmLevel::speed,
          std::format("this and the message of line {} move neighbouring pieces: one of {} bytes{} does both",before.line,
              bytes+(block ? now.bytes() : now.message.element_bytes*now.message.count),block ? "" : " a lane"),
          before.line,{}});
      return;
    }
  }));
  return findings;
}

Result<std::vector<Finding>> check_reload(const AsmProgram& program, const AsmInfo&) {
  std::vector<Finding> findings;
  ZERO_CHECK(walk_blocks(program,[&](const std::vector<BlockMessage>& earlier, const BlockMessage& now) {
    if (!now.message.load()) return;
    for (const auto& before:earlier)
      if (before.message.store() && !before.fenced && before.message.memory==now.message.memory &&
          before.message.transposed==now.message.transposed && before.bytes()==now.bytes() && before.lanes==now.lanes &&
          before.predicate==now.predicate && before.address==now.address) {
        findings.push_back({now.line,"reload",AsmLevel::speed,
            std::format("loads what line {} has just stored: keep it in registers",before.line),before.line,{}});
        return;
      }
  }));
  return findings;
}

Result<std::vector<Finding>> check_prefetch(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  ZERO_ASSIGN(strides,asm_strides(program,info));
  for (size_t i=0;i<program.code.size();++i) {
    const auto& in=program.code[i];
    const auto message=asm_message(in);
    if (!message || !message->load() || message->response || message->transposed || in.lanes<2 || !strides[i] ||
        strides[i]->scaled || std::abs(strides[i]->step)>=int64_t(kCacheLine)) continue;
    findings.push_back({in.line,"prefetch",AsmLevel::speed,std::format(
        "lanes {} bytes apart prefetch one cache line several times: one block prefetch asks once",strides[i]->step),0,{}});
  }
  ZERO_CHECK(walk_blocks(program,[&](const std::vector<BlockMessage>& earlier, const BlockMessage& now) {
    if (!now.message.load()) return;
    for (const auto& before:earlier) {
      if (!before.prefetch() || before.message.memory!=now.message.memory || before.address.origin!=now.address.origin) continue;
      const int64_t apart=now.address.offset-before.address.offset;
      std::string why;
      if (now.prefetch() && apart>-int64_t(kCacheLine) && apart<int64_t(kCacheLine))
        why=std::format("line {} prefetches the same cache line: once a line is enough",before.line);
      else if (!now.prefetch() && !apart && before.fenced)
        why=std::format("the fence after the prefetch of line {} may flush it before this use",before.line);
      else if (!now.prefetch() && !apart && now.at-before.at<kAhead)
        why=std::format("asked for {} instructions after the prefetch of line {}: too late to hide the latency",
            now.at-before.at,before.line);
      else continue;
      findings.push_back({now.line,"prefetch",AsmLevel::speed,std::move(why),before.line,{}});
      return;
    }
  }));
  return findings;
}
}
