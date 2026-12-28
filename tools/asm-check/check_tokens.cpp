#include "check_tokens.hpp"
#include "asm_cfg.hpp"
#include "asm_flow.hpp"
#include "check_tokens_access.hpp"
#include "check_tokens_route.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <map>
#include <tuple>

namespace zero {
namespace {
struct Step {
  TokenAccess access, sent;
  uint32_t source_waits=0, result_waits=0;   // a bit for each token
  // `sends`: starts an out-of-order instruction; `holds`: and takes a token for it.
  bool sends=false, holds=false, ends=false, fence=false;
  size_t queue=0, function=0;
};
// An open register: the dword, the token, whether the instruction's result or a source, and the instruction.
uint64_t entry(size_t sender, uint32_t unit, uint32_t token, bool result) { return uint64_t(sender)<<32 | unit<<8 | token<<1 | result; }
size_t sender_of(uint64_t e) { return size_t(e>>32); }
uint32_t unit_of(uint64_t e) { return uint32_t(e>>8)&0xFFFF; }
uint32_t token_of(uint64_t e) { return uint32_t(e>>1)&31; }
bool result_of(uint64_t e) { return e&1; }

uint32_t mask(const std::vector<uint32_t>& tokens) {
  uint32_t bits=0;
  for (const uint32_t t:tokens) bits|=1u<<t;
  return bits;
}
bool has(const std::vector<uint32_t>& sorted, uint32_t unit) { return std::ranges::binary_search(sorted,unit); }

// Out-of-order instructions of one unit under one predicate and mask finish reading in order: Intel's compiler puts no
// `.src` wait between them (hasSameFunctionID and WARDepRequired in IGC's SWSB_G4IR.cpp).
std::string_view function_of(const AsmInstruction& in) {
  return in.base.starts_with("send") ? in.opcode : in.base=="math" ? std::string_view("math") : in.base.substr(0,4);
}

Result<std::vector<Step>> steps_of(const AsmProgram& program, TokenNotes& notes) {
  std::vector<Step> steps;
  std::map<std::string,size_t> queues, functions;
  TokenAccess carried;
  for (const auto& in:program.code) {
    Step step;
    auto access=token_access(in,notes);
    if (!access) return failure("line "+std::to_string(in.line)+": "+access.error().message);
    step.access=std::move(*access);
    step.source_waits=mask(in.source_waits);
    step.result_waits=mask(in.result_waits);
    step.ends=in.has_tag("EOT");
    const bool out_of_order=in.base=="send" || in.base=="sendc" || in.base=="math" || in.base=="dpas" || in.base=="dpasw";
    const auto descriptor=asm_descriptor(in);
    step.fence=(in.opcode=="send.slm" || in.opcode=="send.ugm" || in.opcode=="send.tgm") && descriptor && (*descriptor&0x3F)==0x1F;
    const auto function=std::string(function_of(in));
    step.function=functions.try_emplace(function,functions.size()).first->second;
    step.queue=queues.try_emplace(std::format("{}|{}|{}",function,in.predicate,in.lanes),queues.size()).first->second;
    if (out_of_order) {
      // A macro's instructions without a token are waited for by the token of its last one.
      std::vector<uint32_t> written, read;
      std::ranges::set_union(step.access.written,carried.written,std::back_inserter(written));
      std::ranges::set_union(step.access.read,carried.read,std::back_inserter(read));
      if (!in.token && in.has_tag("Atomic")) carried={written,read};
      else {
        step.sent={written,read};
        step.sends=true;
        step.holds=in.token.has_value();
        carried={};
        if (!in.token && !step.ends) notes.insert({in.line,std::format("{} without a token, not checked",in.base)});
      }
    }
    steps.push_back(std::move(step));
  }
  return steps;
}

// A scalar `(W&f)` or `(W&~f)`: the flag's unit and whether it is negated.
std::optional<std::pair<uint32_t,bool>> scalar(const AsmInstruction& in) {
  auto text=in.predicate;
  if (!text.starts_with("W&")) return {};
  text.remove_prefix(2);
  const bool negated=text.starts_with('~');
  if (negated) text.remove_prefix(1);
  if (text.size()!=4 || text[0]!='f' || text[2]!='.') return {};
  return std::pair{uint32_t(text[1]-'0')*2+uint32_t(text[3]-'0'),negated};
}
// The flags an instruction writes, as bits.
uint32_t written_flags(const AsmInstruction& in) {
  uint32_t bits=0;
  if (in.flag.size()>=4) bits|=1u<<(uint32_t(in.flag[1]-'0')*2+uint32_t(in.flag[3]-'0'))%8;
  if (!in.operands.empty() && in.operands[0].file==AsmFile::flag && !in.operands[0].region.empty())
    bits|=1u<<(in.operands[0].reg*2+in.operands[0].sub)%8;
  return bits;
}

// Whether a route from the message to the use waits for the open register: what ends it in the analysis below, but with
// any fence that takes a token for the token's answer.
class Waits {
 public:
  Waits(const AsmProgram& program, const std::vector<Step>& steps) : program_(program), steps_(steps), routes_(program) {
    for (size_t at=0; at<steps.size(); ++at)
      if (steps[at].fence && steps[at].holds) fenced_[*program.code[at].token].push_back(steps[at].function);
  }
  [[nodiscard]] bool on_a_route(uint64_t e, size_t use) const {
    const size_t sender=sender_of(e);
    const uint32_t token=token_of(e);
    return routes_.waited(sender,use,[&](size_t at) {
      const auto& in=program_.code[at];
      const Step& step=steps_[at];
      if (step.result_waits>>token&1 || (step.holds && *in.token==token)) return true;
      if (in.opcode=="sync.bar" && program_.code[sender].opcode=="send.gtwy") return true;
      if (result_of(e)) return false;
      if (step.source_waits>>token&1) return true;
      for (uint32_t t=0; t<32; ++t)
        if (step.result_waits>>t&1 && std::ranges::contains(fenced_[t],steps_[sender].function)) return true;
      return step.sends && steps_[sender].queue==step.queue &&
          (has(step.access.written,unit_of(e)) || (step.holds && has(step.sent.read,unit_of(e))));
    });
  }

