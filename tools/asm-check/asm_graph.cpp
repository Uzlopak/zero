#include "asm_graph.hpp"
#include <algorithm>

namespace zero {
namespace {
constexpr uint32_t kUnknown=~0u;
}

uint32_t AsmGraph::add(AsmNodeKind kind, const std::string& name, std::vector<uint32_t> in, size_t line, uint8_t table) {
  const auto [at,added]=numbers_.try_emplace(name,uint32_t(names_.size()));
  if (added) names_.push_back(&at->first);
  nodes_.push_back({kind,at->second,line,std::move(in),table});
  return uint32_t(nodes_.size()-1);
}

// The maximum or minimum whose whole result the bytes of `element` are.
uint32_t AsmGraph::whole(uint32_t element) const {
  const AsmNode& bytes=nodes_[element];
  uint32_t from=kUnknown;
  for (size_t k=0;k<bytes.in.size();++k) {
    const uint32_t byte=values_[bytes.in[k]];
    if (byte==kUnknown || name(byte)!="byte|"+std::to_string(k)) return kUnknown;
    const uint32_t made=values_[nodes_[byte].in[0]];
    if (k && made!=from) return kUnknown;
    from=made;
  }
  return from;
}

// Without a sign, and so no -0: taken (abs), or a whole maximum or minimum of such values.
bool AsmGraph::magnitude(uint32_t element) const {
  return name(element)=="element|abs" || (name(element)=="element" && magnitudes_.contains(whole(element)));
}

// The elements a maximum takes through `element`: those of the maximum it is, where it is a whole one of the same kind,
// else itself. (abs) of a maximum of magnitudes is that maximum.
void AsmGraph::gather(uint32_t element, uint32_t of, std::vector<uint32_t>& leaves) const {
  const uint32_t from=whole(element);
  const auto found=leaves_.find(from);
  const bool through=name(element)=="element" || (name(element)=="element|abs" && magnitudes_.contains(from));
  if (through && found!=leaves_.end() && nodes_[from].name==of)
    leaves.insert(leaves.end(),found->second.begin(),found->second.end());
  else leaves.push_back(element);
}

// A sel of floats ranks -0 below +0 and, of two NaNs, keeps the second, quieted, with denormals kept or flushed (probed
// on the Arc 140T, studio/_opcodes/probes/sel-nan). So a maximum of many is settled by which values go in and which
// comes last, however it is bracketed.
uint32_t AsmGraph::maximum(uint32_t n, Table& table) {
  const uint32_t of=nodes_[n].name;
  std::vector<uint32_t> leaves;
  for (const uint32_t element:nodes_[n].in) gather(values_[element],of,leaves);
  std::vector<uint32_t> key{of,leaves.empty() ? kUnknown : leaves.back()};
  key.insert(key.end(),leaves.begin(),leaves.end());
  std::sort(key.begin()+2,key.end());
  const uint32_t value=table.try_emplace(std::move(key),n).first->second;
  if (value==n) {
    if (std::ranges::all_of(leaves,[&](uint32_t element) { return magnitude(element); })) magnitudes_.insert(n);
    leaves_[n]=std::move(leaves);
  }
  return value;
}

// A term that is a whole sum of the same width gives its terms, and the constants add up. Integer addition is exact
// modulo the width, so neither order nor bracketing matters.
uint32_t AsmGraph::sum(uint32_t n, Table& table) {
  const uint32_t of=nodes_[n].name;
  const uint32_t bytes=uint32_t(name(n)[4]-'0'), mask=bytes<4 ? (1u<<bytes*8)-1 : ~0u;
  Terms terms;
  for (const uint32_t input:nodes_[n].in) {
    const uint32_t element=values_[input];
    if (name(element).starts_with("constant|")) {
      terms.constant+=uint32_t(std::stoul(name(element).substr(9)));
      continue;
    }
    const uint32_t from=name(element)=="element" ? whole(element) : kUnknown;
    const auto found=sums_.find(from);
    if (found==sums_.end() || nodes_[from].name!=of) { terms.leaves.push_back(element); continue; }
    terms.leaves.insert(terms.leaves.end(),found->second.leaves.begin(),found->second.leaves.end());
    terms.constant+=found->second.constant;
  }
  terms.constant&=mask;
  std::ranges::sort(terms.leaves);
  std::vector<uint32_t> key{of,terms.constant};
  key.insert(key.end(),terms.leaves.begin(),terms.leaves.end());
  const uint32_t value=table.try_emplace(std::move(key),n).first->second;
  if (value==n) sums_[n]=std::move(terms);
  return value;
}

uint32_t AsmGraph::compute(uint32_t n, Table& table) {
  const AsmNode& node=nodes_[n];
  if (node.kind==AsmNodeKind::maximum) return maximum(n,table);
  if (node.kind==AsmNodeKind::logic) return logic(n,table);
  if (node.kind==AsmNodeKind::sum) return sum(n,table);
  std::vector<uint32_t> key{node.name};
  for (const uint32_t input:node.in)
    // A way around a loop that no round has walked yet says nothing.
    if (node.kind!=AsmNodeKind::phi || values_[input]!=kUnknown) key.push_back(values_[input]);
  if (node.kind==AsmNodeKind::either && key[key.size()-2]==key.back()) return key.back();
  if (node.kind==AsmNodeKind::phi && key.size()>1 &&
      std::ranges::all_of(key.begin()+1,key.end(),[&](uint32_t v) { return v==key[1]; })) return key[1];
  return table.try_emplace(std::move(key),n).first->second;
}

Status AsmGraph::number() {
  values_.assign(nodes_.size(),kUnknown);
  for (int pass=0;pass<100;++pass) {
    Table table;
    leaves_.clear();
    magnitudes_.clear();
    functions_.clear();
    sums_.clear();
    bool changed=false;
    for (uint32_t n=0;n<nodes_.size();++n) {
      const uint32_t value=compute(n,table);
      changed=changed || value!=values_[n];
      values_[n]=value;
    }
    if (!changed) return {};
  }
  return failure("the values of a loop did not settle");
}
}
