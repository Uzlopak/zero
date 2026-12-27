#include "asm_line.hpp"
#include <algorithm>
#include <array>
#include <cctype>
#include <span>

namespace zero {
namespace {
constexpr uint32_t kRegisterBytes=32;

bool space(char c) { return c==' ' || c=='\t' || c=='\r'; }
bool digit(char c) { return c>='0' && c<='9'; }
std::string_view trim(std::string_view s) {
  while (!s.empty() && space(s.front())) s.remove_prefix(1);
  while (!s.empty() && space(s.back())) s.remove_suffix(1);
  return s;
}
std::string_view word(std::string_view& s) {
  s=trim(s);
  const auto end=std::ranges::find_if(s,space)-s.begin();
  const auto w=s.substr(0,size_t(end));
  s.remove_prefix(size_t(end));
  return w;
}
template<size_t N> bool among(std::string_view s, const std::array<std::string_view,N>& names) { return std::ranges::contains(names,s); }

uint32_t type_bytes(std::string_view type) {
  if (among(type,std::array<std::string_view,2>{"ub","b"})) return 1;
  if (among(type,std::array<std::string_view,4>{"uw","w","hf","bf"})) return 2;
  if (among(type,std::array<std::string_view,3>{"uq","q","df"})) return 8;
  return 4;
}
bool wide(std::string_view type) { return type_bytes(type)==8; }
bool floating(std::string_view type) { return among(type,std::array<std::string_view,4>{"f","hf","bf","vf"}); }

// `X@n` among the tags of the last braces; the first one counts.
AsmWait wait_of(std::string_view tags) {
  while (!tags.empty()) {
    const auto comma=std::min(tags.find(','),tags.size());
    const auto tag=trim(tags.substr(0,comma));
    tags.remove_prefix(std::min(comma+1,tags.size()));
    const size_t at=tag.find('@');
    if (at>1 || tag.size()!=at+2 || !digit(tag[at+1])) continue;
    if (at==0 || std::string_view("AFIL").contains(tag[0])) return {at ? tag[0] : '\0',uint32_t(tag[at+1]-'0')};
  }
  return {};
}

// Byte offsets an operand touches, from its region: `v;w,h` and `v;h` for a source, a stride alone for both.
Result<std::vector<uint32_t>> offsets(std::string_view region, uint32_t lanes, bool destination) {
  std::array<uint32_t,3> part{};
  size_t count=0;
  for (auto rest=region;!rest.empty();) {
    const auto end=std::min(rest.find_first_of(";,"),rest.size());
    if (count==3) return failure("region <"+std::string(region)+">");
    ZERO_ASSIGN(number,parse_number<uint32_t>(rest.substr(0,end),"region"));
    part[count++]=number;
    rest.remove_prefix(std::min(end+1,rest.size()));
  }
  uint32_t vertical=0, width=1, stride=0;
  if (count<2) {
    stride=count ? part[0] : destination;
    vertical=stride;
  } else if (count==2) {
    vertical=part[0]; stride=part[1];
    width=stride && vertical ? std::max(1u,vertical/stride) : vertical ? 1 : lanes;
  } else {
    vertical=part[0]; width=part[1]; stride=part[2];
    if (!width) return failure("region <"+std::string(region)+">");
  }
  std::vector<uint32_t> result(lanes);
  for (uint32_t i=0;i<lanes;++i) result[i]=i/width*vertical+i%width*stride;
  return result;
}

// Adds the bytes of `[-~(abs)]rN.S<region>:type`. Anything but a direct register adds nothing.
Status add_operand(std::string_view text, uint32_t lanes, bool destination, std::vector<uint32_t>& bytes) {
  while (!text.empty() && (text[0]=='-' || text[0]=='~')) text.remove_prefix(1);
  if (text.size()<2 || text[0]!='r' || !digit(text[1])) return {};
  text.remove_prefix(1);
  const auto number=[&]() {
    size_t end=0;
    while (end<text.size() && digit(text[end])) ++end;
    const auto digits=text.substr(0,end);
    text.remove_prefix(end);
    return parse_number<uint32_t>(digits,"register");
  };
  ZERO_ASSIGN(reg,number());
  uint32_t sub=0;
  if (text.starts_with('.')) { text.remove_prefix(1); ZERO_ASSIGN(n,number()); sub=n; }
  std::string_view region;
  if (text.starts_with('<')) {
    const size_t end=text.find('>');
    if (end==text.npos) return failure("open region");
    region=text.substr(1,end-1);
    text.remove_prefix(end+1);
  }
  if (!text.empty() && text[0]!=':') return failure("operand ends in "+std::string(text));
  const uint32_t size=type_bytes(text.empty() ? text : text.substr(1));
  ZERO_ASSIGN(lane,offsets(region,lanes,destination));
  for (const uint32_t o:lane) for (uint32_t b=0;b<size;++b) bytes.push_back(reg*kRegisterBytes+(sub+o)*size+b);
  return {};
}

std::string without_modifiers(std::string_view text) {
  std::string s(text);
  for (const std::string_view m:{"(sat)","(abs)"})
    for (size_t at=s.find(m);at!=s.npos;at=s.find(m)) s.erase(at,m.size());
  return s;
}

void unique(std::vector<uint32_t>& v) {
  std::ranges::sort(v);
  const auto extra=std::ranges::unique(v);
  v.erase(extra.begin(),extra.end());
}
}

Result<AsmLine> parse_asm_line(std::string_view text) {
  AsmLine line;
  text=trim(text.substr(0,text.find("//")));
  if (text.empty()) return line;
  if (text.ends_with(':') && text.find(' ')==text.npos) { line.kind=AsmKind::boundary; return line; }
  if (text.ends_with('}')) {
    const size_t open=text.rfind('{');
    if (open==text.npos) return failure("tags without a start");
    line.wait=wait_of(text.substr(open+1,text.size()-open-2));
    text=trim(text.substr(0,open));
  }
  if (text.starts_with('(')) text=trim(text.substr(std::min(text.find(')'),text.size()-1)+1));
  auto rest=text;
  const auto op=word(rest);
  if (among(op.substr(0,op.find('.')),std::array<std::string_view,8>{"jmpi","goto","join","while","if","else","endif","illegal"})) {
    line.kind=AsmKind::boundary;
    return line;
  }
  line.kind=AsmKind::opaque;
  if (op=="nop" || op.starts_with("sync.") || op.starts_with("send") || op.starts_with("dpas")) return line;
  // `(lanes|Mn)`, then an optional condition such as `(ge)f1.0`.
  const auto width=word(rest);
  const size_t bar=width.find("|M");
  if (op.empty() || !width.starts_with('(') || !width.ends_with(')') || bar==width.npos) return failure("not an instruction: "+std::string(text));
  ZERO_ASSIGN(lanes,parse_number<uint32_t>(width.substr(1,bar-1),"lanes"));
  const auto operands=without_modifiers(rest);
  rest=trim(operands);
  if (rest.starts_with('(')) word(rest);
  line.kind=AsmKind::instruction;
  line.banked=among(op.substr(0,op.find('.')),std::array<std::string_view,3>{"add","mul","mad"});
  bool any_float=false, any_integer=false, any_wide=false, float_result=false, destination=true;
  for (auto operand=word(rest);!operand.empty();operand=word(rest)) {
    const size_t colon=operand.rfind(':');
    if (colon!=operand.npos) {
      const auto type=operand.substr(colon+1);
      (floating(type) ? any_float : any_integer)=true;
      any_wide=any_wide || wide(type);
      if (destination) float_result=floating(type);
    }
    const size_t before=line.reads.size();
    ZERO_CHECK(add_operand(operand,lanes,destination,destination ? line.writes : line.reads));
    if (line.reads.size()>before) {
      const auto [low,high]=std::ranges::minmax(std::span(line.reads).subspan(before));
      line.sources.push_back({low/kRegisterBytes,high/kRegisterBytes});
    }
    destination=false;
  }
  unique(line.reads); unique(line.writes);
  // The result decides the unit of a conversion.
  if (op.starts_with("math")) line.unit=AsmUnit::none;
  else if (any_wide) line.unit=AsmUnit::other;
  else line.unit=float_result || !any_integer ? AsmUnit::floating : AsmUnit::integer;
  return line;
}
}
