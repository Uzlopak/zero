#include "inkling_kernels.hpp"
#include "model_weights.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <optional>

namespace zero {
namespace {
constexpr uint32_t kWarmups = 5, kSamples = 30;

class BenchWeights {
 public:
  explicit BenchWeights(const GgufFile& file) : file_(file) {}
  Result<const GgufTensor*> tensor(const std::string& name) const {
    const auto found = std::ranges::find(file_.tensors(), name, &GgufTensor::name);
    if (found == file_.tensors().end()) return failure("Missing GGUF tensor " + name);
    return &*found;
  }
  Result<MatrixWeights> matrix(const std::string& name) const {
    ZERO_ASSIGN(entry, tensor(name));
    const auto& t = *entry;
    if (t.shape.empty() || t.shape.size() > 2 || t.shape[0] > UINT32_MAX ||
        (t.shape.size() == 2 && t.shape[1] > UINT32_MAX))
      return failure("Expected a matrix for " + name);
    if (t.byte_offset > file_.mapped_size() || t.byte_size > file_.mapped_size() - t.byte_offset)
      return failure("GGUF tensor is outside the mapped file", ErrorCode::io);
    return MatrixWeights{uint32_t(t.shape[0]), t.shape.size() == 2 ? uint32_t(t.shape[1]) : 1,
            t.type, {file_.data() + t.byte_offset, t.byte_size}};
  }
  Result<std::vector<float>> f32(const std::string& name, size_t size) const {
    ZERO_ASSIGN(w, matrix(name));
    if (w.type != GgufType::F32 || w.raw.size() != size * sizeof(float))
      return failure("Unexpected GGUF F32 tensor size for " + name);
    std::vector<float> data(size);
    std::memcpy(data.data(), w.raw.data(), w.raw.size());
    return data;
  }
 private:
  const GgufFile& file_;
};

std::vector<float> fixture(size_t count, uint32_t seed, float scale) {
  std::vector<float> result(count);
  for (float& v : result) {
    seed = seed * 1664525u + 1013904223u;
    v = float(int32_t(seed >> 16) - 32768) * (scale / 32768.0f);
  }
  return result;
}

double percentile(const std::vector<double>& sorted, double p) {
  const double i = p * double(sorted.size() - 1);
  const size_t low = size_t(i), high = size_t(std::ceil(i));
  return std::lerp(sorted[low], sorted[high], i - double(low));
}

Status time_graph(std::string_view label, InklingKernels& ops) {
  auto& batch = ops.batch();
  ZERO_CHECK(batch.run());
  ZERO_ASSIGN(errors, ops.verify());
  const auto& measurements = batch.measurements();
  for (uint32_t i = 1; i < kWarmups; ++i) ZERO_CHECK(batch.run());

  // Two timestamps measure the normal graph. Per-dispatch profiling is a
  // separate pass because compute timestamp writes can drain earlier work.
  std::vector<double> total, profiled_total, inside, gaps, gqa;
  std::vector<std::vector<double>> samples(measurements.size());
  for (uint32_t i = 0; i < kSamples; ++i) {
    ZERO_CHECK(batch.run());
    ZERO_ASSIGN(timing, batch.timings());
    total.push_back(timing.total_ms);
  }
  for (uint32_t i = 0; i < kSamples; ++i) {
    ZERO_CHECK(batch.run(true));
    ZERO_ASSIGN(t, batch.timings());
    double partial_start = -1.0;
    for (size_t j = 0; j < samples.size(); ++j) {
      samples[j].push_back(t.dispatch_ms[j]);
      if (measurements[j].name == "attention.gqa_partials") partial_start = t.dispatch_start_ms[j];
      if (measurements[j].name == "attention.gqa")
        gqa.push_back(t.dispatch_ms[j] + (partial_start < 0 ? 0 : t.dispatch_start_ms[j] - partial_start));
    }
    const double sum = std::accumulate(t.dispatch_ms.begin(), t.dispatch_ms.end(), 0.0);
    profiled_total.push_back(t.total_ms);
    inside.push_back(sum);
    ZERO_ASSIGN(idle, t.idle_ms());
    gaps.push_back(idle);
  }
  ZERO_CHECK(ops.verify());

  std::cout << "\n[" << label << "] warmups=" << kWarmups << " samples=" << kSamples << '\n'
            << "kernel\tmin_ms\tmedian_ms\tp95_ms\tmodeled_GB/s\tregs\tspills\tfills\t"
               "SLM_B\tSENDs\tcycles\tmax_abs_err\n";
  for (size_t i = 0; i < samples.size(); ++i) {
    auto& s = samples[i];
    std::ranges::sort(s);
    const auto& [name, diag, bytes] = measurements[i];
    const double median = percentile(s, 0.5);
    std::cout << name << std::fixed << std::setprecision(6)
              << '\t' << s.front() << '\t' << median << '\t' << percentile(s, 0.95)
              << '\t' << std::setprecision(2) << (median == 0 ? 0.0 : double(bytes) / median / 1e6)
              << '\t' << diag.registers << '\t' << diag.spills << '\t' << diag.fills
              << '\t' << diag.slm_bytes << '\t' << diag.send_count << '\t' << diag.cycle_count
              << '\t';
    if (name == "attention.gqa_partials") std::cout << "checked by merge";
    else {
      const auto found = errors.find(name);
      if (found == errors.end()) return failure("Missing validation result for " + name, ErrorCode::validation);
      std::cout << std::scientific << std::setprecision(6) << found->second;
    }
    std::cout << '\n';
  }
  for (auto* series : {&total, &profiled_total, &inside, &gaps, &gqa})
    std::ranges::sort(*series);
  if (!gqa.empty())
    std::cout << std::fixed << std::setprecision(6)
              << "gqa_ms min=" << gqa.front() << " median=" << percentile(gqa, 0.5)
              << " p95=" << percentile(gqa, 0.95) << '\n';
  std::cout << std::fixed << std::setprecision(6)
            << "dispatches=" << measurements.size() << " compute_barriers=" << batch.compute_barriers()
            << " profiled_total_median_ms=" << percentile(profiled_total, 0.5)
            << " profiled_dispatch_sum_median_ms=" << percentile(inside, 0.5)
            << " profiled_gap_median_ms=" << percentile(gaps, 0.5) << '\n';
  std::cout << std::fixed << std::setprecision(6)
            << "total_ms min=" << total.front() << " median=" << percentile(total, 0.5)
            << " p95=" << percentile(total, 0.95) << '\n' << std::flush;
  return {};
}

Status benchmark_layer(VkDeviceContext& ctx, const BenchWeights& model,
                       const ModelConfig& config, uint32_t layer) {
  if (layer >= config.attention.size() || !config.block_span)
    return failure("non-MoE benchmark layer is outside model configuration");
  const auto h = config.hidden, taps = config.taps, layer_block = config.block_span;
  const auto attention = config.attention[layer];
  const auto qh = attention.heads, kvh = attention.kv_heads, d = attention.dim;
  const bool sliding = attention.sliding;
  const auto swa = config.window, rel_width = config.relative;
  const auto rel_extent = sliding ? swa : config.extent;
  constexpr uint32_t context = 1024;
  const uint32_t qw = qh * d, kw = kvh * d;
  const bool loop = layer >= config.loop_start && layer < config.loop_end;
  const std::string prefix = "blk." + std::to_string(layer) + '.';
  auto matrix = [&](const std::string& name) { return model.matrix(prefix + name + ".weight"); };
  auto weights = [&](const std::string& name, size_t count) {
    return model.f32(prefix + name + ".weight", count);
  };
  ZERO_ASSIGN(ops, InklingKernels::create(ctx, config.epsilon));
  auto init = [&](size_t n, uint32_t seed, float scale = 0.35f) {
    return ops.input(fixture(n, seed + 1013904223u * layer, scale));
  };
  ZERO_ASSIGN(x, init(h, 1));
  const bool block_start = layer % layer_block == 0;
  const uint32_t ffn_depth = layer / layer_block + 1;
  ZERO_ASSIGN(history, init(size_t(h) * ffn_depth, 14));
  const KernelValue* attn_input = x;
  if (layer != 0) {
    ZERO_ASSIGN(earlier, init(size_t(h) * (block_start ? ffn_depth - 1 : ffn_depth), 14));
    ZERO_ASSIGN(query, matrix("attn_res_query"));
    ZERO_ASSIGN(mixed, ops.depth_mix("attn_res_query", *x, *earlier, query));
    attn_input = mixed;
  }
  const KernelValue* messages = nullptr;
  if (loop) {
    ZERO_ASSIGN(bank_out, init(h, 3));
    const auto bank_blocks = (config.loop_end - config.loop_start) / layer_block - 1;
    ZERO_ASSIGN(bank, init(size_t(h) * bank_blocks, 4));
    ZERO_ASSIGN(query, matrix("loop_msg_query"));
    ZERO_ASSIGN(mixed, ops.depth_mix("loop_msg_query", *bank_out, *bank, query));
    messages = mixed;
  }
  auto control = [&](const KernelValue& value, const std::string& branch, uint32_t row)
      -> Result<const KernelValue*> {
    if (!messages) return &value;
    const auto base = "loop_" + branch;
    ZERO_ASSIGN(down, matrix(base + "_ctrl_down"));
    ZERO_ASSIGN(gain, matrix(base + "_ctrl_gain"));
    ZERO_ASSIGN(forget, matrix(base + "_ctrl_forget"));
    return ops.loop_gate(base, value, *messages, down, gain, forget, row);
  };
  auto select = [&](const std::string& name, uint32_t row) -> Result<const KernelValue*> {
    if (sliding) return attn_input;
    return ops.select_row(name, *attn_input, h, row);
  };
  ZERO_ASSIGN(qrow, select("attn_mix_q", 0));
  ZERO_ASSIGN(aq, control(*qrow, "q", 0));
  ZERO_ASSIGN(ak, select("attn_mix_k", 1));
  ZERO_ASSIGN(av, select("attn_mix_v", 2));
  const auto norm_input = [&](const std::string& name, const std::string& weight,
                              const KernelValue& value) -> Result<KernelValue*> {
    ZERO_ASSIGN(w, weights(weight, h));
    return ops.norm(name, 1, h, value, w);
  };
  ZERO_ASSIGN(qin, norm_input(sliding ? "attn_norm.q" : "attn_q_inp_norm",
                             sliding ? "attn_norm" : "attn_q_inp_norm", *aq));
  const KernelValue* kin = qin;
  const KernelValue* vin = qin;
  if (!sliding || loop) {
    ZERO_ASSIGN(ck, control(*ak, "k", 1));
    ZERO_ASSIGN(kn, norm_input(sliding ? "attn_norm.k" : "attn_k_inp_norm",
                               sliding ? "attn_norm" : "attn_k_inp_norm", *ck));
    kin = kn;
    ZERO_ASSIGN(cv, control(*av, "v", 2));
    ZERO_ASSIGN(vn, norm_input(sliding ? "attn_norm.v" : "attn_v_inp_norm",
                               sliding ? "attn_norm" : "attn_v_inp_norm", *cv));
    vin = vn;
  }
  auto dense = [&](const char* name, const KernelValue& input) -> Result<KernelValue*> {
    ZERO_ASSIGN(w, matrix(name));
    return ops.dense(name, 1, input, w);
  };
  auto conv = [&](const std::string& name, uint32_t channels, const KernelValue& in,
                  uint32_t seed, const KernelValue* dynamic = nullptr) -> Result<KernelValue*> {
    ZERO_ASSIGN(w, weights(name, size_t(channels) * taps));
    ZERO_ASSIGN(state, init(size_t(channels) * (taps - 1), seed));
    ZERO_ASSIGN(result, ops.convolve(name, 1, channels, taps, in, w, *state,
                                     dynamic ? kvh : 0, dynamic));
    return &result.output;
  };
  ZERO_ASSIGN(qwgt, matrix("attn_q"));
  ZERO_ASSIGN(kwgt, matrix("attn_k"));
  ZERO_ASSIGN(vwgt, matrix("attn_v"));
  ZERO_ASSIGN(qkv, ops.qkv(1, {qin, kin, vin}, {qwgt, kwgt, vwgt}));
  const auto [q, k, v] = qkv;
  ZERO_ASSIGN(r, dense("attn_rel", *qin));
  ZERO_ASSIGN(sink, dense("attn_sink_proj", *qin));
  const float tau = sliding ? 1.0f : 1.0f + config.log_alpha *
      std::log(std::max(1.0f, context / float(config.log_floor)));
  ZERO_ASSIGN(qclip, weights("attn_q_clip", qw));
  ZERO_ASSIGN(qc, ops.clip("attn_q_clip", qh, d, *q, config.qk_clip, tau, qclip));
  const KernelValue* kd = nullptr;
  const KernelValue* vd = nullptr;
  if (!sliding) {
    ZERO_ASSIGN(kt, dense("attn_k_conv_proj", *kin));
    kd = kt;
  }
  ZERO_ASSIGN(kconv, conv("attn_k_conv", kw, *k, 5, kd));
  ZERO_ASSIGN(kc, ops.clip("attn_k_clip", kvh, d, *kconv, config.qk_clip, 1.0f));
  if (!sliding) {
    ZERO_ASSIGN(vt, dense("attn_v_conv_proj", *vin));
    vd = vt;
  }
  ZERO_ASSIGN(vconv, conv("attn_v_conv", kw, *v, 6, vd));
  ZERO_ASSIGN(vn, ops.norm("attn_v_rms", kvh, d, *vconv));
  ZERO_ASSIGN(rclip, weights("attn_rel_clip", size_t(qh) * rel_width));
  ZERO_ASSIGN(rc, ops.clip("attn_rel_clip", qh, rel_width, *r, config.rel_clip, tau, rclip));
  ZERO_ASSIGN(bias_weight, weights("attn_rel_bias", size_t(rel_width) * rel_extent));
  ZERO_ASSIGN(bias, ops.input(bias_weight));
  ZERO_ASSIGN(cache_k, init(size_t(kw) * context, 7, 0.8f));
  ZERO_ASSIGN(cache_v, init(size_t(kw) * context, 8, 1.0f));
  ZERO_ASSIGN(attn, ops.attention({1, d, qh, kvh, context - 1, context, sliding ? swa : 0,
                                  rel_width, rel_extent}, *qc, *kc, *vn, *cache_k, *cache_v,
                                 *rc, *bias, *sink, true));
  ZERO_ASSIGN(gate, dense("attn_gate", *qin));
  ZERO_ASSIGN(gated, ops.elementwise("attn_sigmoid_gate", *attn, *gate, true));
  ZERO_ASSIGN(projected, dense("attn_output", *gated));
  ZERO_ASSIGN(attn_out, conv("attn_post_conv", h, *projected, 9));
  const KernelValue* ffn_input = attn_out;
  if (!block_start) {
    ZERO_ASSIGN(residual, ops.elementwise("attn_residual", *attn_out, *x, false));
    ffn_input = residual;
  }
  ZERO_ASSIGN(ffn_query, matrix("ffn_res_query"));
  ZERO_ASSIGN(ffn_mixed, ops.depth_mix("ffn_res_query", *ffn_input, *history, ffn_query));
  ZERO_ASSIGN(ffn_control, control(*ffn_mixed, "ffn", 3));
  ZERO_ASSIGN(ffn_weight, weights("ffn_norm", h));
  ZERO_CHECK(ops.norm("ffn_norm", 1, h, *ffn_control, ffn_weight));
  // A deterministic MoE output is supplied to time the post-FFN ShortConv alone.
  ZERO_ASSIGN(moe_output, init(h, 11));
  ZERO_CHECK(conv("ffn_post_conv", h, *moe_output, 12));
  return time_graph("Layer " + std::to_string(layer) + (loop ? " loop pass" : "") +
                    (sliding ? " SWA" : " full") + " M=1 KV=1024", ops);
}

Status benchmark_embedding_and_head(VkDeviceContext& ctx, const BenchWeights& model,
                                    const ModelConfig& config) {
  const auto h = config.hidden;
  {
    ZERO_ASSIGN(ops, InklingKernels::create(ctx, config.epsilon));
    const std::array<uint32_t, 1> token{99116};
    ZERO_ASSIGN(w, model.matrix("token_embd.weight"));
    ZERO_CHECK(ops.embedding(token, w));
    ZERO_CHECK(time_graph("Q8_0 embedding M=1 token=99116", ops));
  }
  {
    ZERO_ASSIGN(ops, InklingKernels::create(ctx, config.epsilon));
    ZERO_ASSIGN(hidden, ops.input(fixture(h, 1, 0.35f)));
    ZERO_ASSIGN(previous, ops.input(fixture(size_t(h) * 3, 6, 0.35f)));
    ZERO_ASSIGN(query, model.matrix("output_res_query.weight"));
    ZERO_ASSIGN(mixed, ops.depth_mix("output_res_query", *hidden, *previous, query));
    ZERO_ASSIGN(norm_weight, model.f32("output_norm.weight", h));
    ZERO_ASSIGN(norm, ops.norm("output_norm", 1, h, *mixed, norm_weight));
    ZERO_ASSIGN(w, model.matrix("output.weight"));
    ZERO_ASSIGN(logits, ops.dense("lm_head_q8", 1, *norm, w, true));
    ZERO_CHECK(ops.logit_softcap(*logits, config.softcap));
    ZERO_CHECK(time_graph("Q8_0 LM head M=1 K=" + std::to_string(w.k) + " N=" + std::to_string(w.n), ops));
  }
  return {};
}

Status benchmark_non_moe_checked(const std::string& path, std::optional<uint32_t> layer) {
  ZERO_ASSIGN(file, GgufFile::open(path));
  const auto architecture = file.metadata().find("general.architecture");
  if (architecture == file.metadata().end() || architecture->second.text != "inkling2_loop")
    return failure("--bench-non-moe requires an inkling2_loop GGUF");
  if (layer && *layer != 0 && *layer != 1 && *layer != 6 && *layer != 17)
    return failure("non-MoE benchmark layer must be 0, 1, 6, or 17");
  ZERO_ASSIGN(config, ModelConfig::create(file));
  const BenchWeights model(file);
  ZERO_ASSIGN(ctx, VkDeviceContext::create());
  std::cout << "Step 15C real GGUF weights with deterministic activations and recurrent state"
            << " | GPU=" << ctx.properties().deviceName << " | Vulkan timestamps"
            << " | back-to-back runs, upload and CPU validation outside timestamps\n";
  if (layer) {
    ZERO_CHECK(benchmark_layer(ctx, model, config, *layer));
  } else {
    ZERO_CHECK(benchmark_layer(ctx, model, config, 0));
    ZERO_CHECK(benchmark_layer(ctx, model, config, 6));
    ZERO_CHECK(benchmark_embedding_and_head(ctx, model, config));
  }
  return {};
}
}

int benchmark_non_moe(const std::string& path, std::optional<uint32_t> layer) {
  const auto result = benchmark_non_moe_checked(path, layer);
  if (result) return 0;
  std::cerr << "non_moe_bench: " << result.error().message << '\n';
  return 1;
}
}
