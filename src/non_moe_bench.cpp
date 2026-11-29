#include "inkling_kernels.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <optional>
#include <stdexcept>

namespace zero {
namespace {
constexpr uint32_t kWarmups = 5, kSamples = 30;

class ModelWeights {
 public:
  explicit ModelWeights(const GgufFile& file) : file_(file) {}
  const GgufTensor& tensor(const std::string& name) const {
    const auto found = std::ranges::find(file_.tensors(), name, &GgufTensor::name);
    if (found == file_.tensors().end()) throw std::runtime_error("Missing GGUF tensor " + name);
    return *found;
  }
  MatrixWeights matrix(const std::string& name) const {
    const auto& t = tensor(name);
    if (t.shape.empty() || t.shape.size() > 2 || t.shape[0] > UINT32_MAX ||
        (t.shape.size() == 2 && t.shape[1] > UINT32_MAX))
      throw std::runtime_error("Expected a matrix for " + name);
    return {uint32_t(t.shape[0]), t.shape.size() == 2 ? uint32_t(t.shape[1]) : 1,
            t.type, {file_.data() + t.byte_offset, t.byte_size}};
  }
  std::vector<float> f32(const std::string& name, size_t size) const {
    const auto w = matrix(name);
    if (w.type != GgufType::F32 || w.raw.size() != size * sizeof(float))
      throw std::runtime_error("Unexpected GGUF F32 tensor size for " + name);
    std::vector<float> data(size);
    std::memcpy(data.data(), w.raw.data(), w.raw.size());
    return data;
  }
  const GgufMetadata& meta(std::string_view key) const {
    return file_.metadata().at("inkling2_loop." + std::string(key));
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
  const double i = p * (sorted.size() - 1);
  const size_t low = size_t(i), high = size_t(std::ceil(i));
  return std::lerp(sorted[low], sorted[high], i - low);
}

void time_graph(std::string_view label, InklingKernels& ops) {
  auto& batch = ops.batch();
  batch.run();
  const auto errors = ops.verify();
  const auto& measurements = batch.measurements();
  for (uint32_t i = 1; i < kWarmups; ++i) batch.run();

  // Two timestamps measure the normal graph. Per-dispatch profiling is a
  // separate pass because compute timestamp writes can drain earlier work.
  std::vector<double> total, profiled_total, inside, gaps, gqa;
  std::vector<std::vector<double>> samples(measurements.size());
  for (uint32_t i = 0; i < kSamples; ++i) {
    batch.run();
    total.push_back(batch.timings().total_ms);
  }
  for (uint32_t i = 0; i < kSamples; ++i) {
    batch.run(true);
    const auto t = batch.timings();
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
    gaps.push_back(t.total_ms - sum);
  }
  ops.verify();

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
              << '\t' << std::setprecision(2) << (median == 0 ? 0.0 : bytes / median / 1e6)
              << '\t' << diag.registers << '\t' << diag.spills << '\t' << diag.fills
              << '\t' << diag.slm_bytes << '\t' << diag.send_count << '\t' << diag.cycle_count
              << '\t';
    if (name == "attention.gqa_partials") std::cout << "checked by merge";
    else std::cout << std::scientific << std::setprecision(6) << errors.at(name);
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
}

void benchmark_layer(VkDeviceContext& ctx, const ModelWeights& model, uint32_t layer) {
  const auto h = uint32_t(model.meta("embedding_length").integer);
  const auto taps = uint32_t(model.meta("shortconv.l_cache").integer);
  const auto layer_block = uint32_t(model.meta("attn_res.block_size").integer);
  const uint32_t qh = model.meta("attention.head_count").int32_at(layer);
  const uint32_t kvh = model.meta("attention.head_count_kv").int32_at(layer);
  const auto& pattern = model.meta("attention.sliding_window_pattern");
  const bool sliding = pattern.array_bytes[layer] != 0;
  const auto d = uint32_t(model.meta(sliding ? "attention.key_length_swa" : "attention.key_length").integer);
  const auto swa = uint32_t(model.meta("attention.sliding_window").integer);
  const auto rel_width = uint32_t(model.meta("attention.relative_length").integer);
  const auto rel_extent = sliding ? swa : uint32_t(model.meta("attention.relative_extent").integer);
  constexpr uint32_t context = 1024;
  const uint32_t qw = qh * d, kw = kvh * d;
  const bool loop = layer >= model.meta("loop.start").integer && layer < model.meta("loop.end").integer;
  const float eps = model.meta("attention.layer_norm_rms_epsilon").real;
  const std::string prefix = "blk." + std::to_string(layer) + '.';
  auto matrix = [&](const std::string& name) { return model.matrix(prefix + name + ".weight"); };
  auto weights = [&](const std::string& name, size_t count) {
    return model.f32(prefix + name + ".weight", count);
  };

  InklingKernels ops(ctx, eps);
  auto init = [&](size_t n, uint32_t seed, float scale = 0.35f) -> const KernelValue& {
    return ops.input(fixture(n, seed + 1013904223u * layer, scale));
  };
  const auto& x = init(h, 1);
  const bool block_start = layer % layer_block == 0;
  const uint32_t ffn_depth = layer / layer_block + 1;
  const auto& history = init(size_t(h) * ffn_depth, 14);
  const KernelValue* attn_input = &x;
  if (layer != 0) {
    const auto& earlier_blocks = init(size_t(h) * (block_start ? ffn_depth - 1 : ffn_depth), 14);
    attn_input = &ops.depth_mix("attn_res_query", x, earlier_blocks, matrix("attn_res_query"));
  }
  const KernelValue* messages = nullptr;
  if (loop) {
    const auto& bank_out = init(h, 3);
    const auto bank_blocks = (model.meta("loop.end").integer - model.meta("loop.start").integer) /
                             layer_block - 1;
    const auto& bank = init(size_t(h) * bank_blocks, 4);
    messages = &ops.depth_mix("loop_msg_query", bank_out, bank, matrix("loop_msg_query"));
  }
  auto control = [&](const KernelValue& value, std::string branch, uint32_t row)
      -> const KernelValue& {
    if (!messages) return value;
    const auto base = "loop_" + branch;
    return ops.loop_gate(base, value, *messages, matrix(base + "_ctrl_down"),
                        matrix(base + "_ctrl_gain"), matrix(base + "_ctrl_forget"), row);
  };
  const auto& aq = control(!sliding ? ops.select_row("attn_mix_q", *attn_input, h, 0) : *attn_input, "q", 0);
  const auto& ak = !sliding ? ops.select_row("attn_mix_k", *attn_input, h, 1) : *attn_input;
  const auto& av = !sliding ? ops.select_row("attn_mix_v", *attn_input, h, 2) : *attn_input;
  const auto& qin = ops.norm(sliding ? "attn_norm.q" : "attn_q_inp_norm",1,h,aq,
                             weights(sliding ? "attn_norm" : "attn_q_inp_norm",h));
  const auto& kin = sliding && !loop ? qin : ops.norm(sliding ? "attn_norm.k" : "attn_k_inp_norm",
      1,h,control(ak,"k",1),weights(sliding ? "attn_norm" : "attn_k_inp_norm",h));
  const auto& vin = sliding && !loop ? qin : ops.norm(sliding ? "attn_norm.v" : "attn_v_inp_norm",
      1,h,control(av,"v",2),weights(sliding ? "attn_norm" : "attn_v_inp_norm",h));

  auto dense = [&](const char* name, const KernelValue& input) -> const KernelValue& {
    return ops.dense(name, 1, input, matrix(name));
  };
  auto conv = [&](const std::string& name, uint32_t channels, const KernelValue& in, uint32_t seed,
                  const KernelValue* dynamic = nullptr) -> const KernelValue& {
    return ops.convolve(name,1,channels,taps,in,weights(name,channels*taps),init(channels*(taps-1),seed),
                        dynamic ? kvh : 0, dynamic).output;
  };

  const auto [q, k, v] = ops.qkv(1, {&qin,&kin,&vin},
                                  {matrix("attn_q"),matrix("attn_k"),matrix("attn_v")});
  const auto& r = dense("attn_rel", qin);
  const auto& sink = dense("attn_sink_proj", qin);
  const float q_clip = model.meta("attention.qk_clip").real;
  const float r_clip = model.meta("attention.relative_clip").real;
  const float tau = sliding ? 1.0f : 1.0f + float(model.meta("attention.log_scale_alpha").real) *
      std::log(std::max(1.0f, context / float(model.meta("attention.log_scale_floor").integer)));
  const auto& qc = ops.clip("attn_q_clip",qh,d,*q,q_clip,tau,weights("attn_q_clip",qw));
  const auto& kc = ops.clip("attn_k_clip",kvh,d, conv("attn_k_conv",kw,*k,5,
                            sliding ? nullptr : &dense("attn_k_conv_proj",kin)),q_clip,1.0f);
  const auto& vn = ops.norm("attn_v_rms",kvh,d,conv("attn_v_conv",kw,*v,6,
                            sliding ? nullptr : &dense("attn_v_conv_proj",vin)));
  const auto& rc = ops.clip("attn_rel_clip",qh,rel_width,r,r_clip,tau,
                            weights("attn_rel_clip",qh*rel_width));
  const auto& bias = ops.input(weights("attn_rel_bias",size_t(rel_width)*rel_extent));
  const auto& attn = ops.attention({1,d,qh,kvh,context-1,context,sliding ? swa : 0,rel_width,rel_extent},
      qc,kc,vn,init(size_t(kw)*context,7,0.8f),init(size_t(kw)*context,8,1.0f),rc,bias,sink,true);
  const auto& gated = ops.elementwise("attn_sigmoid_gate",attn,dense("attn_gate",qin),true);
  const auto& attn_out = conv("attn_post_conv",h,dense("attn_output",gated),9);
  const auto& ffn_input = block_start ? attn_out : ops.elementwise("attn_residual",attn_out,x,false);
  const auto& ffn_mixed = ops.depth_mix("ffn_res_query",ffn_input,history,matrix("ffn_res_query"));
  ops.norm("ffn_norm",1,h,control(ffn_mixed,"ffn",3),weights("ffn_norm",h));
  // A deterministic MoE output is supplied to time the post-FFN ShortConv alone.
  conv("ffn_post_conv",h,init(h,11),12);
  time_graph("Layer " + std::to_string(layer) + (loop ? " loop pass" : "") +
             (sliding ? " SWA" : " full") + " M=1 KV=1024", ops);
}

void benchmark_embedding_and_head(VkDeviceContext& ctx, const ModelWeights& model) {
  const auto h = uint32_t(model.meta("embedding_length").integer);
  const float eps = model.meta("attention.layer_norm_rms_epsilon").real;
  {
    InklingKernels ops(ctx, eps);
    const std::array<uint32_t,1> token{99116};
    ops.embedding(token, model.matrix("token_embd.weight"));
    time_graph("Q8_0 embedding M=1 token=99116", ops);
  }
  {
    InklingKernels ops(ctx, eps);
    const auto& hidden = ops.input(fixture(h,1,0.35f));
    const auto& previous = ops.input(fixture(size_t(h)*3,6,0.35f));
    const auto& mixed = ops.depth_mix("output_res_query",hidden,previous,model.matrix("output_res_query.weight"));
    const auto& norm = ops.norm("output_norm",1,h,mixed,model.f32("output_norm.weight",h));
    const auto w = model.matrix("output.weight");
    const auto& logits = ops.dense("lm_head_q8",1,norm,w,true);
    ops.logit_softcap(logits,model.meta("final_logit_softcapping").real);
    time_graph("Q8_0 LM head M=1 K=" + std::to_string(w.k) + " N=" + std::to_string(w.n), ops);
  }
}
}

int benchmark_non_moe(const std::string& path, std::optional<uint32_t> layer) {
  const auto file = GgufFile::open(path);
  if (file.metadata().at("general.architecture").text != "inkling2_loop")
    throw std::invalid_argument("--bench-non-moe requires an inkling2_loop GGUF");
  const ModelWeights model(file);
  VkDeviceContext ctx;
  std::cout << "Step 15C real GGUF weights with deterministic activations and recurrent state"
            << " | GPU=" << ctx.properties().deviceName << " | Vulkan timestamps"
            << " | back-to-back runs, upload and CPU validation outside timestamps\n";
  if (layer) {
    if (*layer != 0 && *layer != 1 && *layer != 6 && *layer != 17)
      throw std::invalid_argument("non-MoE benchmark layer must be 0, 1, 6, or 17");
    benchmark_layer(ctx,model,*layer);
  } else {
    benchmark_layer(ctx,model,0);
    benchmark_layer(ctx,model,6);
    benchmark_embedding_and_head(ctx,model);
  }
  return 0;
}
}
