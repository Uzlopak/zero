#include "encoder_reference.hpp"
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
constexpr int64_t channels = 896, heads = 14, dim = 64, chunk = 100, window = 104;
struct Pair {
  Tensor weight, bias;
};
Pair pair(const Weights& w, const std::string& name) {
  return {w(name + ".weight"), w(name + ".bias")};
}
Tensor linear(const Tensor& x, const Pair& p) {
  return at::linear(x, p.weight, p.bias);
}
Tensor norm(const Tensor& x, const Pair& p) {
  return at::layer_norm(x, {channels}, p.weight, p.bias, 1e-5, true);
}
struct Block {
  Pair pre, post, q, k, v, out, fc1, fc2;
  Block(const Weights& w, int i) {
    const auto p = "thinker.audio_tower.layers." + std::to_string(i) + ".";
    pre = pair(w, p + "self_attn_layer_norm");
    post = pair(w, p + "final_layer_norm");
    q = pair(w, p + "self_attn.q_proj");
    k = pair(w, p + "self_attn.k_proj");
    v = pair(w, p + "self_attn.v_proj");
    out = pair(w, p + "self_attn.out_proj");
    fc1 = pair(w, p + "fc1");
    fc2 = pair(w, p + "fc2");
  }
};
Tensor attention(const Block& b, const Tensor& x, bool eager, Tensor* context = nullptr,
                 bool window_mask = false) {
  const auto n = x.size(0);
  auto q = linear(x, b.q).view({n, heads, dim}).transpose(0, 1).unsqueeze(0);
  auto k = linear(x, b.k).view({n, heads, dim}).transpose(0, 1).unsqueeze(0);
  auto v = linear(x, b.v).view({n, heads, dim}).transpose(0, 1).unsqueeze(0);
  Tensor result;
  if (eager) {
    auto scores = at::matmul(q, k.transpose(-2, -1)) * (1.0 / std::sqrt(double(dim)));
    if (window_mask) {
      auto positions = at::arange(n, at::TensorOptions().dtype(at::kLong));
      auto groups = at::floor_divide(positions, window);
      auto different = groups.unsqueeze(1) != groups.unsqueeze(0);
      auto mask =
          at::zeros({n, n}, x.options()).masked_fill(different, -std::numeric_limits<double>::infinity());
      scores = scores + mask.unsqueeze(0).unsqueeze(0);
    }
    auto probs = at::softmax(scores, -1, at::kFloat).to(q.scalar_type());
    result = at::matmul(probs, v);
  } else
    result = at::scaled_dot_product_attention(q, k, v, {}, 0.0, false);
  result = result.transpose(1, 2).contiguous().view({n, channels});
  if (context)
    *context = result;
  return linear(result, b.out);
}
Tensor first_attention(const Block& b, const Tensor& x, bool eager, Tensor* context = nullptr,
                       bool window_mask = false) {
  return x + attention(b, norm(x, b.pre), eager, context, window_mask);
}
Tensor block(const Block& b, const Tensor& x, bool eager, bool window_mask = false) {
  auto residual = first_attention(b, x, eager, nullptr, window_mask);
  return residual + linear(at::gelu(linear(norm(residual, b.post), b.fc1)), b.fc2);
}
std::vector<Block> load_blocks(const Weights& w) {
  std::vector<Block> blocks;
  blocks.reserve(18);
  for (int i = 0; i < 18; ++i)
    blocks.emplace_back(w, i);
  return blocks;
}
Tensor stem(const Weights& w, const Tensor& mel) {
  TORCH_CHECK(mel.dim() == 2 && mel.size(0) == 128 && mel.size(1) > 0, "expected mel [128,frames]");
  const int64_t frames = mel.size(1), count = (frames + chunk - 1) / chunk,
                physical = std::min(chunk, frames);
  auto padded = at::zeros({count, 1, 128, physical}, mel.options().dtype(at::kBFloat16));
  for (int64_t i = 0; i < count; ++i) {
    const auto n = std::min(chunk, frames - i * chunk);
    padded.select(0, i).select(0, 0).slice(1, 0, n).copy_(
        mel.slice(1, i * chunk, i * chunk + n).to(at::kBFloat16));
  }
  auto x = padded;
  for (int i = 1; i <= 3; ++i) {
    const auto p = pair(w, "thinker.audio_tower.conv2d" + std::to_string(i));
    x = at::gelu(at::conv2d(x, p.weight, p.bias, {2, 2}, {1, 1}, {1, 1}, 1));
  }
  const int64_t t = x.size(3);
  x = x.permute({0, 3, 1, 2}).contiguous().view({count, t, -1});
  x = at::linear(x, w("thinker.audio_tower.conv_out.weight"));
  auto rates = at::exp(at::arange(channels / 2, at::TensorOptions().dtype(at::kFloat)) *
                       (-std::log(10000.0) / double(channels / 2 - 1)));
  auto times = at::arange(t, at::TensorOptions().dtype(at::kLong)).to(at::kFloat);
  auto scaled = times.unsqueeze(1) * rates.unsqueeze(0);
  auto positions = at::cat({scaled.sin(), scaled.cos()}, 1).to(x.scalar_type()).unsqueeze(0);
  x = x + positions;
  std::vector<Tensor> rows;
  rows.reserve(size_t(count));
  for (int64_t i = 0; i < count; ++i) {
    const auto n = std::min(chunk, frames - i * chunk);
    rows.push_back(x.select(0, i).slice(0, 0, (n + 7) / 8));
  }
  return at::cat(rows, 0);
}
Tensor project(const Weights& w, const Tensor& x) {
  const std::string p = "thinker.audio_tower.";
  return linear(at::gelu(linear(norm(x, pair(w, p + "ln_post")), pair(w, p + "proj1"))),
                pair(w, p + "proj2"));
}
Tensor run_encoder(const Weights& w, const Tensor& rows, const std::vector<Block>& blocks, bool eager) {
  std::vector<Tensor> output;
  const int64_t stride = eager ? window : rows.size(0);
  for (int64_t start = 0; start < rows.size(0); start += stride) {
    auto x = rows.slice(0, start, std::min(start + stride, rows.size(0)));
    for (const auto& b : blocks)
      x = block(b, x, eager);
    output.push_back(project(w, x));
  }
  return at::cat(output, 0);
}
void save(const std::filesystem::path& dir, const std::string& name, const Tensor& t) {
  save_bf16(dir / (name + ".bf16"), t);
}
void save_float(const std::filesystem::path& path, const Tensor& input) {
  auto x = input.contiguous();
  std::ofstream out(path, std::ios::binary);
  TORCH_CHECK(out.write(reinterpret_cast<const char*>(x.data_ptr<float>()), std::streamsize(x.nbytes())),
              "write mel failed");
}
void save_pair(const std::filesystem::path& dir, const std::string& name, const Pair& p) {
  save(dir, name + ".weight", p.weight);
  save(dir, name + ".bias", p.bias);
}
} // namespace

