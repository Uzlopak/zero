#include "asm_values.hpp"
#include "asm_cfg.hpp"
#include "asm_logic.hpp"
#include "check_tokens_counters.hpp"
#include <algorithm>
#include <array>
#include <format>
#include <ranges>
#include <set>

namespace zero {
std::optional<uint32_t> asm_sum_constant(const AsmOperand& o) {
  const auto value=asm_immediate(o);
  const bool sign=o.type=="d" || o.type=="w";
  if (!value || (!sign && (o.modifier || (o.type!="ud" && o.type!="uw")))) return {};
  if (o.type=="w") return uint32_t(int32_t(int16_t(uint16_t(*value))));
  return o.type=="uw" ? uint32_t(uint16_t(*value)) : uint32_t(*value);
}

bool asm_integer_sum(const AsmInstruction& in) {
  const auto integer=[](std::string_view type) { return type=="d" || type=="ud" || type=="w" || type=="uw"; };
  if (!((in.base=="add" && in.operands.size()==3) || (in.base=="add3" && in.operands.size()==4))) return false;
  if (!in.condition.empty() || !in.flag.empty() || in.has_tag("AccWrEn")) return false;
  const AsmOperand& to=in.operands[0];
  if (to.file!=AsmFile::grf || to.indirect || to.modifier || !integer(to.type)) return false;
  return std::ranges::all_of(in.operands.begin()+1,in.operands.end(),[&](const AsmOperand& o) {
    if (o.file==AsmFile::immediate) return asm_sum_constant(o).has_value();
    return o.file==AsmFile::grf && !o.indirect && (!o.modifier || o.modifier=='-') && integer(o.type) &&
        asm_type_bytes(o.type)<=asm_type_bytes(to.type);
  });
}

std::string asm_shape(const AsmInstruction& in) {
  std::string out=std::format("{}|{}|{}|{}{}{}",in.opcode,in.lanes,in.condition,in.predicate.starts_with("W"),
      in.has_tag("EOT"),in.has_tag("AccWrEn"));
  for (const AsmOperand& o:in.operands) {
    // An accumulator holds an FP32 value as a register does, so it is one for the value's sake; other types are wider there.
    const AsmFile file=o.file==AsmFile::acc && o.type=="f" ? AsmFile::grf : o.file;
    out+=std::format("|{},{},{},{},{}",int(file),o.indirect,o.modifier ? o.modifier : ' ',o.type,o.region);
    if (o.indirect || o.file==AsmFile::immediate || o.file==AsmFile::special || o.file==AsmFile::null) out+=o.text;
  }
  return out;
}

namespace {
using State=std::vector<uint32_t>;                    // a node for each slot
using Lanes=std::vector<std::vector<uint32_t>>;       // the slots of each lane

// The register or accumulator bytes each lane of an operand takes; nothing for one read another way.
Result<Lanes> lane_slots(const AsmOperand& o, uint32_t lanes, bool destination) {
  if (o.indirect || (o.file!=AsmFile::grf && o.file!=AsmFile::acc)) return Lanes{};
  ZERO_ASSIGN(elements,asm_region_elements(o.region,lanes,destination));
  const uint32_t size=asm_type_bytes(o.type);
  const uint32_t base=(o.file==AsmFile::acc ? kSlotAcc : 0)+o.reg*kRegisterBytes+o.sub*size;
  const uint32_t end=o.file==AsmFile::acc ? kSlotAddress : kSlotFlag;
  Lanes out;
  for (const uint32_t e:elements) {
    out.emplace_back();
    for (uint32_t b=0;b<size;++b) out.back().push_back(base+e*size+b);
    if (out.back().back()>=end) return Lanes{};
  }
  return out;
}

std::string constant(std::string_view type, std::string_view text, uint32_t byte) {
  return std::format("const|{}|{}|{}",type,text,byte);
}

class Flow {
 public:
  Flow(const AsmValueFlow& flow, AsmGraph& graph) : flow_(flow), graph_(graph), made_(flow.program.code.size()) {}

  State start() {
    State state(kSlots);
    for (uint32_t s=0;s<kSlots;++s) state[s]=graph_.add(AsmNodeKind::op,"start|"+std::to_string(s),{},0);
    return state;
  }

  // What a skipped `(W)` instruction wrote in its own time can have reached the registers, or not.
  void may(size_t i, State& state) {
    const AsmUse& use=flow_.uses[i];
    for (size_t k=0;k<made_[i].size();++k) {
      uint32_t& at=state[use.writes[k]];
      at=graph_.add(AsmNodeKind::either,"may",{made_[i][k],at},flow_.program.code[i].line);
    }
  }

