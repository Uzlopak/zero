#include "asm_program.hpp"
#include "asm_empty.hpp"
#include <array>

namespace zero {
namespace {
bool space(char c) { return c==' ' || c=='\t' || c=='\r'; }
bool digit(char c) { return c>='0' && c<='9'; }
std::string_view trim(std::string_view s) {
  while (!s.empty() && space(s.front())) s.remove_prefix(1);
  while (!s.empty() && space(s.back())) s.remove_suffix(1);
  return s;
}
std::string_view word(std::string_view& s) {
  s=trim(s);
  const auto end=size_t(std::ranges::find_if(s,space)-s.begin());
  const auto w=s.substr(0,end);
  s.remove_prefix(end);
  return w;
}
bool named(std::string_view s) {
  return !s.empty() && !digit(s[0]) && std::ranges::all_of(s,[](char c) {
    return digit(c) || (c>='a' && c<='z') || (c>='A' && c<='Z') || c=='_';
  });
}

// The words between the braces: waits, tokens and options.
Status tags_of(std::string_view tags, AsmInstruction& out) {
  constexpr std::array<std::string_view,10> kOptions{"Compacted","ExBSO","Atomic","EOT","AccWrEn","NoPreempt","Serialize",
      "Breakpoint","NoMask","NoSrcDepSet"};
  for (auto rest=tags;!rest.empty();) {
    const auto comma=std::min(rest.find(','),rest.size());
    const auto tag=trim(rest.substr(0,comma));
    rest.remove_prefix(std::min(comma+1,rest.size()));
    const size_t at=tag.find('@');
    if (at<=1 && tag.size()==at+2 && digit(tag[at+1]) && (!at || std::string_view("AFILM").contains(tag[0]))) {
      if (!out.wait.distance) out.wait={at ? tag[0] : '\0',uint32_t(tag[at+1]-'0')};
      ++out.distances;
    } else if (tag.starts_with('$')) {
      ++out.token_tags;
      const size_t dot=std::min(tag.find('.'),tag.size());
      ZERO_ASSIGN(token,parse_number<uint32_t>(tag.substr(1,dot-1),"token"));
      const auto half=tag.substr(dot);
      if (token>31) return failure("token "+std::string(tag));
      if (half.empty()) out.token=token;
      else if (half==".src") out.source_waits.push_back(token);
      else if (half==".dst") out.result_waits.push_back(token);
      else return failure("token "+std::string(tag));
    } else if (std::ranges::contains(kOptions,tag)) out.tags.push_back(tag);
    else return failure("unknown option {"+std::string(tag)+"}");
  }
  return {};
}

// The tokens a `sync.allrd` or `sync.allwr` waits for: the list `($0,$2)` taken off the text, or all of them.
Status sync_tokens(std::string_view& text, AsmInstruction& out) {
  auto& waits=out.opcode=="sync.allrd" ? out.source_waits : out.result_waits;
  if (!text.starts_with('(')) {
    for (uint32_t token=0;token<32;++token) waits.push_back(token);
    return {};
  }
  const size_t close=text.find(')');
  if (close==text.npos) return failure("open token list");
  for (auto rest=text.substr(1,close-1);!rest.empty();) {
    const size_t comma=std::min(rest.find(','),rest.size());
    const auto name=trim(rest.substr(0,comma));
    rest.remove_prefix(std::min(comma+1,rest.size()));
    if (!name.starts_with('$')) return failure("token list");
    ZERO_ASSIGN(token,parse_number<uint32_t>(name.substr(1),"token"));
    if (token>31) return failure("token "+std::string(name));
    waits.push_back(token);
  }
  text=trim(text.substr(close+1));
  return {};
}

// `check-ok(rule): reason` in a comment.
Status mark_of(std::string_view comment, size_t line, std::vector<AsmMark>& marks) {
  const size_t at=comment.find("check-ok");
  if (at==comment.npos) return {};
  auto rest=comment.substr(at+8);
  const size_t close=rest.find(')');
  if (!rest.starts_with('(') || close==rest.npos || !rest.substr(close+1).starts_with(':')) return failure("check-ok(rule): reason");
  const auto reason=trim(rest.substr(close+2));
  if (reason.empty()) return failure("a mark without a reason");
  marks.push_back({line,trim(rest.substr(1,close-1)),reason});
  return {};
}

// `[(predicate)] opcode [(n|Mm)] [(cond)fN.N] operands [{tags}]`.
Result<AsmInstruction> instruction(std::string_view text) {
  AsmInstruction out;
  out.text=text;
  if (text.ends_with('}')) {
    const size_t open=text.rfind('{');
    if (open==text.npos) return failure("tags without a start");
    ZERO_CHECK(tags_of(text.substr(open+1,text.size()-open-2),out));
    text=trim(text.substr(0,open));
  }
  if (text.starts_with('(')) {
    const size_t close=text.find(')');
    if (close==text.npos) return failure("open predicate");
    out.predicate=text.substr(1,close-1);
    if (const size_t flag=out.predicate.find('f');flag!=out.predicate.npos) out.predicate_flag=out.predicate.substr(flag,4);
    else if (out.predicate!="W") return failure("predicate ("+std::string(out.predicate)+")");
    text=trim(text.substr(close+1));
  }
  out.opcode=word(text);
  out.base=out.opcode.substr(0,out.opcode.find('.'));
  if (out.opcode.empty() || !(out.opcode[0]>='a' && out.opcode[0]<='z')) return failure("not an instruction: "+std::string(out.text));
  text=trim(text);
  if (text.starts_with('(') && !text.starts_with("(abs)") && !text.starts_with("(sat)")) {
    const size_t close=text.find(')'), bar=text.find("|M");
    if (close!=text.npos && bar<close) {
      ZERO_ASSIGN(lanes,parse_number<uint32_t>(text.substr(1,bar-1),"lanes"));
      out.lanes=lanes;
      text=trim(text.substr(close+1));
    }
  }
  if (!out.lanes && out.base!="sync" && out.base!="nop" && out.base!="illegal" && out.base!="jmpi" && out.base!="ret")
    return failure("no execution size: "+std::string(out.text));
  constexpr std::array<std::string_view,6> kSyncs{"sync.nop","sync.allrd","sync.allwr","sync.bar","sync.host","sync.fence"};
  if (out.base=="sync" && !std::ranges::contains(kSyncs,out.opcode)) return failure("no sync "+std::string(out.opcode));
  if (out.opcode=="sync.allrd" || out.opcode=="sync.allwr") ZERO_CHECK(sync_tokens(text,out));
  if (text.starts_with('(') && !text.starts_with("(abs)") && !text.starts_with("(sat)")) {
    const auto condition=word(text);
    const size_t close=condition.find(')');
    out.flag=condition.substr(std::min(close,condition.size()-1)+1);
    if (close==condition.npos || out.flag.size()!=4 || out.flag[0]!='f' || !digit(out.flag[1]) || out.flag[2]!='.' ||
        !digit(out.flag[3])) return failure("condition "+std::string(condition));
    out.condition=condition.substr(0,close+1);
  }
  for (auto operand=word(text);!operand.empty();operand=word(text)) {
    ZERO_ASSIGN(parsed,parse_asm_operand(operand));
    // Only jumps name labels: elsewhere such a word is two words run together, as `null r5` is in `nullr5`.
    if (parsed.file==AsmFile::label && !asm_branch(out.base)) return failure("unknown operand "+std::string(operand));
    out.operands.push_back(parsed);
  }
  return out;
}

Status labels_exist(const AsmProgram& program) {
  for (const AsmInstruction& in:program.code)
    for (const AsmOperand& o:in.operands)
      if (o.file==AsmFile::label && !program.labels.contains(o.text))
        return failure("line "+std::to_string(in.line)+": no label "+std::string(o.text));
  return {};
}
}

bool asm_branch(std::string_view base) {
  constexpr std::array<std::string_view,16> kBranches{"jmpi","goto","join","if","else","endif","while","break","cont","call",
      "calla","ret","brd","brc","halt","switchj"};
  return std::ranges::contains(kBranches,base);
}

Result<AsmProgram> parse_asm(std::string_view text) {
  AsmProgram program;
  bool labelled=false;
  for (size_t number=1;!text.empty();++number) {
    const size_t end=std::min(text.find('\n'),text.size());
    const auto whole=text.substr(0,end);
    text.remove_prefix(std::min(end+1,text.size()));
    program.lines.push_back(whole);
    const size_t slashes=whole.find("//");
    const auto line=trim(whole.substr(0,slashes));
    const auto fail=[&](const Error& error) { return failure("line "+std::to_string(number)+": "+error.message); };
    if (slashes!=whole.npos)
      if (auto marked=mark_of(whole.substr(slashes+2),number,program.marks);!marked) return fail(marked.error());
    if (line.empty()) continue;
    if (line.ends_with(':') && named(line.substr(0,line.size()-1))) {
      program.labels.emplace(line.substr(0,line.size()-1),program.code.size());
      program.label_lines.push_back(number);
      labelled=true;
      continue;
    }
    auto parsed=instruction(line);
    if (!parsed) return fail(parsed.error());
    parsed->line=number;
    parsed->labelled=labelled;
    labelled=false;
    program.code.push_back(std::move(*parsed));
  }
  ZERO_CHECK(labels_exist(program));
  program.may_arrive_empty=asm_may_arrive_empty(program);
  return program;
}
}
