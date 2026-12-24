#include "dflash2/model.hpp"
#include "core/file_read.hpp"

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <simdjson.h>

namespace zero {
namespace {
std::unexpected<Error> invalid(const std::string& detail) {
  return failure("DFlash 2 config: "+detail,ErrorCode::validation);
}

// An absent key keeps the default; a present one must have the right type.
struct Fields {
  simdjson::dom::object object;
  [[nodiscard]] Status number(std::string_view key, uint32_t& value) const {
    simdjson::dom::element field;
    if (object[key].get(field)) return {};
    uint64_t parsed=0;
    if (field.get_uint64().get(parsed) || !parsed || parsed>UINT32_MAX) return invalid("invalid "+std::string(key));
    value=uint32_t(parsed);
    return {};
  }
  [[nodiscard]] Status real(std::string_view key, double& value) const {
    simdjson::dom::element field;
    if (object[key].get(field)) return {};
    if (field.get_double().get(value) || !(value>0)) return invalid("invalid "+std::string(key));
    return {};
  }
  // Fields the engine does not implement: present and not at their neutral value is an error.
  [[nodiscard]] Status neutral(std::string_view key, bool flag, double one=-1) const {
    simdjson::dom::element field;
    if (object[key].get(field) || field.is_null()) return {};
    bool b=false;
    double d=0;
    if (flag) { if (field.get_bool().get(b) || b) return invalid("unsupported "+std::string(key)); return {}; }
    if (field.get_double().get(d) || d!=one) return invalid("unsupported "+std::string(key));
    return {};
  }
};
}

Status dflash2_read_config(const std::string& path, Dflash2Config& c) {
  std::ifstream stream(path,std::ios::binary);
  // No file keeps the defaults; one that is there has to be readable.
  std::error_code error;
  if (!std::filesystem::exists(path,error) && !error) return {};
  if (!stream) return failure("DFlash 2 config: cannot read "+path,ErrorCode::io);
  ZERO_ASSIGN(text,read_text(stream,path));
  const simdjson::padded_string padded(text);
  simdjson::dom::parser parser;
  simdjson::dom::object root;
  if (parser.parse(padded).get(root)) return invalid(path+" is not a JSON object");
  const Fields top{root};
  ZERO_CHECK(top.number("hidden_size",c.hidden));
  ZERO_CHECK(top.number("num_hidden_layers",c.layers));
  ZERO_CHECK(top.number("num_attention_heads",c.heads));
  ZERO_CHECK(top.number("num_key_value_heads",c.kv_heads));
  ZERO_CHECK(top.number("head_dim",c.head_dim));
  ZERO_CHECK(top.number("intermediate_size",c.ff));
  ZERO_CHECK(top.number("vocab_size",c.vocab));
  ZERO_CHECK(top.number("sliding_window",c.window));
  ZERO_CHECK(top.number("block_size",c.block));
  double theta=c.rope_theta, epsilon=c.epsilon;
  ZERO_CHECK(top.real("rope_theta",theta));
  ZERO_CHECK(top.real("rms_norm_eps",epsilon));
  c.rope_theta=theta;
  c.epsilon=float(epsilon);
  if (!std::isfinite(c.epsilon) || c.epsilon<=0) return invalid("invalid rms_norm_eps");
  bool causal=c.causal;
  if (simdjson::dom::element f; !root["is_causal"].get(f) && f.get_bool().get(causal)) return invalid("invalid is_causal");
  c.causal=causal;
  for (const auto key:{"use_gemma_norm","attention_bias","attention_sink_bias","tie_word_embeddings","has_embed_tokens"})
    ZERO_CHECK(top.neutral(key,true));
  // An absent or null list keeps the default; anything else has to be the list it names.
  if (simdjson::dom::element list; !root["layer_types"].get(list) && !list.is_null()) {
    simdjson::dom::array types;
    if (list.get_array().get(types) || types.size()!=c.layers) return invalid("invalid layer_types");
    for (const auto type:types) {
      std::string_view name;
      if (type.get_string().get(name) || name!="sliding_attention") return invalid("only sliding-window layers run");
    }
  }
  simdjson::dom::object flash;
  if (root["dflash_config"].get(flash)) return invalid("no dflash_config");
  const Fields inner{flash};
  ZERO_CHECK(inner.number("mask_token_id",c.mask_id));
  ZERO_CHECK(inner.number("conv_kernel_size",c.conv_kernel));
  ZERO_CHECK(inner.number("conv_group_size",c.conv_group));
  ZERO_CHECK(inner.number("selector_rank",c.rank));
  ZERO_CHECK(inner.number("selector_top_k",c.top_k));
  ZERO_CHECK(inner.neutral("attention_sink_bias",true));
  for (const auto key:{"attention_value_scale","final_logit_softcapping"}) ZERO_CHECK(inner.neutral(key,false,0));
  ZERO_CHECK(inner.neutral("output_multiplier",false,1));
  simdjson::dom::element mode;
  std::string_view attention;
  if (!flash["attention_mode"].get(mode) && (mode.get_string().get(attention) || attention!="gqa"))
    return invalid("only GQA attention runs");
  if (simdjson::dom::element projector; !flash["projector_type"].get(projector) && !projector.is_null())
    return invalid("unsupported projector_type");
  // The engine taps the mixed attention input. Another tap has the same shape, so it would load and only draft badly.
  if (simdjson::dom::element tap; !flash["feature_tap_mode"].get(tap) && !tap.is_null()) {
    std::string_view name;
    if (tap.get_string().get(name)) return invalid("invalid feature_tap_mode");
    if (name!="attn_mix") return invalid("unsupported feature_tap_mode \""+std::string(name)+"\", only attn_mix runs");
  }
  if (simdjson::dom::element list; !flash["target_layer_ids"].get(list) && !list.is_null()) {
    simdjson::dom::array ids;
    if (list.get_array().get(ids) || !ids.size()) return invalid("invalid target_layer_ids");
    c.targets.clear();
    for (const auto id:ids) {
      uint64_t value=0;
      if (id.get_uint64().get(value) || value>UINT32_MAX || std::ranges::count(c.targets,uint32_t(value)))
        return invalid("invalid target_layer_ids");
      c.targets.push_back(uint32_t(value));
    }
  }
  return {};
}
}