  Status step(size_t i, State& state) {
    const AsmInstruction& in=flow_.program.code[i];
    const AsmUse& use=flow_.uses[i];
    if (use.writes.empty()) return {};
    auto& made=made_[i];
    made.clear();
    if (flow_.effect[i]!=kAsmNoEffect) {
      for (size_t k=0;k<use.writes.size();++k)
        made.push_back(graph_.add(AsmNodeKind::op,std::format("effect|{}|{}",flow_.effect[i],k),{},in.line));
    } else if (flow_.copy[i]) {
      for (size_t k=0;k<use.writes.size();++k) made.push_back(state[use.reads[0].slots[k]]);
    } else if (constant_move(in)) {
      const uint32_t size=asm_type_bytes(in.operands[0].type);
      for (size_t k=0;k<use.writes.size();++k)
        made.push_back(graph_.add(AsmNodeKind::op,
            constant(in.operands[0].type,in.operands[1].text,uint32_t(k)%size),{},in.line));
    } else {
      ZERO_ASSIGN(chosen,choose(in,use,state,made));
      if (!chosen) { ZERO_ASSIGN(bitwise,logic(in,use,state,made)); chosen=bitwise; }
      if (!chosen) { ZERO_ASSIGN(added,sum(in,use,state,made)); chosen=added; }
      if (!chosen) compute(in,use,state,made);
    }
    write(in,use,state,made);
    return {};
  }

 private:
  // A vector immediate gives its lanes different values.
  static bool constant_move(const AsmInstruction& in) {
    if (in.base!="mov" || in.operands.size()!=2 || !in.flag.empty()) return false;
    const AsmOperand &to=in.operands[0], &from=in.operands[1];
    return to.file==AsmFile::grf && !to.indirect && from.file==AsmFile::immediate && from.type!="v" &&
        from.type!="uv" && from.type!="vf";
  }

  // A sel, lane by lane: a minimum or maximum of floats, or a choice by the predicate. False for every other instruction.
  Result<bool> choose(const AsmInstruction& in, const AsmUse& use, const State& state, std::vector<uint32_t>& made) {
    if (in.base!="sel" || in.operands.size()!=3) return false;
    const AsmOperand& to=in.operands[0];
    const bool larger=in.condition=="(ge)", smaller=in.condition=="(lt)" || in.condition=="(l)";
    // Only :f was probed for what a sel does with NaNs; another type's stays an instruction of its own.
    const bool least=(larger || smaller) && in.predicate_flag.empty() && to.type=="f";
    const bool picked=in.condition.empty() && !in.predicate_flag.empty();
    if ((!least && !picked) || to.modifier) return false;
    ZERO_ASSIGN(out,lane_slots(to,in.lanes,true));
    std::array<Lanes,2> sources;
    for (size_t s=0;s<2;++s) {
      const AsmOperand& from=in.operands[s+1];
      if (from.type!=to.type || (picked && from.modifier)) return false;
      if (from.file==AsmFile::immediate) continue;
      ZERO_ASSIGN(found,lane_slots(from,in.lanes,false));
      if (found.size()!=out.size()) return false;
      sources[s]=std::move(found);
    }
    std::map<uint32_t,uint32_t> bytes;                // by slot
    const uint32_t size=asm_type_bytes(to.type);
    const uint32_t guard=picked ? flags(in,use,state) : 0;
    for (size_t lane=0;lane<out.size();++lane) {
      std::array<std::vector<uint32_t>,2> value;
      for (size_t s=0;s<2;++s) {
        const AsmOperand& from=in.operands[s+1];
        for (uint32_t b=0;b<size;++b)
          value[s].push_back(from.file==AsmFile::immediate
              ? graph_.add(AsmNodeKind::op,constant(to.type,from.text,b),{},in.line) : state[sources[s][lane][b]]);
      }
      if (picked) {
        for (uint32_t b=0;b<size;++b)
          bytes[out[lane][b]]=graph_.add(AsmNodeKind::either,predicate(in),{guard,value[0][b],value[1][b]},in.line);
        continue;
      }
      std::vector<uint32_t> elements;
      for (size_t s=0;s<2;++s) {
        const char modifier=in.operands[s+1].modifier;
        const std::string name=modifier=='a' ? "element|abs" : modifier ? std::format("element|{}",modifier) : "element";
        elements.push_back(graph_.add(AsmNodeKind::op,name,std::move(value[s]),in.line));
      }
      const uint32_t both=graph_.add(AsmNodeKind::maximum,
          std::format("{}|{}|{}",larger ? "max" : "min",to.type,in.predicate.starts_with("W")),std::move(elements),in.line);
      for (uint32_t b=0;b<size;++b)
        bytes[out[lane][b]]=graph_.add(AsmNodeKind::op,"byte|"+std::to_string(b),{both},in.line);
    }
    if (bytes.size()!=use.writes.size() || !std::ranges::equal(bytes | std::views::keys,use.writes)) return false;
    for (const auto& [slot,node]:bytes) made.push_back(node);
    return true;
  }

