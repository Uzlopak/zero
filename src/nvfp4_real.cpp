#include "nvfp4_gpu.hpp"
#include "gguf.hpp"
#include "nvfp4_codec.hpp"
#include "specialization_ids.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <numeric>
#include <stdexcept>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kHidden = 2304, kIntermediate = 1152, kExperts = 128, kTop = 8;
constexpr std::array kPhaseNames{"route", "gate_up", "down"};

const GgufTensor& tensor(const GgufFile& file, const std::string& name, GgufType type,
                         const std::vector<uint64_t>& shape) {
  for (const auto& entry : file.tensors()) {
    if (entry.name != name) continue;
    if (entry.type != type || entry.shape != shape)
      throw std::runtime_error("unexpected GGUF tensor type or shape: " + name);
    return entry;
  }
  throw std::runtime_error("missing GGUF tensor: " + name);
}

float dot_nvfp4(std::span<const uint8_t> weights, uint32_t row, std::span<const float> x) {
  const size_t row_start = size_t(row) * (x.size() / 64u) * sizeof(BlockNVFP4);
  float sum = 0.0f;
  for (size_t k = 0; k < x.size(); k += 64) {
    BlockNVFP4 block;
    std::memcpy(&block, weights.data() + row_start + k / 64u * sizeof(block), sizeof(block));
    for (uint32_t i = 0; i < 64; ++i) sum += x[k + i] * nvfp4_value(block, i);
  }
  return sum;
}

struct Reference {
  std::vector<float> output;
  std::vector<uint32_t> routed;
  uint32_t unique{};
};

Reference real_reference(const Nvfp4GpuInputs& input, uint32_t batch) {
  Reference result{std::vector<float>(input.input.size()), std::vector<uint32_t>(batch * kTop)};
  std::array<float, kHidden> normalized;
  std::array<float, kExperts> logits;
  std::array<uint32_t, kExperts> order;
  std::array<bool, kExperts> used{};
  std::array<float, kIntermediate> activation;
  for (uint32_t t = 0; t < batch; ++t) {
    const auto x = input.input.subspan(t * kHidden, kHidden);
    const float squares = std::inner_product(x.begin(), x.end(), x.begin(), 0.0f);
    const float inv = 1.0f / std::sqrt(squares / float(kHidden) + 1e-6f);
    for (uint32_t k = 0; k < kHidden; ++k) normalized[k] = x[k] * inv * input.norm[k];
    for (uint32_t e = 0; e < kExperts; ++e) {
      logits[e] = std::inner_product(normalized.begin(), normalized.end(),
                                    input.router.begin() + e * kHidden, 0.0f);
      order[e] = e;
    }
    std::sort(order.begin(), order.end(), [&](uint32_t a, uint32_t b) {
      return logits[a] > logits[b] || (logits[a] == logits[b] && a < b);
    });
    const float largest = logits[order[0]];
    float denominator = 0.0f;
    for (float value : logits) denominator += std::exp(value - largest);
    for (uint32_t slot = 0; slot < kTop; ++slot) {
      const uint32_t expert = order[slot];
      result.routed[t * kTop + slot] = expert;
      result.unique += !used[expert];
      used[expert] = true;
      for (uint32_t row = 0; row < kIntermediate; ++row) {
        const uint32_t first = 2u * expert * kIntermediate + row;
        const float g = dot_nvfp4(input.gate_up, first, normalized);
        const float u = dot_nvfp4(input.gate_up, first + kIntermediate, normalized);
        activation[row] = g / (1.0f + std::exp(-g)) * u;
      }
      const float scale = std::exp(logits[expert] - largest) / denominator *
                          input.gate_scale[expert] * input.down_scale[expert];
      for (uint32_t col = 0; col < kHidden; ++col) {
        const float down = dot_nvfp4(input.down, expert * kHidden + col, activation);
        result.output[t * kHidden + col] += scale * down;
      }
    }
  }
  return result;
}

bool validate(const Nvfp4Gpu& gpu, const Reference& reference, bool xmx, uint32_t layer,
              bool report = true) {
  float error = 0.0f, peak = 0.0f;
  double norm = 0.0, squared_error = 0.0;
  for (size_t i = 0; i < reference.output.size(); ++i) {
    const float actual = gpu.output()[i], expected = reference.output[i];
    if (!std::isfinite(actual) || !std::isfinite(expected))
      throw std::runtime_error("nonfinite GPU or CPU output at index " + std::to_string(i));
    const double delta = double(actual) - expected;
    error = std::max(error, float(std::abs(delta)));
    norm += double(expected) * expected;
    squared_error += delta * delta;
    peak = std::max(peak, std::abs(actual));
  }
  const double relative_l2 = std::sqrt(squared_error / norm);
  const bool routes = std::ranges::equal(reference.routed, gpu.routed_experts());
  // The real model produces tiny values. A pure absolute tolerance would
  // admit empty or partially computed output from the XMX kernel.
  const bool passed = error < 1e-2f && peak > 1e-15f && norm > 0.0 &&
                      (!xmx || (routes && relative_l2 < 0.02));
  if (report || !passed)
    std::cout << "accuracy layer=" << layer << " max_abs_err=" << std::scientific << error
              << " relative_l2=" << relative_l2 << " actual_peak=" << peak
              << " routes_match=" << routes << '\n';
  return passed;
}
} // namespace

