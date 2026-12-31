#include "asm_operand.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
bool digit(char c) { return c>='0' && c<='9'; }
bool letter(char c) { return (c>='a' && c<='z') || (c>='A' && c<='Z') || c=='_'; }

// The digits at the front of `text`, taken off it.
Result<uint32_t> number(std::string_view& text) {
  size_t end=0;
  while (end<text.size() && digit(text[end])) ++end;
  const auto digits=text.substr(0,end);
  text.remove_prefix(end);
  return parse_number<uint32_t>(digits,"register number");
}

// What may stand behind a ':': a type, or the length of a send's operand. Two words run together leave neither.
bool typed(std::string_view type) {
  constexpr std::array<std::string_view,24> kTypes{"ub","b","uw","w","ud","d","uq","q","hf","bf","f","df","v","uv","vf",
      "u4","s4","u2","s2","u1","hf8","bf8","tf","nf"};
  return std::ranges::contains(kTypes,type) || (!type.empty() && std::ranges::all_of(type,digit));
}

// The characters `part` allows, taken off the front; false when there is none.
bool run_of(std::string_view& text, bool (*part)(char)) {
  size_t end=0;
  while (end<text.size() && part(text[end])) ++end;
  text.remove_prefix(end);
  return end>0;
}
bool hexadecimal(char c) { return digit(c) || (c>='a' && c<='f') || (c>='A' && c<='F'); }

// An immediate without its type: an integer, a float, `inf`, `nan` or `qnan(0x..)`. A send's descriptors have no type
// and are integers.
bool literal(std::string_view text, bool with_type) {
  if (with_type) {
    if (text=="inf" || text=="nan") return true;
    if ((text.starts_with("qnan(") || text.starts_with("snan(")) && text.ends_with(')')) {
      text=text.substr(5,text.size()-6);
      if (!text.starts_with("0x")) return false;
    }
  }
  if (text.starts_with("0x") || text.starts_with("0X")) {
    text.remove_prefix(2);
    return run_of(text,hexadecimal) && text.empty();
  }
  if (!run_of(text,digit)) return false;
  if (!with_type) return text.empty();
  if (text.starts_with('.')) { text.remove_prefix(1); run_of(text,digit); }
  if (text.starts_with('e') || text.starts_with('E')) {
    text.remove_prefix(1);
    if (text.starts_with('+') || text.starts_with('-')) text.remove_prefix(1);
    if (!run_of(text,digit)) return false;
  }
  return text.empty();
}

// `<region>` and `:type` behind a register name; nothing else may follow.
Status region_and_type(std::string_view text, AsmOperand& operand) {
  if (text.starts_with('<')) {
    const size_t end=text.find('>');
    if (end==text.npos) return failure("open region in "+std::string(operand.text));
    operand.region=text.substr(1,end-1);
    if (operand.region.empty()) return failure("an empty region in "+std::string(operand.text));
    ZERO_ASSIGN(elements,asm_region_elements(operand.region,1,false));
    static_cast<void>(elements);
    text.remove_prefix(end+1);
  }
  if (text.starts_with(':')) {
    operand.type=text.substr(1);
    if (!typed(operand.type)) return failure("no type ':"+std::string(operand.type)+"' in "+std::string(operand.text));
    text={};
  }
  if (!text.empty()) return failure("operand "+std::string(operand.text)+" ends in "+std::string(text));
  return {};
}

// `rN`, `fN`, `accN`, `a0` and the like: a name, its number, and `.sub`.
Status numbered(std::string_view text, AsmOperand& operand) {
  ZERO_ASSIGN(reg,number(text));
  operand.reg=reg;
  if (text.starts_with(".nomme")) text.remove_prefix(6);          // math macro registers have no subregister
  else if (text.starts_with(".mme")) { text.remove_prefix(4); ZERO_ASSIGN(macro,number(text)); static_cast<void>(macro); }
  else if (text.starts_with('.')) { text.remove_prefix(1); ZERO_ASSIGN(sub,number(text)); operand.sub=sub; }
  return region_and_type(text,operand);
}
}

