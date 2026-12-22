#include "studio/spec.hpp"
#include "core/yaml.hpp"
#include <algorithm>
#include <charconv>

namespace zero {
namespace {
using Node=ryml::ConstNodeRef;
std::string text(ryml::csubstr s) { return {s.str,s.len}; }
Node child(Node node, const char* key) {
  return node.readable() && node.is_map() ? node.find_child(ryml::to_csubstr(key)) : Node{};
}
Result<std::string> scalar(Node node, const std::string& what) {
  if (!node.readable() || !node.has_val() || node.val().empty()) return failure("case: "+what+" is missing");
  return text(node.val());
}
template<class T> Result<T> number(Node node, const std::string& what) {
  ZERO_ASSIGN(value,scalar(node,what));
  T out{};
  const auto [end,error]=std::from_chars(value.data(),value.data()+value.size(),out);
  if (error!=std::errc{} || end!=value.data()+value.size()) return failure("case: "+what+" is not a number: "+value);
  return out;
}
Result<std::array<uint32_t,3>> triple(Node node, const std::string& what) {
  if (!node.readable() || !node.is_seq() || node.num_children()!=3) return failure("case: "+what+" needs three numbers");
  std::array<uint32_t,3> out{};
  size_t i=0;
  for (const auto item:node.children()) { ZERO_ASSIGN(value,number<uint32_t>(item,what)); out[i++]=value; }
  return out;
}
Result<StudioLaunch> launch(Node node, const std::string& what) {
  ZERO_ASSIGN(grid,triple(child(node,"grid"),what+" grid"));
  ZERO_ASSIGN(group,triple(child(node,"group"),what+" group"));
  return StudioLaunch{grid,group};
}
}

Result<StudioCase> parse_studio_case(std::string_view yaml) {
  ZERO_ASSIGN(tree,parse_yaml(yaml));
  const Node root=tree.crootref();
  StudioCase out;
  ZERO_ASSIGN(name,scalar(child(root,"name"),"name"));
  out.name=name;
  const Node buffers=child(root,"buffers"), stages=child(root,"stages"), outputs=child(root,"outputs");
  if (!buffers.readable() || !buffers.is_map()) return failure("case: buffers must be a map");
  if (!stages.readable() || !stages.is_seq() || !stages.num_children()) return failure("case: stages must be a list");
  if (!outputs.readable() || !outputs.is_seq() || !outputs.num_children()) return failure("case: outputs must be a list");
  for (const auto node:buffers.children()) {
    StudioBuffer buffer{text(node.key()),0,false};
    ZERO_ASSIGN(bytes,number<size_t>(child(node,"bytes"),buffer.name+" bytes"));
    if (!bytes || bytes%4) return failure("case: "+buffer.name+" bytes must be a positive multiple of 4");
    buffer.bytes=bytes;
    if (const Node fill=child(node,"fill");fill.readable()) {
      ZERO_ASSIGN(kind,scalar(fill,buffer.name+" fill"));
      if (kind!="noise" && kind!="edges" && kind!="zero") return failure("case: unknown fill "+kind);
      buffer.edges=kind=="edges";
      buffer.noise=kind=="noise" || buffer.edges;
    }
    out.buffers.push_back(buffer);
  }
  const auto known=[&](const std::string& id) {
    return std::ranges::any_of(out.buffers,[&](const auto& b) { return b.name==id; });
  };
  for (const auto node:stages.children()) {
    StudioStage stage;
    ZERO_ASSIGN(kernel,scalar(child(node,"kernel"),"stage kernel"));
    stage.kernel=kernel;
    ZERO_ASSIGN(shipped,launch(node,kernel));
    stage.launch=shipped;
    const Node args=child(node,"args");
    if (!args.readable() || !args.is_seq()) return failure("case: "+kernel+" args must be a list");
    for (const auto item:args.children()) {
      ZERO_ASSIGN(arg,scalar(item,kernel+" argument"));
      if (!known(arg)) { ZERO_ASSIGN(word,number<uint32_t>(item,kernel+" argument")); (void)word; }
      stage.args.push_back(arg);
    }
    if (const Node variants=child(node,"variants");variants.readable()) {
      if (!variants.is_map()) return failure("case: "+kernel+" variants must be a map");
      for (const auto item:variants.children()) {
        ZERO_ASSIGN(other,launch(item,text(item.key())));
        stage.variants[text(item.key())]=other;
      }
    }
    out.stages.push_back(std::move(stage));
  }
  for (const auto item:outputs.children()) {
    ZERO_ASSIGN(id,scalar(item,"output"));
    if (!known(id)) return failure("case: unknown output "+id);
    out.outputs.push_back(id);
  }
  if (const Node reference=child(root,"reference");reference.readable()) {
    ZERO_ASSIGN(kind,scalar(reference,"reference"));
    if (kind!="add") return failure("case: no reference named "+kind);
    ZERO_ASSIGN(elements,number<size_t>(child(root,"elements"),"elements"));
    out.reference=kind;
    out.elements=elements;
  }
  return out;
}
}