int run_real_nvfp4(const std::string& path, uint32_t layer, bool xmx, bool timing,
                   uint32_t requested_grid, bool phased, uint32_t batch,
                   Nvfp4RoutingFixture fixture, Nvfp4CacheMode cache) {
  constexpr uint32_t kProjectedLayers = 48;
  const bool shared = fixture == Nvfp4RoutingFixture::shared;
  if (batch != 4 && (!phased || (batch != 6 && batch != 8)))
    throw std::invalid_argument("real NVFP4 supports batch 4 and phase-split batches 6 and 8");
  if (phased && requested_grid)
    throw std::invalid_argument("--grid-workgroups requires single-dispatch execution");
  if (shared && !phased)
    throw std::invalid_argument("shared-expert fixture requires phase-split execution");
  const auto model = GgufFile::open(path, false);
  const std::string prefix = "blk." + std::to_string(layer) + ".";
  const auto raw = [&](const std::string& name, GgufType type, const std::vector<uint64_t>& shape) {
    const auto& entry = tensor(model, prefix + name, type, shape);
    return std::span(model.data() + entry.byte_offset, entry.byte_size);
  };
  const auto f32 = [&](const std::string& name, const std::vector<uint64_t>& shape) {
    const auto bytes = raw(name, GgufType::F32, shape);
    return std::span(reinterpret_cast<const float*>(bytes.data()), bytes.size_bytes() / sizeof(float));
  };
  std::vector<float> x(batch * kHidden), router(kExperts * kHidden);
  const auto router_raw = f32("ffn_gate_inp.weight", {kHidden, kExperts});
  // Preserve the real-weight harness convention: convert to [expert][channel].
  for (uint32_t k = 0; k < kHidden; ++k)
    for (uint32_t e = 0; e < kExperts; ++e) router[e * kHidden + k] = router_raw[k * kExperts + e];
  // Both layers route the first 4, 6, and 8 prefixes to 14, 16, and 18
  // experts. Each extra token perturbs the same shared signal.
  constexpr std::array<std::array<float, 3>, 4> extensions{{
      {0.033f, 0.45f, 1.5f}, {0.101f, 0.75f, 0.0f},
      {0.119f, 0.45f, 1.0f}, {0.097f, 0.90f, 0.5f}}};
  for (uint32_t t = 0; t < batch; ++t) {
    for (uint32_t k = 0; k < kHidden; ++k) {
      auto& value = x[t * kHidden + k];
      const auto channel = float(k + 1u);
      if (!shared) {
        value = 0.1f * std::sin(0.013f * float((t + 1u) * (k + 1u)));
      } else if (t < 4) {
        value = 0.1f * (std::sin(0.002f * channel) +
                        0.6f * std::sin(0.013f * float((t + 4u) * (k + 1u))));
      } else {
        const auto [frequency, amplitude, phase] = extensions[t - 4];
        value = 0.1f * (std::sin(0.002f * channel) + amplitude * std::sin(frequency * channel + phase));
      }
    }
  }
  const Nvfp4GpuInputs inputs{
    x, f32("ffn_norm.weight", {kHidden}), router,
    f32("ffn_gate_up_exps.scale", {kExperts}), f32("ffn_down_exps.scale", {kExperts}),
    raw("ffn_gate_up_exps.weight", GgufType::NVFP4, {kHidden, 2 * kIntermediate, kExperts}),
    raw("ffn_down_exps.weight", GgufType::NVFP4, {kIntermediate, kHidden, kExperts}), true
  };
  Nvfp4Gpu gpu({batch, kHidden, kIntermediate, kExperts, 1}, inputs, xmx, timing, phased, cache);
  std::cout << "real_model layer=" << layer << " routing_fixture=" << (shared ? "shared" : "spread")
            << " l2=" << (cache == Nvfp4CacheMode::warm ? "warm" : "cold")
            << " format=NVFP4 kernel="
            << (phased ? "phase-split" : xmx ? "xmx" : "scalar")
            << " activation=" << (gpu.uses_xmx_int8() ? "int8" : "fp16")
            << " hidden=" << kHidden << " intermediate=" << kIntermediate
            << " experts=" << kExperts << " top_k=" << kTop
            << " gate_storage=" << (phased ? (batch > 4 ? "interleaved_upload" : "split_payload_upload")
                                           : gpu.gate_imported() ? "external_host" : "fallback_memcpy")
            << " down_storage=" << (phased ? "split_payload_upload"
                                           : gpu.down_imported() ? "external_host" : "fallback_memcpy")
            << '\n';
  uint32_t grid = 0;
  if (phased) {
    gpu.phase_diagnostics();
  } else {
    const auto diag = gpu.diagnostics();
    std::cout << "pipeline subgroup=" << diag.subgroup_size << " registers=" << diag.registers
              << " spills=" << diag.spills << " fills=" << diag.fills << " slm_bytes=" << diag.slm_bytes
              << " stats_available=" << diag.available << std::endl;
    if (xmx) require_xmx_diagnostics(diag, gpu.uses_xmx_int8());
    const uint32_t grid_limit = xmx ? xmx_grid_limit(diag.slm_bytes) : 24u;
    grid = requested_grid ? requested_grid : grid_limit;
    if (grid < 2 || grid > grid_limit) throw std::invalid_argument("real NVFP4 grid exceeds supported bounds");
    if (xmx) std::cout << "rounded_slm_bytes=" << std::bit_ceil(std::max(1024u, diag.slm_bytes))
                       << " grid_limit=" << grid_limit << '\n';
  }
  const Reference expected = real_reference(inputs, batch);
  const uint32_t shared_experts = batch + 10u;
  if (shared && expected.unique != shared_experts)
    throw std::runtime_error("shared-expert fixture expected U=" + std::to_string(shared_experts) +
                             ", got U=" + std::to_string(expected.unique));
  gpu.dispatch(phased ? 0u : 2u);
  if (xmx && !validate(gpu, expected, true, layer)) return 1;
  if (!timing) return 0;
  if (!phased)
    for (uint32_t i = 1; i < 100; ++i) gpu.dispatch(2);
  for (uint32_t i = 0; i < 5; ++i) gpu.dispatch(grid);
  if (xmx && !validate(gpu, expected, true, layer)) return 1;
  std::array<double, 30> times;
  std::array<std::array<double, times.size()>, kPhaseNames.size()> phase_times{};
  for (size_t run = 0; run < times.size(); ++run) {
    times[run] = gpu.dispatch(grid);
    if (phased) {
      const auto sample = gpu.phase_ms();
      for (size_t phase = 0; phase < sample.size(); ++phase) phase_times[phase][run] = sample[phase];
    }
    if (xmx && !validate(gpu, expected, true, layer, false)) return 1;
  }
  if (!validate(gpu, expected, xmx, layer)) return 1;
  std::sort(times.begin(), times.end());
  const double median = times[14];
  const double projected_ms = kProjectedLayers * median;
  const double bytes_per_expert = double(inputs.gate_up.size() + inputs.down.size()) / kExperts;
  std::cout << std::fixed << std::setprecision(6) << "M=" << batch << ' ';
  if (phased) {
    const auto capacity = std::min(kExperts, batch * kTop);
    std::cout << "execution=phase-split"
              << " route_logits_workgroups=" << batch * MOE_PHASE_ROUTE_EXPERT_GROUPS
              << " route_finalize_workgroups=1"
              << " gate_up_workgroups=" << capacity * kIntermediate / MOE_PHASE_ROWS_PER_WORKGROUP
              << " down_workgroups=" << capacity * kHidden / MOE_PHASE_ROWS_PER_WORKGROUP
                                            * MOE_PHASE_DOWN_K_SPLITS;
  }
  else std::cout << "grid_workgroups=" << grid;
  std::cout
            << " U=" << expected.unique << " min_ms=" << times.front()
            << " median_ms=" << median << " p95_ms=" << times[27]
            << " median_ms_per_token=" << median / batch << '\n'
            << "modeled_unique_expert_GBps=" << expected.unique * bytes_per_expert / median / 1e6
            << " effective_token_expert_GBps=" << batch * kTop * bytes_per_expert / median / 1e6
            << " modeled_unique_weight_MB=" << expected.unique * bytes_per_expert / 1e6 << '\n'
            << "projected_48_layer_pass_ms=" << projected_ms
            << " projected_tokens_per_sec=" << batch * 1000.0 / projected_ms
            << " assumed_tokens_per_pass=" << batch << '\n';
  if (phased) {
    const std::array<double, kPhaseNames.size()> unique_bytes{
        double(inputs.input.size_bytes() + inputs.norm.size_bytes() + inputs.router.size_bytes()),
        double(expected.unique) * inputs.gate_up.size() / kExperts,
        double(expected.unique) * inputs.down.size() / kExperts};
    for (size_t phase = 0; phase < phase_times.size(); ++phase) {
      auto& samples = phase_times[phase];
      std::sort(samples.begin(), samples.end());
      const double ms = samples[14];
      if (!(ms > 0.0)) throw std::runtime_error("phase timestamp interval is zero");
      std::cout << "phase=" << kPhaseNames[phase] << " min_ms=" << samples.front()
                << " median_ms=" << ms << " p95_ms=" << samples[27]
                << " modeled_unique_GBps=" << unique_bytes[phase] / ms / 1e6;
      if (phase != 0)
        std::cout << " effective_token_expert_GBps="
                  << unique_bytes[phase] * batch * kTop / expected.unique / ms / 1e6;
      std::cout << '\n';
    }
  }
  return 0;
}
} // namespace zero