  // A bitwise instruction, byte by byte, so that a `bfn` is the `and`s and `or`s it does. False for every other one.
  Result<bool> logic(const AsmInstruction& in, const AsmUse& use, const State& state, std::vector<uint32_t>& made) {
    ZERO_ASSIGN(found,asm_logic(in));
    if (!found || !std::ranges::equal(found->bytes,use.writes,{},&AsmLogicByte::slot)) return false;
    const std::string name=in.predicate.starts_with("W") ? "logic|W" : "logic";
    for (const AsmLogicByte& byte:found->bytes) {
      std::vector<uint32_t> inputs;
      for (uint32_t i=0;i<found->inputs;++i)
        inputs.push_back(byte.from[i]>=0 ? state[size_t(byte.from[i])]
            : graph_.add(AsmNodeKind::op,"const-byte|"+std::to_string(-1-byte.from[i]),{},in.line));
      made.push_back(graph_.add(AsmNodeKind::logic,name,std::move(inputs),in.line,found->table));
    }
    return true;
  }

  // An integer add, lane by lane: one sum of its terms, so that two `add`s and the `add3` that does both are one value.
  Result<bool> sum(const AsmInstruction& in, const AsmUse& use, const State& state, std::vector<uint32_t>& made) {
    if (!asm_integer_sum(in)) return false;
    const AsmOperand& to=in.operands[0];
    ZERO_ASSIGN(out,lane_slots(to,in.lanes,true));
    std::vector<Lanes> sources(in.operands.size()-1);
    for (size_t s=0;s<sources.size();++s) {
      if (in.operands[s+1].file==AsmFile::immediate) continue;
      ZERO_ASSIGN(found,lane_slots(in.operands[s+1],in.lanes,false));
      if (found.size()!=out.size()) return false;
      sources[s]=std::move(found);
    }
    const uint32_t size=asm_type_bytes(to.type);
    const std::string name=std::format("sum|{}|{}",size,in.predicate.starts_with("W"));
    std::map<uint32_t,uint32_t> bytes;                // by slot
    for (size_t lane=0;lane<out.size();++lane) {
      std::vector<uint32_t> terms;
      for (size_t s=0;s<sources.size();++s) {
        const AsmOperand& from=in.operands[s+1];
        if (from.file==AsmFile::immediate) {
          terms.push_back(graph_.add(AsmNodeKind::op,"constant|"+std::to_string(*asm_sum_constant(from)),{},in.line));
          continue;
        }
        // A narrower term is extended by its sign, so its type is part of it.
        std::string element="element";
        if (from.modifier) element+="|-";
        if (asm_type_bytes(from.type)<size) element+="|"+std::string(from.type);
        std::vector<uint32_t> value;
        for (const uint32_t slot:sources[s][lane]) value.push_back(state[slot]);
        terms.push_back(graph_.add(AsmNodeKind::op,element,std::move(value),in.line));
      }
      const uint32_t all=graph_.add(AsmNodeKind::sum,name,std::move(terms),in.line);
      for (uint32_t b=0;b<size;++b)
        bytes[out[lane][b]]=graph_.add(AsmNodeKind::op,"byte|"+std::to_string(b),{all},in.line);
    }
    if (bytes.size()!=use.writes.size() || !std::ranges::equal(bytes | std::views::keys,use.writes)) return false;
    for (const auto& [slot,node]:bytes) made.push_back(node);
    return true;
  }

  // Everything else: each byte written is its own part of one result of all the bytes read.
  void compute(const AsmInstruction& in, const AsmUse& use, const State& state, std::vector<uint32_t>& made) {
    std::string name="op|"+asm_shape(in);
    std::vector<uint32_t> inputs;
    for (const AsmRead& read:use.reads) {
      if (read.operand==kReadGuard && in.base!="sel") continue;
      name+=std::format("|{}:{}",read.operand,read.slots.size());
      for (const uint32_t slot:read.slots) inputs.push_back(state[slot]);
    }
    const uint32_t result=graph_.add(AsmNodeKind::op,name,std::move(inputs),in.line);
    for (size_t k=0;k<use.writes.size();++k)
      made.push_back(graph_.add(AsmNodeKind::op,"out|"+std::to_string(k),{result},in.line));
  }

  uint32_t flags(const AsmInstruction& in, const AsmUse& use, const State& state) {
    std::vector<uint32_t> inputs;
    for (const AsmRead& read:use.reads)
      if (read.operand==kReadGuard)
        for (const uint32_t slot:read.slots) inputs.push_back(state[slot]);
    return graph_.add(AsmNodeKind::op,"flags",std::move(inputs),in.line);
  }