at::Tensor encode(const Weights& weights, const at::Tensor& mel, bool eager) {
  c10::InferenceMode guard;
  auto x = stem(weights, mel);
  for (const auto& b : load_blocks(weights))
    x = block(b, x, eager, eager);
  return project(weights, x);
}
void capture_encoder(const Weights& weights, const at::Tensor& mel, const std::filesystem::path& dir,
                     bool encoder) {
  c10::InferenceMode guard;
  at::set_num_threads(4);
  TORCH_CHECK(mel.dim() == 2 && mel.size(0) == 128 && mel.size(1) >= 1100 && mel.scalar_type() == at::kFloat,
              "capture requires float32 [128,>=1100] mel");
  std::vector<Block> blocks;
  if (encoder)
    blocks = load_blocks(weights);
  for (int64_t frames : {1, 8, 9, 99, 100, 101, 201, 246, 799, 800, 801, 1100}) {
    auto input = mel.slice(1, 0, frames).contiguous();
    const auto prefix = std::to_string(frames);
    save_float(dir / (prefix + ".mel.f32"), input);
    auto rows = stem(weights, input);
    save(dir, prefix + ".rows", rows);
    if (!encoder)
      continue;
    const auto& first = blocks.front();
    std::vector<Tensor> attention_rows, block_rows;
    for (int64_t start = 0; start < rows.size(0); start += window) {
      auto x = rows.slice(0, start, std::min(start + window, rows.size(0)));
      attention_rows.push_back(first_attention(first, x, true));
      block_rows.push_back(block(first, x, true));
    }
    save(dir, prefix + ".attention", at::cat(attention_rows, 0));
    save(dir, prefix + ".block", at::cat(block_rows, 0));
    save(dir, prefix + ".tower", run_encoder(weights, rows, blocks, true));
    if (frames != 1100)
      continue;
    save_pair(dir, "norm", first.pre);
    save_pair(dir, "q", first.q);
    save_pair(dir, "k", first.k);
    save_pair(dir, "v", first.v);
    save_pair(dir, "out", first.out);
    for (int n : {1, 2, 13, 39, 103, 104}) {
      const auto name = std::to_string(n);
      auto x = rows.slice(0, 0, n), normalized = norm(x, first.pre);
      save(dir, name + ".input", x);
      save(dir, name + ".norm", normalized);
      save(dir, name + ".q", linear(normalized, first.q));
      save(dir, name + ".k", linear(normalized, first.k));
      save(dir, name + ".v", linear(normalized, first.v));
      Tensor context;
      auto result = first_attention(first, x, true, &context);
      save(dir, name + ".context", context);
      save(dir, name + ".result", result);
    }
  }
}
} // namespace asr_ref
