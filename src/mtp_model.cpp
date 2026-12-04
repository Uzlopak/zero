#include "file_read.hpp"
#include "mtp_model.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <fstream>
#include <limits>
#include <optional>
#include <simdjson.h>

namespace zero {
namespace {
std::unexpected<Error> invalid(std::string detail) {
  return failure("DSpark speculator: " + std::move(detail), ErrorCode::validation);
}

Result<uint32_t> narrow(uint64_t value, std::string_view name) {
  if (!value || value > UINT32_MAX) return invalid("invalid " + std::string(name));
  return uint32_t(value);
}
}

bool MtpConfig::is_local(uint32_t layer) const {
  return std::ranges::find(local_layers, layer) != local_layers.end();
}

Result<const uint16_t*> MtpModel::bf16(const std::string& name,
                                      std::initializer_list<uint64_t> shape) const {
  ZERO_ASSIGN(tensor, file_.find(name));
  if (tensor->dtype != "BF16" || !std::ranges::equal(tensor->shape, shape))
    return invalid("unexpected type or shape of " + name);
  if (reinterpret_cast<uintptr_t>(tensor->bytes.data()) % alignof(uint16_t))
    return invalid("misaligned tensor " + name);
  return reinterpret_cast<const uint16_t*>(tensor->bytes.data());
}

Result<std::vector<float>> MtpModel::floats(const std::string& name,
                                           std::initializer_list<uint64_t> shape) const {
  ZERO_ASSIGN(source, bf16(name, shape));
  uint64_t count = 1;
  for (const auto size : shape) count *= size;
  std::vector<float> result(count);
  std::ranges::transform(std::span(source, count), result.begin(), bf16_to_float);
  if (!std::ranges::all_of(result, [](float v) { return std::isfinite(v); }))
    return invalid("non-finite values in " + name);
  return result;
}

Status MtpModel::shapes() {
  const auto dim = [&](const std::string& name, size_t axis, size_t rank) -> Result<uint32_t> {
    ZERO_ASSIGN(tensor, file_.find(name));
    if (tensor->shape.size() != rank) return invalid("unexpected rank of " + name);
    return narrow(tensor->shape[axis], name);
  };
  auto& c = config_;
  ZERO_ASSIGN(hidden, dim("norm.weight", 0, 1)); c.hidden = hidden;
  c.layers = 0;
  while (file_.find("layers." + std::to_string(c.layers) + ".input_layernorm.weight")) ++c.layers;
  if (!c.layers) return invalid("no draft layers");
  ZERO_ASSIGN(head_dim, dim("layers.0.self_attn.q_norm.weight", 0, 1)); c.head_dim = head_dim;
  ZERO_ASSIGN(q_rows, dim("layers.0.self_attn.q_proj.weight", 0, 2));
  ZERO_ASSIGN(kv_rows, dim("layers.0.self_attn.k_proj.weight", 0, 2));
  if (q_rows % head_dim || kv_rows % head_dim || (q_rows / head_dim) % (kv_rows / head_dim))
    return invalid("attention heads do not divide");
  c.q_heads = q_rows / head_dim;
  c.kv_heads = kv_rows / head_dim;
  ZERO_ASSIGN(intermediate, dim("layers.0.mlp.gate_proj.weight", 0, 2)); c.intermediate = intermediate;
  ZERO_ASSIGN(vocab, dim("markov_head.markov_w1.weight", 0, 2)); c.vocab = vocab;
  ZERO_ASSIGN(rank, dim("markov_head.markov_w1.weight", 1, 2)); c.rank = rank;
  ZERO_ASSIGN(taps, dim("fuse_weight", 1, 2));
  if (taps != kMtpTaps) return invalid("expected four tapped target layers");
  return {};
}

Status MtpModel::read_config(const std::string& path) {
  const auto slash = path.find_last_of('/');
  const auto beside = (slash == path.npos ? std::string() : path.substr(0, slash + 1)) + "config.json";
  std::ifstream stream(beside, std::ios::binary);
  if (!stream) return {};
  ZERO_ASSIGN(text,read_text(stream,beside));
  const simdjson::padded_string padded(text);
  simdjson::dom::parser parser;
  simdjson::dom::element root;
  if (const auto error = parser.parse(padded).get(root))
    return invalid(beside + ": " + simdjson::error_message(error));
  simdjson::dom::object mtp;
  if (root["mtp_config"].get_object().get(mtp)) return invalid(beside + " has no mtp_config");
  config_file_ = true;
  auto& c = config_;
  const auto supported_bool=[&](std::string_view key,bool expected)->Status {
    simdjson::dom::element field;
    const auto error=mtp[key].get(field);
    if (error==simdjson::NO_SUCH_FIELD) return {};
    bool value=false;
    if (error || field.get_bool().get(value)) return invalid("invalid boolean "+std::string(key));
    if (value!=expected) return invalid("unsupported "+std::string(key));
    return {};
  };
  ZERO_CHECK(supported_bool("sample_from_anchor",false));
  ZERO_CHECK(supported_bool("has_markov_context",true));
  // An absent key keeps the default; a present one must have the right type.
  const auto integer = [&](std::string_view key) -> Result<std::optional<uint32_t>> {
    simdjson::dom::element value;
    if (mtp[key].get(value)) return std::optional<uint32_t>();
    uint64_t parsed = 0;
    if (value.get_uint64().get(parsed)) return invalid("invalid " + std::string(key));
    ZERO_ASSIGN(checked, narrow(parsed, key));
    return std::optional<uint32_t>(checked);
  };
  // Sizes must agree with the tensors; the other fields define the forward pass.
  for (const auto& [key, expected] : {std::pair{"hidden_size", c.hidden},
           {"num_hidden_layers", c.layers}, {"num_attention_heads", c.q_heads},
           {"num_key_value_heads", c.kv_heads}, {"head_dim", c.head_dim},
           {"intermediate_size", c.intermediate}, {"markov_rank", c.rank}}) {
    ZERO_ASSIGN(value, integer(key));
    if (value && *value != expected) return invalid("config.json disagrees about " + std::string(key));
  }
  std::string_view type;
  const auto head_error = mtp["markov_head_type"].get_string().get(type);
  if (head_error != simdjson::NO_SUCH_FIELD && (head_error || type != "rnn_hidden"))
    return invalid("only the rnn_hidden Markov head is supported");
  for (const auto& [key, target] : {std::pair{"block_size", &c.block}, {"sliding_window_size", &c.window}}) {
    ZERO_ASSIGN(value, integer(key));
    if (value) *target = *value;
  }
  const auto optional_real = [&](std::string_view key, double fallback) -> Result<double> {
    double value;
    const auto error = mtp[key].get_double().get(value);
    if (error == simdjson::NO_SUCH_FIELD) return fallback;
    if (error || !std::isfinite(value) || value <= 0) return invalid("invalid " + std::string(key));
    return value;
  };
  ZERO_ASSIGN(theta, optional_real("rope_theta", c.rope_theta));
  ZERO_ASSIGN(epsilon, optional_real("rms_norm_eps", c.epsilon));
  c.rope_theta = theta;
  if (epsilon > std::numeric_limits<float>::max()) return invalid("invalid rms_norm_eps");
  c.epsilon = float(epsilon);
  // Layer IDs may be zero, unlike the sizes above.
  const auto list = [&](std::string_view key) -> Result<std::optional<std::vector<uint32_t>>> {
    simdjson::dom::element value;
    if (mtp[key].get(value)) return std::optional<std::vector<uint32_t>>();
    simdjson::dom::array items;
    if (value.get_array().get(items)) return invalid("invalid " + std::string(key));
    std::vector<uint32_t> values;
    for (const auto item : items) {
      uint64_t parsed = 0;
      if (item.get_uint64().get(parsed) || parsed > UINT32_MAX) return invalid("invalid " + std::string(key));
      values.push_back(uint32_t(parsed));
    }
    return std::optional(std::move(values));
  };
  ZERO_ASSIGN(local, list("local_layer_ids"));
  if (local) c.local_layers = *local;
  ZERO_ASSIGN(targets, list("target_layer_ids"));
  if (targets) {
    if (targets->size() != kMtpTaps) return invalid("expected four target_layer_ids");
    std::ranges::copy(*targets, c.target_layers.begin());
  }
  return {};
}

Result<MtpModel> MtpModel::open(const std::string& path) {
  MtpModel model;
  ZERO_ASSIGN(file, SafeTensorsFile::open(path));
  model.file_ = std::move(file);
  ZERO_CHECK(model.shapes());
  ZERO_CHECK(model.read_config(path));
  const auto& c = model.config_;
  for (size_t i=0;i<c.local_layers.size();++i) {
    if (c.local_layers[i]>=c.layers) return invalid("local_layer_ids contains an out-of-range layer");
    if (std::find(c.local_layers.begin(),c.local_layers.begin()+ptrdiff_t(i),c.local_layers[i])!=
        c.local_layers.begin()+ptrdiff_t(i)) return invalid("local_layer_ids contains a duplicate layer");
  }
  if (c.block < 2 || !c.window || !(c.rope_theta > 1) || !(c.epsilon > 0) || c.head_dim % 2 ||
      !std::ranges::is_sorted(c.target_layers) || !c.target_layers.front())
    return invalid("unsupported mtp_config");
  return model;
}

Result<MtpWeights> MtpModel::weights() const {
  const auto& c = config_;
  const uint64_t h = c.hidden, q = uint64_t(c.q_heads) * c.head_dim,
                 kv = uint64_t(c.kv_heads) * c.head_dim, i = c.intermediate, r = c.rank;
  MtpWeights out{c, {}, {}, {}, std::vector<MtpLayerWeights>(c.layers), {}, {}, {}, {}, {}, {}};
  const auto load = [&](std::vector<float>& target, const std::string& name,
                        std::initializer_list<uint64_t> shape) -> Status {
    ZERO_ASSIGN(values, floats(name, shape));
    target = std::move(values);
    return {};
  };
  ZERO_CHECK(load(out.fuse, "fuse_weight", {c.layers + 1ull, kMtpTaps}));
  ZERO_CHECK(load(out.mask, "mask_embed", {h}));
  ZERO_CHECK(load(out.norm, "norm.weight", {h}));
  for (uint32_t l = 0; l < c.layers; ++l) {
    auto& w = out.layers[l];
    const auto p = "layers." + std::to_string(l) + ".";
    ZERO_CHECK(load(w.input_norm, p + "input_layernorm.weight", {h}));
    ZERO_CHECK(load(w.post_norm, p + "post_attention_layernorm.weight", {h}));
    ZERO_CHECK(load(w.dflare_norm, p + "dflare_norm.weight", {h}));
    ZERO_CHECK(load(w.q_norm, p + "self_attn.q_norm.weight", {c.head_dim}));
    ZERO_CHECK(load(w.k_norm, p + "self_attn.k_norm.weight", {c.head_dim}));
    ZERO_CHECK(load(w.k_norm_ctx, p + "self_attn.k_norm_ctx.weight", {c.head_dim}));
    ZERO_CHECK(load(w.q, p + "self_attn.q_proj.weight", {q, h}));
    ZERO_CHECK(load(w.k, p + "self_attn.k_proj.weight", {kv, h}));
    ZERO_CHECK(load(w.v, p + "self_attn.v_proj.weight", {kv, h}));
    ZERO_CHECK(load(w.o, p + "self_attn.o_proj.weight", {h, q}));
    ZERO_CHECK(load(w.k_ctx, p + "self_attn.k_proj_ctx.weight", {kv, h}));
    ZERO_CHECK(load(w.v_ctx, p + "self_attn.v_proj_ctx.weight", {kv, h}));
    ZERO_CHECK(load(w.gate, p + "mlp.gate_proj.weight", {i, h}));
    ZERO_CHECK(load(w.up, p + "mlp.up_proj.weight", {i, h}));
    ZERO_CHECK(load(w.down, p + "mlp.down_proj.weight", {h, i}));
  }
  ZERO_CHECK(load(out.markov_norm, "markov_head.dflare_norm.weight", {h}));
  ZERO_CHECK(load(out.w1, "markov_head.markov_w1.weight", {c.vocab, r}));
  ZERO_CHECK(load(out.rnn, "markov_head.rnn_proj.weight", {3 * r, 2 * r + 2 * h}));
  ZERO_CHECK(load(out.rnn_bias, "markov_head.rnn_proj.bias", {3 * r}));
  ZERO_CHECK(load(out.hidden_out, "markov_head.hidden_out.weight", {h, r}));
  ZERO_CHECK(load(out.hidden_out_bias, "markov_head.hidden_out.bias", {h}));
  return out;
}
}
