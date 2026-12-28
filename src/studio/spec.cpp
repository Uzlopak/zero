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
    StudioBuffer buffer;
    buffer.name=text(node.key());
    ZERO_ASSIGN(bytes,number<size_t>(child(node,"bytes"),buffer.name+" bytes"));
    if (!bytes || bytes%4) return failure("case: "+buffer.name+" bytes must be a positive multiple of 4");
    buffer.bytes=bytes;
    if (const Node fill=child(node,"fill");fill.readable()) {
      ZERO_ASSIGN(kind,scalar(fill,buffer.name+" fill"));
      if (kind!="noise" && kind!="edges" && kind!="bits" && kind!="bf16" && kind!="fp16" && kind!="fp16_low" && kind!="small" && kind!="iq4xs" && kind!="nvfp4" && kind!="nvfp4_positive" && kind!="zero") return failure("case: unknown fill "+kind);
      buffer.edges=kind=="edges";
      buffer.bits=kind=="bits";
      buffer.bf16=kind=="bf16";
      buffer.low=kind=="fp16_low";
      buffer.fp16=kind=="fp16" || buffer.low;
      buffer.small=kind=="small";
      buffer.iq4xs=kind=="iq4xs";
      buffer.positive=kind=="nvfp4_positive";
      buffer.nvfp4=kind=="nvfp4" || buffer.positive;
      buffer.noise=kind=="noise" || buffer.edges || buffer.bits || buffer.bf16 || buffer.fp16 || buffer.small || buffer.iq4xs || buffer.nvfp4;
    }
    if (const Node as=child(node,"as");as.readable()) {
      ZERO_ASSIGN(type,scalar(as,buffer.name+" as"));
      if (type!="f32" && type!="fp16" && type!="bf16" && type!="i16" && type!="i8") return failure("case: unknown element type "+type);
      buffer.as=type;
    }
    if (const Node words=child(node,"words");words.readable()) {
      if (!words.is_seq() || buffer.noise || words.num_children()>buffer.bytes/4) return failure("case: "+buffer.name+" words do not fit");
      for (const auto item:words.children()) { ZERO_ASSIGN(word,number<uint32_t>(item,buffer.name+" word")); buffer.words.push_back(word); }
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
    const auto arguments=[&](const Node& from, const std::string& of)->Result<std::vector<std::string>> {
      const Node args=child(from,"args");
      if (!args.readable() || !args.is_seq()) return failure("case: "+of+" args must be a list");
      std::vector<std::string> list;
      for (const auto item:args.children()) {
        ZERO_ASSIGN(arg,scalar(item,of+" argument"));
        if (!known(arg) && arg.find('.')!=std::string::npos) { ZERO_ASSIGN(value,number<float>(item,of+" argument")); (void)value; }
        else if (!known(arg)) { ZERO_ASSIGN(word,number<uint32_t>(item,of+" argument")); (void)word; }
        list.push_back(arg);
      }
      return list;
    };
    ZERO_ASSIGN(args,arguments(node,kernel));
    stage.args=std::move(args);
    if (const Node siblings=child(node,"siblings");siblings.readable()) {
      if (!siblings.is_map()) return failure("case: "+kernel+" siblings must be a map");
      for (const auto item:siblings.children()) {
        ZERO_ASSIGN(other,launch(item,text(item.key())));
        StudioSibling sibling{other,{}};
        if (child(item,"args").readable()) {
          ZERO_ASSIGN(own,arguments(item,text(item.key())));
          sibling.args=std::move(own);
        }
        stage.siblings[text(item.key())]=std::move(sibling);
      }
    }
    if (const Node variants=child(node,"variants");variants.readable()) {
      if (!variants.is_map()) return failure("case: "+kernel+" variants must be a map");
      for (const auto item:variants.children()) {
        ZERO_ASSIGN(other,launch(item,text(item.key())));
        stage.variants[text(item.key())]=other;
        if (const Node numerics=child(item,"numerics");numerics.readable()) {
          ZERO_ASSIGN(mode,scalar(numerics,kernel+" numerics"));
          if (mode!="own") return failure("case: numerics is own or absent");
          stage.own.insert(text(item.key()));
        }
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
    ZERO_ASSIGN(elements,number<size_t>(child(root,"elements"),"elements"));
    out.reference=kind;
    out.elements=elements;
    if (const Node tolerance=child(root,"tolerance");tolerance.readable()) {
      ZERO_ASSIGN(value,number<float>(tolerance,"tolerance"));
      out.tolerance=value;
    }
    if (const Node absolute=child(root,"absolute");absolute.readable()) {
      ZERO_ASSIGN(value,number<float>(absolute,"absolute"));
      out.absolute=value;
    }
  }
  if (const Node truth=child(root,"truth");truth.readable()) {
    ZERO_ASSIGN(mode,scalar(truth,"truth"));
    if (mode!="double" || out.reference.empty()) return failure("case: truth is double, and needs a reference");
    out.truth=true;
  }
  if (const Node loose=child(root,"loose");loose.readable()) { ZERO_ASSIGN(why,scalar(loose,"loose")); out.loose=why; }
  if (out.loose.empty()!=(out.tolerance==0.f && out.absolute==0.f))
    return failure("case: tolerance or absolute needs loose: why, and loose needs one of them");
  return out;
}
}
