#include "decoder_reference.hpp"
#include <ATen/ATen.h>
#include <ATen/Parallel.h>
#include <ATen/ops/scaled_dot_product_attention.h>
#include <c10/core/InferenceMode.h>
#include <cmath>
#include <fstream>
#include <limits>
#include <string>
#include <utility>
#include <vector>

namespace asr_ref {
namespace {
using at::Tensor;
constexpr int64_t hidden = 1024, dim = 128, query_heads = 16, kv_heads = 8;
struct Layer {
  Tensor norm, post, q, k, v, out, qnorm, knorm, gate, up, down;
  Layer(const Weights& weights, int i) {
    const auto p = "thinker.model.layers." + std::to_string(i) + ".";
    norm = weights(p + "input_layernorm.weight");
    post = weights(p + "post_attention_layernorm.weight");
    q = weights(p + "self_attn.q_proj.weight");
    k = weights(p + "self_attn.k_proj.weight");
    v = weights(p + "self_attn.v_proj.weight");
    out = weights(p + "self_attn.o_proj.weight");
    qnorm = weights(p + "self_attn.q_norm.weight");
    knorm = weights(p + "self_attn.k_norm.weight");
    gate = weights(p + "mlp.gate_proj.weight");
    up = weights(p + "mlp.up_proj.weight");
    down = weights(p + "mlp.down_proj.weight");
  }
};
struct Cache {
  Tensor keys, values;
};
Tensor rms(const Tensor& x, const Tensor& w) {
  auto fp = x.to(at::kFloat);
  return w * (fp * at::rsqrt(fp.pow(2).mean(-1, true) + 1e-6)).to(x.scalar_type());
}
Tensor rotate(const Tensor& x, const Tensor& cos, const Tensor& sin) {
  auto half = at::cat({-x.slice(-1, dim / 2, dim), x.slice(-1, 0, dim / 2)}, -1);
  return x * cos + half * sin;
}
std::pair<Tensor, Tensor> angles(int64_t start, int64_t rows, at::ScalarType dtype) {
  auto idx = at::arange(0, dim, 2, at::TensorOptions().dtype(at::kLong)).to(at::kFloat);
  auto inv = at::reciprocal(at::pow(1000000.0, idx / double(dim)));
  auto pos = at::arange(start, start + rows, at::TensorOptions().dtype(at::kLong)).to(at::kFloat);
  auto frequency = at::matmul(inv.view({dim / 2, 1}), pos.view({1, rows})).transpose(0, 1);
  auto angle = at::cat({frequency, frequency}, -1).view({1, 1, rows, dim});
  return {angle.cos().to(dtype), angle.sin().to(dtype)};
}
Tensor repeat_kv(const Tensor& x) {
  return x.unsqueeze(2)
      .expand({1, kv_heads, query_heads / kv_heads, x.size(2), dim})
      .reshape({1, query_heads, x.size(2), dim});
}
Tensor layer_forward(const Layer& layer, Tensor x, Cache& cache, int64_t start, bool eager) {
  const int64_t n = x.size(1), total = start + n;
  auto input = rms(x, layer.norm);
  auto q = rms(at::linear(input, layer.q).view({1, n, query_heads, dim}), layer.qnorm).transpose(1, 2);
  auto k = rms(at::linear(input, layer.k).view({1, n, kv_heads, dim}), layer.knorm).transpose(1, 2);
  auto v = at::linear(input, layer.v).view({1, n, kv_heads, dim}).transpose(1, 2);
  auto [cos, sin] = angles(start, n, x.scalar_type());
  q = rotate(q, cos, sin);
  k = rotate(k, cos, sin);
  if (start) {
    TORCH_CHECK(cache.keys.defined() && cache.keys.size(2) == start, "invalid decoder cache");
    cache.keys = at::cat({cache.keys, k}, 2);
    cache.values = at::cat({cache.values, v}, 2);
  } else {
    cache.keys = k;
    cache.values = v;
  }
  auto keys = repeat_kv(cache.keys), values = repeat_kv(cache.values);
  auto positions = at::arange(start, total, at::TensorOptions().dtype(at::kLong));
  auto key_positions = at::arange(total, at::TensorOptions().dtype(at::kLong));
  auto bad = key_positions.unsqueeze(0) > positions.unsqueeze(1);
  auto mask =
      at::zeros({1, 1, n, total}, x.options()).masked_fill(bad, -std::numeric_limits<double>::infinity());
  Tensor attn;
  if (eager) {
    auto scores = at::matmul(q, keys.transpose(-2, -1)) * (1.0 / std::sqrt(double(dim)));
    scores = scores + mask;
    auto probabilities = at::softmax(scores, -1, at::kFloat).to(q.scalar_type());
    attn = at::matmul(probabilities, values);
  } else if (!start || n == 1) {
    // Transformers omits the mask for a full prefill or a single cached
    // query and lets SDPA handle grouped KV heads and causal prefill.
    attn = at::scaled_dot_product_attention(q, cache.keys, cache.values, {}, 0.0, n > 1,
                                            1.0 / std::sqrt(double(dim)), true);
  } else {
    attn = at::scaled_dot_product_attention(q, keys, values, mask, 0.0, false, 1.0 / std::sqrt(double(dim)));
  }
  attn = attn.transpose(1, 2).contiguous().view({1, n, query_heads * dim});
  x = x + at::linear(attn, layer.out);
  input = rms(x, layer.post);
  return x + at::linear(at::silu(at::linear(input, layer.gate)) * at::linear(input, layer.up), layer.down);
}
std::vector<int32_t> prompt(int64_t rows) {
  std::vector<int32_t> ids{151644, 8948, 198, 151645, 198, 151644, 872, 198, 151669};
  ids.insert(ids.end(), size_t(rows), 151676);
  for (auto id : {151670, 151645, 198, 151644, 77091, 198})
    ids.push_back(id);
  return ids;
}
Tensor embed(const Tensor& table, const Tensor& audio, const std::vector<int32_t>& ids) {
  auto ids_tensor = at::tensor(ids, at::TensorOptions().dtype(at::kInt)).to(at::kLong);
  auto slots = at::nonzero(ids_tensor == 151676).reshape({-1});
  TORCH_CHECK(audio.dim() == 2 && audio.size(1) == hidden && slots.numel() == audio.size(0),
              "audio placeholder count mismatch");
  auto x = table.index_select(0, ids_tensor).clone();
  x.index_copy_(0, slots, audio.to(table.scalar_type()));
  return x.unsqueeze(0);
}
void save(const std::filesystem::path& dir, const std::string& prefix, const std::string& name,
          const Tensor& value) {
  save_bf16(dir / (prefix + "." + name + ".bf16"), value);
}
std::vector<Layer> load_layers(const Weights& weights, int count) {
  std::vector<Layer> result;
  result.reserve(size_t(count));
  for (int i = 0; i < count; ++i)
    result.emplace_back(weights, i);
  return result;
}
Tensor tower(const std::filesystem::path& dir, const std::string& name) {
  return read_bf16(dir / (name + ".tower.bf16"), hidden);
}
} // namespace

void capture_decoder(const Weights& weights, const std::filesystem::path& dir) {
  c10::InferenceMode guard;
  auto layer = Layer(weights, 0);
  auto embedding = weights("thinker.model.embed_tokens.weight");
  auto long_audio = tower(dir, "1100").repeat({4, 1}).slice(0, 0, 500).contiguous();
  save_bf16(dir / "long.tower.bf16", long_audio);
  for (const auto* name : {"1", "100", "800", "1100", "long"}) {
    auto audio = tower(dir, name);
    auto ids = prompt(audio.size(0));
    auto x = embed(embedding, audio, ids);
    Cache cache;
    save(dir, name, "prefill", layer_forward(layer, x, cache, 0, true));
    auto step = embedding.select(0, 9707).view({1, 1, hidden});
    save(dir, name, "step", layer_forward(layer, step, cache, int64_t(ids.size()), true));
    save(dir, name, "key", cache.keys.transpose(1, 2));
    save(dir, name, "value", cache.values.transpose(1, 2));
  }
}

void capture_generation(const Weights& weights, const std::filesystem::path& dir) {
  c10::InferenceMode guard;
  at::set_num_threads(4);
  const auto embedding = weights("thinker.model.embed_tokens.weight"),
             head = weights("thinker.lm_head.weight"), norm = weights("thinker.model.norm.weight");
  auto layers = load_layers(weights, 28);
  for (const auto* name : {"1", "100", "800", "1100"}) {
    auto audio = tower(dir, name);
    auto ids = prompt(audio.size(0));
    auto x = embed(embedding, audio, ids);
    std::vector<Cache> caches(28);
    std::vector<uint32_t> tokens;
    int64_t start = 0;
    for (int step = 0; step < 5; ++step) {
      const auto prefix = std::string(name) + "." + std::to_string(step);
      const auto count = x.size(1);
      for (int i = 0; i < 28; ++i) {
        x = layer_forward(layers[size_t(i)], x, caches[size_t(i)], start, true);
        if (step == 0)
          save(dir, prefix, "layer" + std::to_string(i), x);
      }
      save(dir, prefix, "hidden", x);
      auto normalized = rms(x.slice(1, x.size(1) - 1), norm);
      save(dir, prefix, "norm", normalized);
      auto logits = at::linear(normalized, head);
      save(dir, prefix, "logits", logits);
      auto token = logits.argmax().item<int64_t>();
      tokens.push_back(uint32_t(token));
      start += count;
      x = embedding.select(0, token).view({1, 1, hidden});
    }
    std::ofstream out(dir / (std::string(name) + ".tokens"), std::ios::binary);
    TORCH_CHECK(out.write(reinterpret_cast<const char*>(tokens.data()),
                          std::streamsize(tokens.size() * sizeof(uint32_t))),
                "write tokens failed");
  }
}
std::vector<int32_t> generate(const Weights& weights, const Tensor& audio, const std::vector<int32_t>& ids,
                              bool eager) {
  c10::InferenceMode guard;
  const auto embedding = weights("thinker.model.embed_tokens.weight"),
             head = weights("thinker.lm_head.weight"), norm = weights("thinker.model.norm.weight");
  auto layers = load_layers(weights, 28);
  std::vector<Cache> caches(28);
  auto x = embed(embedding, audio, ids);
  std::vector<int32_t> result;
  int64_t start = 0;
  for (int step = 0; step < 256; ++step) {
    const auto count = x.size(1);
    for (int i = 0; i < 28; ++i)
      x = layer_forward(layers[size_t(i)], x, caches[size_t(i)], start, eager);
    auto logits = at::linear(rms(x.slice(1, x.size(1) - 1), norm), head);
    const auto token = logits.argmax().item<int32_t>();
    result.push_back(token);
    if (token == 151643 || token == 151645)
      break;
    start += count;
    x = embedding.select(0, token).view({1, 1, hidden});
  }
  return result;
}
} // namespace asr_ref