  // The predicate without the flag it names.
  static std::string predicate(const AsmInstruction& in) {
    std::string out(in.predicate);
    if (const size_t at=out.find(in.predicate_flag);!in.predicate_flag.empty() && at!=out.npos)
      out.erase(at,in.predicate_flag.size());
    return "if|"+out;
  }

  // Lanes without the predicate keep the old value.
  void write(const AsmInstruction& in, const AsmUse& use, State& state, const std::vector<uint32_t>& made) {
    const uint32_t guard=use.predicated ? flags(in,use,state) : 0;
    for (size_t k=0;k<made.size();++k) {
      uint32_t& at=state[use.writes[k]];
      at=use.predicated ? graph_.add(AsmNodeKind::either,predicate(in),{guard,made[k],at},in.line) : made[k];
    }
  }

  const AsmValueFlow& flow_;
  AsmGraph& graph_;
  std::vector<std::vector<uint32_t>> made_;           // what each instruction wrote, before its predicate
};

struct Edge { size_t from=0; const AsmSkip* skip=nullptr; };
}

Result<std::vector<std::map<uint32_t,std::vector<uint32_t>>>> asm_source_values(const AsmValueFlow& flow, size_t effects,
    AsmGraph& graph) {
  std::vector<std::map<uint32_t,std::vector<uint32_t>>> sources(effects);
  const AsmProgram& program=flow.program;
  if (program.code.empty()) return sources;
  std::set<size_t> firsts{0};
  for (std::vector<size_t> pending{0};!pending.empty();) {
    const size_t first=pending.back();
    pending.pop_back();
    for (const size_t next:asm_lane_successors(program,asm_block_end(program,first)))
      if (firsts.insert(next).second) pending.push_back(next);
  }
  const std::vector<size_t> blocks(firsts.begin(),firsts.end());
  const auto skips=asm_skips(program);
  std::vector<std::vector<Edge>> into(blocks.size());
  std::set<uint32_t> written;
  for (size_t b=0;b<blocks.size();++b) {
    const size_t last=asm_block_end(program,blocks[b]);
    for (size_t i=blocks[b];i<=last;++i) written.insert(flow.uses[i].writes.begin(),flow.uses[i].writes.end());
    for (const size_t next:asm_lane_successors(program,last)) {
      Edge edge{b,nullptr};
      for (const AsmSkip& skip:skips) if (skip.branch==last && skip.arrival==next) edge.skip=&skip;
      into[size_t(std::ranges::lower_bound(blocks,next)-blocks.begin())].push_back(edge);
    }
  }

  Flow values(flow,graph);
  const State start=values.start();
  std::vector<State> exit(blocks.size());
  std::vector<State> merged(blocks.size());           // the phis of the blocks that need them
  // A block where ways meet is named by the effects before it, which two programs share, and not by its place among the
  // blocks: a line moved to before a loop makes a block of its own there.
  std::map<size_t,size_t> met;                        // the merges seen behind each count of effects
  size_t behind=0, counted=0;
  for (size_t b=0;b<blocks.size();++b) {
    const bool direct=b && into[b].size()==1 && into[b][0].from<b && !into[b][0].skip;
    State state=direct ? exit[into[b][0].from] : start;
    for (;counted<blocks[b];++counted) behind+=flow.effect[counted]!=kAsmNoEffect;
    if (!direct && !into[b].empty()) {
      const std::string name=std::format("phi|{}|{}",behind,met[behind]++);
      for (const uint32_t s:written)
        state[s]=graph.add(AsmNodeKind::phi,name,b ? std::vector<uint32_t>{}
            : std::vector<uint32_t>{start[s]},0);
      merged[b]=state;
    }
    for (size_t i=blocks[b];i<=asm_block_end(program,blocks[b]);++i) {
      if (flow.effect[i]!=kAsmNoEffect)
        for (const AsmRead& read:flow.uses[i].reads) {
          auto& had=sources[flow.effect[i]][read.operand];
          for (const uint32_t slot:read.slots) had.push_back(state[slot]);
        }
      ZERO_CHECK(values.step(i,state));
    }
    exit[b]=std::move(state);
  }
  // The ways into a block, once every block has run.
  for (size_t b=0;b<blocks.size();++b) {
    if (merged[b].empty()) continue;
    for (const Edge& edge:into[b]) {
      State out=exit[edge.from];
      if (edge.skip)
        for (size_t i=edge.skip->first;i<=edge.skip->last;++i)
          if (program.code[i].predicate.starts_with("W")) values.may(i,out);
      for (const uint32_t s:written) graph.extend(merged[b][s],out[s]);
    }
  }
  return sources;
}
}