Result<AsmOperand> parse_asm_operand(std::string_view text) {
  AsmOperand operand;
  while (true) {
    if (text.starts_with('-') || text.starts_with('~')) { operand.modifier=text[0]; text.remove_prefix(1); }
    else if (text.starts_with("(abs)") || text.starts_with("(sat)")) { operand.modifier=text[1]; text.remove_prefix(5); }
    else break;
  }
  operand.text=text;
  if (text.empty()) return failure("an empty operand");
  if (digit(text[0]) || text.starts_with("inf:") || text.starts_with("nan:") || text.starts_with("qnan(") || text.starts_with("snan(")) {
    const size_t colon=text.find(':');
    if (colon!=text.npos) operand.type=text.substr(colon+1);
    if ((colon!=text.npos && !typed(operand.type)) || !literal(text.substr(0,colon),colon!=text.npos))
      return failure("no immediate: "+std::string(text));
    return operand;
  }
  if (text.starts_with("r[")) {
    const size_t close=text.find(']');
    if (!text.starts_with("r[a0.") || close==text.npos) return failure("indirect operand "+std::string(text));
    auto inside=text.substr(5,close-5);
    ZERO_ASSIGN(sub,number(inside));
    if (!inside.empty()) {
      if (inside[0]!=',') return failure("indirect operand "+std::string(text));
      inside.remove_prefix(1);
      const bool below=inside.starts_with('-');
      if (below) inside.remove_prefix(1);
      ZERO_ASSIGN(bytes,number(inside));
      operand.offset=below ? -int32_t(bytes) : int32_t(bytes);
    }
    operand.file=AsmFile::grf;
    operand.indirect=true;
    operand.sub=sub;
    ZERO_CHECK(region_and_type(text.substr(close+1),operand));
    return operand;
  }
  size_t name=0;
  while (name<text.size() && letter(text[name])) ++name;
  const auto word=text.substr(0,name);
  const bool indexed=name<text.size() && digit(text[name]);
  if (word=="null") {
    operand.file=AsmFile::null;
    ZERO_CHECK(region_and_type(text.substr(name),operand));
    return operand;
  }
  if (indexed && (word=="r" || word=="a" || word=="acc" || word=="f")) {
    operand.file=word=="r" ? AsmFile::grf : word=="a" ? AsmFile::address : word=="acc" ? AsmFile::acc : AsmFile::flag;
    ZERO_CHECK(numbered(text.substr(name),operand));
    return operand;
  }
  constexpr std::array<std::string_view,9> kSpecial{"sr","cr","tm","ce","dbg","n","tdr","msg","sp"};
  if (indexed && std::ranges::contains(kSpecial,word)) {
    operand.file=AsmFile::special;
    ZERO_CHECK(numbered(text.substr(name),operand));
    return operand;
  }
  if (word=="ip") {
    operand.file=AsmFile::special;
    ZERO_CHECK(region_and_type(text.substr(name),operand));
    return operand;
  }
  if (name && std::ranges::all_of(text,[](char c) { return letter(c) || digit(c); })) { operand.file=AsmFile::label; return operand; }
  return failure("unknown operand "+std::string(text));
}

uint32_t asm_type_bytes(std::string_view type) {
  if (type=="ub" || type=="b") return 1;
  if (type=="uw" || type=="w" || type=="hf" || type=="bf") return 2;
  if (type=="uq" || type=="q" || type=="df") return 8;
  return 4;
}
bool asm_floating(std::string_view type) { return type=="f" || type=="hf" || type=="bf" || type=="vf"; }

Result<std::vector<uint32_t>> asm_region_elements(std::string_view region, uint32_t lanes, bool destination) {
  std::array<uint32_t,3> part{};
  size_t count=0;
  for (auto rest=region;!rest.empty();) {
    const auto end=std::min(rest.find_first_of(";,"),rest.size());
    if (count==3) return failure("region <"+std::string(region)+">");
    ZERO_ASSIGN(value,parse_number<uint32_t>(rest.substr(0,end),"region"));
    part[count++]=value;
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
  }
  if (!width) return failure("region <"+std::string(region)+">");
  std::vector<uint32_t> result(lanes);
  for (uint32_t i=0;i<lanes;++i) result[i]=i/width*vertical+i%width*stride;
  return result;
}

Result<std::vector<uint32_t>> asm_operand_bytes(const AsmOperand& operand, uint32_t lanes, bool destination) {
  std::vector<uint32_t> bytes;
  if (operand.file!=AsmFile::grf || operand.indirect) return bytes;
  const uint32_t size=asm_type_bytes(operand.type);
  ZERO_ASSIGN(elements,asm_region_elements(operand.region,lanes,destination));
  for (const uint32_t e:elements)
    for (uint32_t b=0;b<size;++b) bytes.push_back(operand.reg*kRegisterBytes+(operand.sub+e)*size+b);
  std::ranges::sort(bytes);
  const auto extra=std::ranges::unique(bytes);
  bytes.erase(extra.begin(),extra.end());
  return bytes;
}
}