 private:
  const AsmProgram& program_;
  const std::vector<Step>& steps_;
  AsmRoutes routes_;
  std::array<std::vector<size_t>,32> fenced_;   // the functions of the fences that take each token
};
}

Result<std::vector<Finding>> check_tokens(const AsmProgram& program, const AsmInfo&) {
  TokenNotes notes;
  ZERO_ASSIGN(steps,steps_of(program,notes));
  std::map<std::pair<size_t,std::string>,uint64_t> hazards;   // (line, message) -> the open register
  std::map<size_t,std::set<std::string>> open_at_end;         // the end message's line -> the loads open there
  std::set<std::pair<size_t,uint32_t>> overwritten;           // (sender, register) of a source that is written while open
  // A node is an instruction with what is known about the flags: at<<16 | known<<8 | values. A scalar predicate on a
  // jmpi or a send fixes its flag on each path until an instruction writes it again, so that a load and its wait
  // skipped under the same flag are not crossed over.
  std::unordered_map<uint64_t,AsmList> states;
  const auto visit=[&](uint64_t node, const AsmList& incoming, const auto& emit) {
    const size_t at=size_t(node>>16);
    const auto& in=program.code[at];
    const Step& step=steps[at];
    // A fence answers only when the thread's earlier messages to that memory are complete, so their sources are read.
    std::vector<size_t> fenced;
    for (const uint64_t e:incoming)
      if (result_of(e) && (step.result_waits>>token_of(e)&1) && steps[sender_of(e)].fence) fenced.push_back(steps[sender_of(e)].function);
    AsmList live;
    std::ranges::copy_if(incoming,std::back_inserter(live),[&](uint64_t e) {
      if (step.result_waits>>token_of(e)&1) return false;
      if (in.opcode=="sync.bar" && program.code[sender_of(e)].opcode=="send.gtwy") return false;
      return result_of(e) || (!(step.source_waits>>token_of(e)&1) && !std::ranges::contains(fenced,steps[sender_of(e)].function));
    });
    uint32_t known=uint32_t(node>>8)&0xFF, values=uint32_t(node)&0xFF;
    known&=~written_flags(in);
    values&=known;

    // One way out: what it fixes, whether the instruction runs, and which successors.
    const auto way=[&](uint32_t fixed, uint32_t value, bool runs, int which) {
      AsmList here=live;
      if (runs) {
        if (step.holds) std::erase_if(here,[&](uint64_t e) { return token_of(e)==*in.token; });
        if (step.sends) {
          // A source overwritten by the same queue is implicitly in order, and that use of it is over.
          std::erase_if(here,[&](uint64_t e) {
            return !result_of(e) && has(step.access.written,unit_of(e)) && steps[sender_of(e)].queue==step.queue;
          });
          // A later send of the same queue that reads the same register has read it after the earlier one, so a wait for
          // the later one covers both.
          if (step.holds) std::erase_if(here,[&](uint64_t e) {
            return !result_of(e) && has(step.sent.read,unit_of(e)) && steps[sender_of(e)].queue==step.queue;
          });
        }
        for (const uint64_t e:here) {
          const uint32_t unit=unit_of(e), reg=unit/8;
          const size_t line=program.code[sender_of(e)].line;
          std::string message;
          if (has(step.access.written,unit)) {
            message=std::format("writes r{}, {} of ${} (line {})",reg,result_of(e) ? "result" : "source",token_of(e),line);
            if (!result_of(e)) overwritten.insert({sender_of(e),reg});
          } else if (result_of(e) && has(step.access.read,unit))
            message=std::format("reads r{}, result of ${} (line {})",reg,token_of(e),line);
          else if (step.ends && !result_of(e) && has(step.access.read,unit))
            // The thread's registers are taken back with it, the end message's own register first.
            message=std::format("ends the thread while r{}, the end message's register, is the source of ${} (line {})",
                reg,token_of(e),line);
          else continue;
          hazards.emplace(std::pair{in.line,std::move(message)},e);
        }
        if (step.ends)
          for (const uint64_t e:here)
            if (result_of(e))
              open_at_end[in.line].insert(std::format("${} (line {})",token_of(e),program.code[sender_of(e)].line));
        if (step.holds) {
          AsmList taken;
          for (const uint32_t u:step.sent.written) taken.push_back(entry(at,u,*in.token,true));
          for (const uint32_t u:step.sent.read) taken.push_back(entry(at,u,*in.token,false));
          std::ranges::sort(taken);
          static_cast<void>(asm_join(here,taken));
        }
        if (step.ends) return;
      }
      auto next=asm_successors(program,at);
      // A join jumps only when no lane is left, which skips the waits on a path no thread takes with a send open.
      if (in.base=="join" && at+1<program.code.size()) next={at+1};
      // A jmpi that holds takes its targets, one that does not goes on.
      if (which>0 && !next.empty()) next.pop_back();
      if (which<0 && !next.empty()) next={next.back()};
      const uint64_t flags=uint64_t(known|fixed)<<8 | ((values&~fixed)|value);
      for (const size_t n:next) emit(uint64_t(n)<<16 | flags,here);
    };
    const auto guard=scalar(in);
    if (!guard || (in.base!="send" && in.base!="sendc" && in.base!="jmpi")) { way(0,0,true,0); return; }
    const auto [flag,negated]=*guard;
    const uint32_t bit=1u<<flag%8;
    for (const bool holds:{true,false}) {
      const bool value=holds!=negated;
      if ((known&bit) && bool(values&bit)!=value) continue;
      if (in.base=="jmpi") way(bit,value ? bit : 0,true,holds ? 1 : -1);
      else way(bit,value ? bit : 0,holds,0);
    }
  };
  if (!program.code.empty()) asm_flow(states,0,AsmList{},visit);

  std::vector<Finding> findings;
  const Waits waits(program,steps);
  for (const auto& [at_message,e]:hazards) {
    const auto& [line,message]=at_message;
    const size_t at=size_t(std::ranges::find(program.code,line,&AsmInstruction::line)-program.code.begin());
    // Where the kernel writes the end message's register first, that write is the finding.
    if (steps[at].ends && !result_of(e) && overwritten.contains({sender_of(e),unit_of(e)/8})) continue;
    const bool error=asm_straight(program,sender_of(e),at) || !waits.on_a_route(e,at);
    findings.push_back({line,"tokens",error ? AsmLevel::error : AsmLevel::warning,message,program.code[sender_of(e)].line,{}});
  }
  // Most are loads ahead that the last round never needs, so no error.
  for (const auto& [line,loads]:open_at_end) {
    std::string list;
    for (const auto& load:loads) list+=(list.empty() ? "" : ", ")+load;
    findings.push_back({line,"tokens",AsmLevel::warning,"ends the thread with a load open: "+list,0,{}});
  }
  for (const auto& [line,message]:notes) findings.push_back({line,"tokens",AsmLevel::report,message,0,{}});
  std::ranges::stable_sort(findings,{},&Finding::line);
  return findings;
}
}
