#include "test_support.hpp"
#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <cstdlib>
#include <limits>
#include <numeric>
#include <iostream>
#include <vector>

namespace zero {
namespace {
float reference_weight(std::span<const uint8_t> row, size_t column) {
  auto block = row.subspan(column / 64 * 36, 36);
  const auto within = column % 64;
  const auto group = within / 16;
  const uint8_t scale = block[group];
  if (scale == 0x7f) return 0.0f;
  const int exponent = (scale >> 3) & 15;
  const int mantissa = scale & 7;
  const float multiplier = exponent == 0 ? std::ldexp(float(mantissa), -9)
      : std::ldexp(1.0f + float(mantissa) / 8.0f, exponent - 7);
  const uint8_t packed = block[4 + group * 8 + within % 8];
  const std::array<float, 16> e2m1{0, 0.5f, 1, 1.5f, 2, 3, 4, 6,
                                   0, -0.5f, -1, -1.5f, -2, -3, -4, -6};
  return multiplier * e2m1[within % 16 < 8 ? packed & 15 : packed >> 4];
}

float reference_dot(std::span<const uint8_t> matrix, size_t row, std::span<const float> x, bool q8) {
  const size_t stride = x.size() / 64 * (q8 ? 68 : 36);
  const auto raw = matrix.subspan(row * stride, stride);
  if (q8) return test_value(q8_dot_row(raw, x));
  double sum = 0.0;
  for (size_t k = 0; k < x.size(); ++k) sum += double(x[k]) * reference_weight(raw, k);
  return float(sum);
}

float sigmoid(float x) { return float(1.0 / (1.0 + std::exp(-double(x)))); }

struct Reference {
  std::vector<float> output;
  std::vector<ModelMoeRoute> routes;
};

Reference reference(ModelMoeSpec s, ModelMoeInputs weights, std::span<const float> x) {
  std::vector<uint32_t> order(s.experts);
  std::iota(order.begin(), order.end(), 0u);
  std::vector<float> scores(s.experts), probabilities(s.experts);
  for (uint32_t e : order) {
    const auto row = weights.router.subspan(size_t(e) * s.hidden, s.hidden);
    probabilities[e] = sigmoid(std::inner_product(row.begin(), row.end(), x.begin(), 0.0f));
    scores[e] = probabilities[e] + weights.bias[e];
  }
  std::stable_sort(order.begin(), order.end(), [&](uint32_t a, uint32_t b) { return scores[a] > scores[b]; });
  order.resize(s.top);
  float sum = 0.0f;
  for (uint32_t e : order) sum += probabilities[e];
  const float denominator = sum + 1e-20f;

  Reference result{std::vector<float>(s.hidden), {}};
  std::vector<float> activation(s.intermediate);
  for (uint32_t e : order) {
    const float probability = probabilities[e] / denominator * s.route_scale;
    result.routes.push_back({e, probability});
    for (uint32_t i = 0; i < s.intermediate; ++i) {
      const size_t row = size_t(e) * 2 * s.intermediate + i;
      const float gate = reference_dot(weights.gate_up, row, x, weights.q8) * weights.gate_scale[e];
      const float up = reference_dot(weights.gate_up, row + s.intermediate, x, weights.q8) * weights.gate_scale[e];
      activation[i] = s.beta * std::tanh(gate / s.beta) * sigmoid(gate) *
                      s.linear_beta * std::tanh(up / s.linear_beta);
    }
    for (uint32_t i = 0; i < s.hidden; ++i) {
      const float down = reference_dot(weights.down, size_t(e) * s.hidden + i, activation, weights.q8);
      result.output[i] += down * weights.down_scale[e] * probability;
    }
  }
  return result;
}

std::vector<uint8_t> fixture(size_t blocks, size_t seed) {
  const std::array<uint8_t, 8> scales{0x00, 0x7f, 0x02, 0x08, 0x10, 0x15, 0x1c, 0x26};
  std::vector<uint8_t> raw(blocks * 36);
  for (size_t b = 0; b < blocks; ++b) {
    for (size_t i = 0; i < 4; ++i) raw[b * 36 + i] = scales[(b + 3 * i + seed) % scales.size()];
    for (size_t i = 0; i < 32; ++i) {
      const auto low = (3 * b + 5 * i + 7 * (b / 64) + seed) % 16;
      const auto high = (7 * b + 3 * i + i / 8 + seed) % 16;
      raw[b * 36 + 4 + i] = uint8_t(low | (high << 4));
    }
  }
  return raw;
}

std::vector<uint8_t> q8_fixture(size_t rows, size_t seed) {
  const std::array<uint16_t, 5> scales{0, 0x2000, 0x9800, 0x1a00, 0x2110};
  std::vector<uint8_t> raw(rows * 68);
  for (size_t block = 0; block < rows * 2; ++block) {
    const uint16_t scale = scales[(block + 2 * (block / 128) + seed) % scales.size()];
    raw[block * 34] = uint8_t(scale);
    raw[block * 34 + 1] = uint8_t(scale >> 8);
    for (size_t i = 0; i < 32; ++i)
      raw[block * 34 + 2 + i] = uint8_t(block * 53 + i * 37 + seed);
  }
  return raw;
}

void check_narrow_route_selection(VkDeviceContext& ctx) {
  constexpr uint32_t rows=3, experts=512, top=8;
  auto logits=test_value(kernel_buffer(ctx,rows*experts*sizeof(float)));
  auto bias=test_value(kernel_buffer(ctx,experts*sizeof(float)));
  auto routes=test_value(kernel_buffer(ctx,rows*top*sizeof(ModelMoeRoute)));
  auto error=test_value(kernel_buffer(ctx,sizeof(uint32_t)));
  auto params=test_value(kernel_upload<float>(ctx,std::array{1.f,1.f,1.75f}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,2u,0u,0u}));
  std::fill_n(bias.data<float>(),experts,0.f);
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("narrow route selection","inkling_moe_route",{rows,64,64,experts,1},{rows,1,1},
      {{0,error,true},{1,bias},{7,logits},{8,params},{9,routes,true},{10,step}}));
  test_require(batch.measurements().front().diagnostics.subgroup_size==8,"routing must use SIMD8");
  for (uint32_t first : {504u,256u}) {
    std::fill_n(logits.data<float>(),rows*experts,0.f);
    // Every winner is in the second mask word; ties require ascending expert IDs.
    std::fill_n(logits.data<float>()+first,top,1.f);
    *error.data<uint32_t>()=0;
    test_ok(batch.run());
    for (uint32_t rank=0; rank<top; ++rank) {
      const auto selected=routes.data<ModelMoeRoute>()[rank];
      test_require(selected.expert==first+rank,"SIMD8 routing lost a high expert or repeated a pick");
      test_require(std::abs(selected.weight-1.75f/top)<1e-6f,"SIMD8 routing changed normalization");
      test_require(routes.data<ModelMoeRoute>()[top+rank].expert==rank,"SIMD8 routing changed tie order");
      const auto inactive=routes.data<ModelMoeRoute>()[2*top+rank];
      test_require(inactive.expert==UINT32_MAX && inactive.weight==0,"SIMD8 routing wrote inactive rows");
    }
    test_require(*error.data<uint32_t>()==0,"SIMD8 routing published a spurious error");
  }
}

void check_activation_components(VkDeviceContext& ctx) {
  constexpr uint32_t rows = 2, width = 512, values = rows * width;
  std::array<float, values> activations{};
  for (uint32_t i = 0; i < width; ++i)
    activations[i] = (float(i) - 31.0f) / 127.0f;
  activations[0] = std::ldexp(1.0f, -24);
  // Only the sixteenth SIMD8 subgroup sees this unrepresentable value.
  activations[width + 254] = std::ldexp(1.0f, -80);
  const auto input = test_value(kernel_upload<float>(ctx, activations));
  const auto components = test_value(kernel_buffer(ctx, 3 * values * sizeof(uint16_t)));
  const auto flags = test_value(kernel_buffer(ctx, rows * sizeof(uint32_t)));
  const auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t, 4>{0, rows}));
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(batch.add("activation components", "inkling_moe_pack", {rows, width, 1, 1}, {rows, 1, 1},
            {{0, input}, {1, components, true}, {2, flags, true}, {10, step}}));
  test_require(batch.measurements().front().diagnostics.subgroup_size==8,
               "activation packing must use SIMD8");
  test_ok(batch.run());
  if (flags.data<uint32_t>()[0] != 0 || flags.data<uint32_t>()[1] != 1)
    test_require(false, "Incorrect Inkling XMX activation fallback flags");
  const auto decode = [](uint16_t bits) {
    const int exp = (bits >> 10) & 31;
    const int mantissa = bits & 1023;
    const double value = exp ? std::ldexp(1024.0 + mantissa, exp - 25)
                             : std::ldexp(mantissa, -24);
    return bits & 0x8000 ? -value : value;
  };
  const uint16_t* packed = components.data<uint16_t>();
  for (uint32_t i = 0; i < width; ++i) {
    const double reconstructed = decode(packed[i]) + std::ldexp(decode(packed[values + i]), -12)
                             + std::ldexp(decode(packed[2 * values + i]), -24);
    if (reconstructed != activations[i])
      test_require(false, "Inkling XMX activation components lost FP32 bits");
  }
}

void check_model_moe(VkDeviceContext& ctx, bool q8) {
  const ModelMoeSpec spec{64, 64, 4, 2, 0.7f, 1.25f, 1.75f};
  const auto make_fixture = q8 ? q8_fixture : fixture;
  auto gate = make_fixture(2 * spec.intermediate * spec.experts, 3);
  const auto down = make_fixture(spec.hidden * spec.experts, 7);
  // One selected expert has a finite exponent-15 scale. Two asymmetric
  // nibbles share this byte, with the high nibble eight columns later.
  if (!q8) {
    const size_t expert_one = 2 * spec.intermediate * 36;
    gate[expert_one] = 0x7e;
    std::fill_n(gate.data() + expert_one + 4, 8, uint8_t(0));
    gate[expert_one + 4] = 0x91;
    auto known_row = std::span(gate).subspan(expert_one, 36);
    if (reference_weight(known_row, 0) != 224.0f || reference_weight(known_row, 8) != -224.0f)
      test_require(false, "Inkling MoE reference misdecoded finite UE4M3 or split nibbles");
  }

  std::array<float, 64> x{};
  for (size_t i = 0; i < x.size(); ++i) x[i] = float(int(i % 13) - 6) * 0.0625f;
  x[0] = 1.0f;
  std::array<float, 256> router{};
  const std::array<float, 4> bias{-1.0f, 1.0f, 0.25f, 1.0f};
  const std::array<float, 4> ones{1, 1, 1, 1};
  const auto gate_scale = q8 ? ones : std::array{0.5f, 1.2f, 0.75f, 1.5f};
  const auto down_scale = q8 ? ones : std::array{1.25f, 0.8f, 1.5f, -0.6f};
  for (size_t e = 0; e < 4; ++e) {
    router[e * x.size()] = -10.0f - float(e) * 0.5f;
    router[e * x.size() + 9 + e] = 0.125f * float(e + 1);
  }
  const ModelMoeInputs inputs{gate, down, router, bias, gate_scale, down_scale, q8};
  const auto expected = reference(spec, inputs, x);
  if (expected.routes[0].expert != 1 || expected.routes[1].expert != 3 ||
      !test_fp32_close(expected.routes[0].weight + expected.routes[1].weight,spec.route_scale))
    test_require(false, "Inkling MoE fixture missed biased top-k or small-sum normalization");

  const auto weights = test_value(ModelMoeWeights::create(ctx, spec, inputs));
  auto scratch = test_value(ModelMoeScratch::create(ctx, spec));
  const auto input = test_value(kernel_buffer(ctx, x.size() * sizeof(float)));
  const auto output = test_value(kernel_buffer(ctx, (x.size() + 1) * sizeof(float)));
  const auto route_error = test_value(kernel_upload<uint32_t>(ctx, std::array{0u}));
  std::fill_n(output.data<float>(), x.size(), std::numeric_limits<float>::quiet_NaN());
  output.data<float>()[x.size()] = 1234.0f;
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(weights.record(batch, input, output, scratch, nullptr, &route_error));
  const auto check = [&](const Reference& reference_output) {
    std::ranges::copy(x, input.data<float>());
    test_ok(batch.run());
    // The output owner fuses Down with routing-order reduction after Gate/Up.
    if (*route_error.data<uint32_t>() != 0 || batch.compute_barriers() != 2 ||
        batch.measurements().size() != 3 ||
        (*test_value(batch.recorded_graph())).dispatches.front().shader != "fused_moe_route_parallel" ||
        scratch.active_experts() != spec.top ||
        output.data<float>()[x.size()] != 1234.0f)
      test_require(false, "Inkling MoE dispatch barriers, route count, or output extent mismatch");
    for (size_t i = 0; i < spec.top; ++i) {
      if (scratch.routes()[i].expert != reference_output.routes[i].expert)
        test_require(false, "Inkling MoE expert order mismatch");
      test_ok(require_kernel_accuracy("Inkling MoE route weight",
          std::abs(scratch.routes()[i].weight - reference_output.routes[i].weight), 1e-5f));
    }
    test_ok(require_kernel_accuracy("Inkling MoE output",
        test_value(kernel_max_error({output.data<float>(), x.size()}, reference_output.output)), 2e-5f));
  };
  check(expected);
  x[0] = 0.125f;
  check(reference(spec, inputs, x));
  x.fill(0.0f);
  check(reference(spec, inputs, x));
  std::fill_n(input.data<float>(), x.size(), std::numeric_limits<float>::quiet_NaN());
  test_ok(batch.run());
  if (*route_error.data<uint32_t>() != 1)
    test_require(false, "GPU route checker missed nonfinite weights");
  *route_error.data<uint32_t>() = 0;
  check(reference(spec, inputs, x));
}

void check_prefill_moe(VkDeviceContext& ctx, bool q8) {
  constexpr uint32_t tokens = 8;
  const ModelMoeSpec spec{192, 192, 12, 3, 0.7f, 1.25f, 1.75f};
  const auto make_fixture = q8 ? q8_fixture : fixture;
  const size_t blocks = spec.hidden / 64;
  const auto gate = make_fixture(2 * spec.intermediate * spec.experts * blocks, 3);
  const auto down = make_fixture(spec.hidden * spec.experts * blocks, 7);
  const std::array<std::array<uint32_t, 3>, tokens> picks{{
      {6, 3, 0}, {2, 6, 0}, {6, 1, 0}, {11, 0, 6},
      {7, 2, 0}, {8, 7, 0}, {9, 3, 0}, {10, 3, 6}}};
  std::vector<float> router(spec.experts * spec.hidden), bias(spec.experts), scale(spec.experts);
  for (uint32_t e = 0; e < spec.experts; ++e) scale[e] = 0.75f + 0.1f * float(e);
  for (uint32_t t = 0; t < tokens; ++t)
    for (uint32_t slot = 0; slot < spec.top; ++slot)
      router[picks[t][slot] * spec.hidden + t] = 5.0f - float(slot);

  const auto weights = test_value(ModelMoeWeights::create(ctx, spec, {gate, down, router, bias, scale, scale, q8}));
  const bool xmx = !q8 && ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout();
  const size_t row_bytes = spec.hidden * sizeof(float);
  const auto single_in = test_value(kernel_buffer(ctx, row_bytes));
  const auto single_out = test_value(kernel_buffer(ctx, row_bytes));
  const auto input = test_value(kernel_buffer(ctx, tokens * row_bytes));
  const auto output = test_value(kernel_buffer(ctx, tokens * row_bytes + sizeof(float)));
  const auto step = test_value(kernel_buffer(ctx, 20 * sizeof(uint32_t)));
  std::fill_n(step.data<uint32_t>(), 20, 0u);
  auto scalar = test_value(ModelMoeScratch::create(ctx, spec)), prefill = test_value(ModelMoeScratch::create(ctx, spec, tokens));
  auto decode = test_value(KernelBatch::create(ctx)), batched = test_value(KernelBatch::create(ctx)), all_rows = test_value(KernelBatch::create(ctx));
  test_ok(weights.record(decode, single_in, single_out, scalar));
  test_ok(weights.record(batched, input, output, prefill, &step));
  test_ok(weights.record(all_rows, input, output, prefill));

  std::vector<float> expected(tokens * spec.hidden);
  std::vector<ModelMoeRoute> routes;
  for (uint32_t t = 0; t < tokens; ++t) {
    auto* row = input.data<float>() + t * spec.hidden;
    std::fill_n(row, tokens, 0.0f);
    row[t] = 1.0f;
    for (uint32_t i = tokens; i < spec.hidden; ++i)
      row[i] = float(int((int(t) * 4327 + int(i) * 41) % 257) - 128) / 251.0f;
    if (t == tokens - 1) row[spec.hidden - 1] = std::ldexp(1.0f, -80);
    std::copy_n(row, spec.hidden, single_in.data<float>());
    test_ok(decode.run());
    std::copy_n(single_out.data<float>(), spec.hidden, expected.data() + t * spec.hidden);
    for (uint32_t slot = 0; slot < spec.top; ++slot) {
      if (scalar.routes()[slot].expert != picks[t][slot])
        test_require(false, "Inkling MoE batch fixture missed its intended route");
      routes.push_back(scalar.routes()[slot]);
    }
  }

  const auto check = [&](KernelBatch& batch, uint32_t count) {
    constexpr float guard = 1234.0f;
    std::fill_n(output.data<float>(), expected.size() + 1, guard);
    step.data<uint32_t>()[1] = count;
    test_ok(batch.run());
    if (batch.compute_barriers() < 3 || prefill.routes().size() != routes.size())
      test_require(false, "Inkling batch MoE dispatch barriers or route extent mismatch");
    const size_t active = count * spec.hidden;
    const auto error = test_value(kernel_max_error({output.data<float>(), active}, std::span(expected).first(active)));
    if (xmx) test_ok(require_kernel_accuracy("Inkling batched XMX versus FP32", error, 2e-4f));
    else test_ok(require_kernel_accuracy("Inkling batched SIMD8 versus scalar",error,2e-5f));
    if (!std::all_of(output.data<float>() + active, output.data<float>() + expected.size() + 1,
                     [](float value) { return value == guard; }))
      test_require(false, "Inkling batch MoE wrote inactive rows");
    for (size_t i = 0; i < count * spec.top; ++i) {
      if (prefill.routes()[i].expert != routes[i].expert || prefill.routes()[i].weight != routes[i].weight)
        test_require(false, "Inkling batch MoE routing differs from scalar");
    }
    // XMX Gate/Up leaves to the direct kernel every row whose expert serves one
    // active token (no matrix work to share), plus the inexact token 7.
    std::vector<uint32_t> direct;
    for (uint32_t slot = 0; xmx && slot < count * spec.top; ++slot) {
      const auto users = std::ranges::count_if(std::span(routes).first(count * spec.top),
          [&](const ModelMoeRoute& r) { return r.expert == routes[slot].expert; });
      if (users == 1 || slot / spec.top == tokens - 1) direct.push_back(slot);
    }
    const auto listed = prefill.gate_direct_slots();
    std::vector<uint32_t> actual(listed.begin(), listed.end());
    std::ranges::sort(actual);
    if (actual != direct) {
      std::string text = "XMX gate direct rows differ at count=" + std::to_string(count) + " actual:";
      for (auto v : actual) text += ' ' + std::to_string(v);
      text += " expected:";
      for (auto v : direct) text += ' ' + std::to_string(v);
      test_require(false, text);
    }
    if (xmx && (direct.empty() || direct.size() == count * spec.top) && count == tokens)
      test_require(false, "batch fixture must mix shared and single-token experts");
  };
  for (uint32_t count : {8u, 3u, 1u, 8u}) check(batched, count);
  check(all_rows, tokens);
}

void check_decode_gate_selection(VkDeviceContext& ctx, const Buffer& input, std::span<const uint8_t> gate,bool q8=false) {
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return;
  ModelMoeSpec spec{2304,1152,8,8,0.7f,1.25f,1.f};
  const std::vector<float> router(size_t(spec.hidden)*spec.experts);
  const std::vector<float> ones(spec.experts,1.f);
  const ModelMoeInputs inputs{gate,gate.first(gate.size()/2),router,ones,ones,ones,q8};
  const auto weights=test_value(ModelMoeWeights::create(ctx,spec,inputs));
  auto output=test_value(kernel_buffer(ctx,input.size()));
  // Draft scratch can select fewer experts using the same physical weights.
  const char* setting=std::getenv("ZERO_MOE_DECODE_GATE_SUBGROUP");
  const std::optional<std::string> original=setting?std::optional<std::string>(setting):std::nullopt;
  for (const uint32_t width:{8u,16u}) {
    if (!require_kernel_subgroup(ctx.subgroup_support(),width,true) ||
        (width==16 && !(ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_SHUFFLE_BIT))) continue;
    test_require(setenv("ZERO_MOE_DECODE_GATE_SUBGROUP",width==8?"8":"16",1)==0,"select gate width");
    for (uint32_t top : {8u,2u}) {
    spec.top=top;
    auto scratch=test_value(ModelMoeScratch::create(ctx,spec));
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(weights.record(batch,input,output,scratch));
    test_ok(batch.prepare());
    const auto& dispatches=test_value(batch.recorded_graph())->dispatches;
    const auto gate_up=std::ranges::find(dispatches,"moe_gate_up",&RecordedDispatch::name);
    test_require(gate_up!=dispatches.end() && gate_up->grid==std::array{144u,top,1u} &&
                 gate_up->shader==(top==8 ? (width==8?"inkling_moe_gate_decode":"inkling_moe_gate_decode16") :
                    q8?"inkling_moe_gate_virtual16":"inkling_moe_gate"),
                 "decode gate must select the measured kernel for top-eight scratch only");
  }
  }
  for (const char* invalid:{"12","wide"}) {
    test_require(setenv("ZERO_MOE_DECODE_GATE_SUBGROUP",invalid,1)==0,"select invalid gate width");
    test_require(!ModelMoeScratch::create(ctx,spec),"invalid gate subgroup accepted");
  }
  test_require((original?setenv("ZERO_MOE_DECODE_GATE_SUBGROUP",original->c_str(),1):unsetenv("ZERO_MOE_DECODE_GATE_SUBGROUP"))==0,
      "restore gate width setting");
}

void check_packed_decode_gate(VkDeviceContext& ctx,uint32_t rows,uint32_t hidden=2304,bool q8=false) {
  constexpr uint32_t experts=8,top=8,guards=16;
  const auto raw=(q8?q8_fixture:fixture)(size_t(experts)*2*rows*(hidden/64),37);
  auto packed=test_value(kernel_buffer(ctx,raw.size()));
  if (q8) pack_xmx_q8(raw,packed.data<uint8_t>(),rows,hidden/64,experts,true);
  else pack_xmx_nvfp4(raw,packed.data<uint8_t>(),rows,hidden/64,experts,true);
  const uint32_t format=INKLING_MOE_PACKED|(q8?uint32_t(INKLING_MOE_Q8_FORMAT):0u);
  std::vector<float> input(hidden),scales(experts),output(size_t(top)*rows+guards,1234.f);
  std::array<ModelMoeRoute,top> routes{};
  for(uint32_t slot=0;slot<top;++slot) {
    routes[slot]={(slot*3+7)%experts,float(slot+1)/36.f};
    scales[slot]=float(slot+1)/8.f;
  }
  auto xb=test_value(kernel_upload<float>(ctx,input));
  auto yb=test_value(kernel_upload<float>(ctx,output));
  auto rb=test_value(kernel_upload<ModelMoeRoute>(ctx,routes));
  auto sb=test_value(kernel_upload<float>(ctx,scales));
  auto params=test_value(kernel_upload<float>(ctx,std::array{0.7f,1.25f,1.75f}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("packed decode gate","inkling_moe_gate",{1,hidden,rows,experts,format},
      {(rows+7)/8,top,1},{{0,xb},{1,packed},{2,packed},{3,packed},{4,packed},{6,yb,true},
       {8,params},{9,rb},{10,sb},{11,step}}));
  auto tiled=test_value(kernel_upload<float>(ctx,output));
  auto wide=test_value(kernel_upload<float>(ctx,output));
  if (rows%8==0)
    test_ok(batch.add("SIMD8 decode gate","inkling_moe_gate_decode",{1,hidden,rows,experts,format},
        {rows/8,top,1},{{0,xb},{1,packed},{6,tiled,true},{8,params},{9,rb},{10,sb}}));
  const bool wide_supported=require_kernel_subgroup(ctx.subgroup_support(),16,true).has_value() &&
      (ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_SHUFFLE_BIT);
  if (rows%8==0 && wide_supported)
    test_ok(batch.add("SIMD16 decode gate","inkling_moe_gate_decode16",{1,hidden,rows,experts,format},
        {rows/8,top,1},{{0,xb},{1,packed},{6,wide,true},{8,params},{9,rb},{10,sb}}));
  for (const auto& m:batch.measurements())
    if (m.name=="SIMD8 decode gate" || m.name=="SIMD16 decode gate")
      std::cout<<"decode_gate hidden="<<hidden<<" rows="<<rows<<" grf="<<m.diagnostics.registers
          <<" subgroup="<<m.diagnostics.subgroup_size<<" spills="<<m.diagnostics.spills<<" fills="<<m.diagnostics.fills<<'\n';
  // Distinct expert order and a final short tile exercise scheduling without
  // sharing the GPU's packed addressing, subgroup products or FP32 reduction.
  for(uint32_t replay=0;replay<3;++replay) {
    for(uint32_t j=0;j<hidden;++j)input[j]=replay==2?0.f:float(int((j*19+replay*23)%61)-30)*0.0125f;
    std::ranges::copy(input,xb.data<float>());
    std::fill_n(yb.data<float>(),output.size(),1234.f);
    test_ok(batch.run());
    if (rows%8==0)
      test_require(std::memcmp(tiled.mapped(),yb.mapped(),yb.size())==0,
                   "SIMD8 decode changed Gate/Up outputs or guards");
    if (rows%8==0 && wide_supported) {
      for (size_t j=0;j<size_t(top)*rows;++j)
        test_require(std::isfinite(wide.data<float>()[j]) &&
            std::abs(wide.data<float>()[j]-yb.data<float>()[j])<=2e-5f,"SIMD16 full handoff differs from vector control");
      for (size_t j=size_t(top)*rows;j<output.size();++j)
        test_require(wide.data<float>()[j]==1234.f,"SIMD16 decode overwrote output guard");
    }
    for(uint32_t slot=0;slot<top;++slot)for(uint32_t row:{0u,1u,3u,4u,7u,8u,15u,rows/2,rows-8,rows-1}) {
      const auto expert=routes[slot].expert;
      const auto first=size_t(expert)*2*rows+row;
      const float gate=reference_dot(raw,first,input,q8)*scales[expert];
      const float up=reference_dot(raw,first+rows,input,q8)*scales[expert];
      const float expected=(0.7f*std::tanh(gate/0.7f)*sigmoid(gate))*(1.25f*std::tanh(up/1.25f));
      test_ok(require_kernel_accuracy("packed decode Gate/Up independent FP64",
          std::abs(yb.data<float>()[size_t(slot)*rows+row]-expected),2e-5f));
      if (rows%8==0 && wide_supported)
        test_ok(require_kernel_accuracy("SIMD16 Gate/Up independent FP64",
            std::abs(wide.data<float>()[size_t(slot)*rows+row]-expected),2e-5f));
    }
    for(size_t j=size_t(top)*rows;j<output.size();++j)
      test_require(yb.data<float>()[j]==1234.f,"packed decode Gate/Up wrote output guard");
  }
  if (rows==1152 && hidden==2304) check_decode_gate_selection(ctx,xb,raw,q8);
  std::cout<<"PASS packed decode Gate/Up: rows="<<rows<<" independent FP64, expert order, replay and guards\n";
}

void check_decode_projection_budget(VkDeviceContext& ctx) {
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return;
  const PipelineSpec spec{1, 2304, 1152, 128, INKLING_MOE_PACKED, true};
  for (const auto* shader : {"inkling_moe_gate", "inkling_moe_down"}) {
    const auto pipeline = test_value(ComputePipeline::create(ctx, "build/" + std::string(shader) + ".spv", spec));
    const auto d = test_value(pipeline.diagnostics(false));
    if (!d.available || !d.register_spill_stats || d.subgroup_size != 8u ||
        d.registers == 0 || d.registers > 28u || d.spills || d.fills)
      test_require(false, std::string(shader) + " exceeded the M=1 projection register budget (" +
                               std::to_string(d.registers) + " live registers)");
  }
}

void check_expert_bucket_prefill(VkDeviceContext& ctx, bool q8=false,uint32_t tokens=INKLING_EXPERT_PREFILL_BATCH) {
  const ModelMoeSpec spec{192, 192, 12, 3, 0.7f, 1.25f, 1.75f};
  const auto gate = (q8 ? q8_fixture : fixture)(2 * spec.intermediate * spec.experts * (spec.hidden / 64), 19);
  const auto down = (q8 ? q8_fixture : fixture)(spec.hidden * spec.experts * (spec.intermediate / 64), 23);
  std::vector<float> router(spec.experts * spec.hidden), bias(spec.experts), scale(spec.experts, 1.0f);
  std::vector<float> input(size_t(tokens) * spec.hidden), expected(input.size());
  std::vector<ModelMoeRoute> routes;
  for (uint32_t token = 0; token < tokens; ++token) {
    auto row = std::span(input).subspan(size_t(token) * spec.hidden, spec.hidden);
    row[token] = 1.0f;
    row[64u + token] = 0.013f * std::sin(float(token) * 0.37f);
    if (token == tokens-2u) {
      for (float& value : row) value *= 1e-2f;
      row[128u+token] = std::ldexp(1.0f,-80);
    }
    if (token == tokens - 1u) row[128u + token] = std::ldexp(1.0f,-80);
    for (uint32_t slot = 0; slot < spec.top; ++slot) {
      const uint32_t expert = (token + slot) % spec.experts;
      router[size_t(expert) * spec.hidden + token] = 8.0f - float(slot);
    }
    const auto result = reference(spec, {gate, down, router, bias, scale, scale, q8}, row);
    std::ranges::copy(result.output, expected.begin() + size_t(token) * spec.hidden);
    routes.insert(routes.end(), result.routes.begin(), result.routes.end());
  }

  const ModelMoeInputs inputs{gate, down, router, bias, scale, scale, q8};
  const auto weights = test_value(ModelMoeWeights::create(ctx, spec, inputs));
  auto scratch = test_value(ModelMoeScratch::create(ctx, spec, tokens,nullptr,true));
  // A borrower must keep the workspace alive after an intermediate owner dies.
  auto peer = [&] {
    auto temporary = test_value(ModelMoeScratch::create(ctx,spec,tokens,&scratch));
    return test_value(ModelMoeScratch::create(ctx,spec,tokens,&temporary));
  }();
  test_require(!ModelMoeScratch::create(ctx,{256,192,12,3,0.7f,1.25f,1.75f},tokens,&scratch),
               "shared packed workspace accepted incompatible dimensions");
  std::vector<float> reversed(input.size()), reversed_expected(expected.size());
  for (uint32_t token=0; token<tokens; ++token) {
    std::ranges::copy(std::span(input).subspan(size_t(tokens-1-token)*spec.hidden,spec.hidden),
                      reversed.begin()+size_t(token)*spec.hidden);
    std::ranges::copy(std::span(expected).subspan(size_t(tokens-1-token)*spec.hidden,spec.hidden),
                      reversed_expected.begin()+size_t(token)*spec.hidden);
  }
  const auto peer_input = test_value(kernel_upload<float>(ctx,reversed));
  const auto peer_output = test_value(kernel_buffer(ctx,(expected.size()+1)*sizeof(float)));
  const auto input_buffer = test_value(kernel_upload<float>(ctx, input));
  const auto output = test_value(kernel_buffer(ctx, (expected.size() + 1) * sizeof(float)));
  const auto step = test_value(kernel_buffer(ctx, 20 * sizeof(uint32_t)));
  step.data<uint32_t>()[1] = tokens;
  std::fill_n(output.data<float>(), expected.size() + 1, 1234.0f);
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(weights.record(batch, input_buffer, output, scratch, &step));
  test_ok(weights.record(batch, peer_input, peer_output, peer, &step));
  test_ok(batch.run());
  const auto* graph = test_value(batch.recorded_graph());
  for (const auto& d : graph->dispatches)
    test_require(d.shader!="inkling_moe_fallback" && d.shader!="inkling_moe_gate_pack" &&
        d.shader!="inkling_moe_fallback_down_pack" && d.shader!="inkling_moe_down",
        "gathered prefill must handle inexact rows within its projection dispatches");
  for (const auto& d : graph->dispatches) {
    if (!d.shader.starts_with("inkling_moe_prefill8_") && !d.shader.starts_with("inkling_moe_prefill4_") &&
        !d.shader.starts_with("inkling_moe_prefill2_")) continue;
    test_require(d.subgroup==8u && d.registers>0 && d.registers<=64u && d.spills==0u && d.fills==0u,
        "prefill projection violates SIMD8/GRF/spill limits");
    const bool short_jobs=d.shader.starts_with("inkling_moe_prefill4_");
    const bool tiny_jobs=d.shader.starts_with("inkling_moe_prefill2_");
    const bool gate_job=d.shader.find("gate")!=std::string::npos;
    const uint32_t index=gate_job ? (tiny_jobs ? INKLING_MOE_LAUNCH_GATE2 : short_jobs ? INKLING_MOE_LAUNCH_GATE4 : INKLING_MOE_LAUNCH_GATE8)
        : (tiny_jobs ? INKLING_MOE_LAUNCH_DOWN2 : short_jobs ? INKLING_MOE_LAUNCH_DOWN4 : INKLING_MOE_LAUNCH_DOWN8);
    test_require(d.indirect_buffer && d.indirect_offset==index*sizeof(VkDispatchIndirectCommand),
                 "M2, M4 and M8 must use separate indirect job counts");
  }
  std::vector<uint32_t> component_buffers;
  for (const auto& d : graph->dispatches)
    if (d.shader=="inkling_moe_gather_pack")
      for (const auto& use : d.buffers)
        if (use.binding==1u) component_buffers.push_back(use.buffer);
  test_require(component_buffers.size()==2 && component_buffers[0]==component_buffers[1] &&
      std::ranges::none_of(graph->dispatches,[](const auto& d) { return d.name=="split expert handoff"; }),
      "expert layers allocated separate packed workspaces");
  const uint32_t route_capacity=tokens*spec.top;
  const uint32_t padded_rows=(route_capacity+7u*std::min(route_capacity,spec.experts))/8u*8u;
  const size_t handoff_bytes=size_t(padded_rows)*spec.intermediate*3u*sizeof(uint16_t);
  std::vector<uint32_t> handoff_buffers, partial_buffers;
  for (const auto& d : graph->dispatches)
    for (const auto& use : d.buffers) {
      if (d.name=="xmx gate and up" && use.binding==6u) {
        test_require(use.bytes==handoff_bytes,"Gate/Up handoff must contain exactly three packed planes");
        handoff_buffers.push_back(use.buffer);
      }
      if (d.name=="xmx down" && use.binding==5u) partial_buffers.push_back(use.buffer);
    }
  test_require(handoff_buffers.size()==2 && handoff_buffers[0]==handoff_buffers[1] &&
      partial_buffers.size()==2 && partial_buffers[0]==partial_buffers[1],
      "expert layers allocated separate FP32 intermediates");
  for (const auto* shader : {(q8 ? "inkling_moe_prefill8_gate_q8_pack" : "inkling_moe_prefill8_gate_pack"), (q8 ? "inkling_moe_prefill8_down_q8_pack" : "inkling_moe_prefill8_down_pack"),
                             (q8 ? "inkling_moe_prefill4_gate_q8_pack" : "inkling_moe_prefill4_gate_pack"), (q8 ? "inkling_moe_prefill4_down_q8_pack" : "inkling_moe_prefill4_down_pack"),
                             (q8 ? "inkling_moe_prefill2_gate_q8_pack" : "inkling_moe_prefill2_gate_pack"),
                             (q8 ? "inkling_moe_prefill2_down_q8_pack" : "inkling_moe_prefill2_down_pack"),
                             "inkling_moe_gather_pack"})
    test_require(std::ranges::any_of(graph->dispatches,[&](const auto& d) { return d.shader == shader; }),
                 "expert prefill bypassed the full eight-token gathered path");
  if (batch.compute_barriers() < 3)
    test_require(false, "expert bucket prefill did not record compute dependencies");
  for (uint32_t active : {0u,1u,2u,3u,4u,5u,6u,7u,8u,9u,17u,63u,64u,4u,1u,0u}) {
    if (active>tokens) continue;
    step.data<uint32_t>()[1] = active;
    std::fill_n(output.data<float>(),expected.size()+1,1234.0f);
    std::fill_n(peer_output.data<float>(),expected.size()+1,1234.0f);
    test_ok(batch.run());
    const size_t size = size_t(active) * spec.hidden;
    if (size)
      test_ok(require_kernel_accuracy("expert bucket prefill output",
          test_value(kernel_max_error({output.data<float>(),size},std::span(expected).first(size))),q8 ? 2e-4f : 1e-3f));
    if (size)
      test_ok(require_kernel_accuracy("shared workspace peer output",
          test_value(kernel_max_error({peer_output.data<float>(),size},std::span(reversed_expected).first(size))),q8 ? 2e-4f : 1e-3f));
    test_require(std::all_of(output.data<float>()+size,output.data<float>()+expected.size()+1,
        [](float value) { return value == 1234.0f; }),"expert bucket prefill wrote inactive rows");
    test_require(std::all_of(peer_output.data<float>()+size,peer_output.data<float>()+expected.size()+1,
        [](float value) { return value == 1234.0f; }),"shared workspace peer wrote inactive rows");
    test_require(peer.gate_direct_slots().size() == std::min(active,2u)*spec.top,
                 "shared workspace peer fallback count mismatch");
    for (size_t i = 0; i < size_t(active)*spec.top; ++i)
      if (scratch.routes()[i].expert != routes[i].expert ||
          std::abs(scratch.routes()[i].weight-routes[i].weight)>1e-5f)
        test_require(false,"expert bucket prefill route mismatch");
    const auto fallback = scratch.gate_direct_slots();
    test_require(fallback.size() == (active>=tokens-1u ? (active-tokens+2u)*spec.top : 0u),
                 "gathered gate fallback count mismatch");
    for (uint32_t slot : fallback)
      test_require(slot/spec.top >= tokens-2u,"gathered gate fallback used the wrong route");
    uint32_t tiny_routes=0, peer_tiny_routes=0;
    for (uint32_t slot : scratch.down_direct_slots()) {
      test_require(slot<active*spec.top,"fused Down fallback used an inactive route");
      tiny_routes += slot/spec.top==tokens-2u;
    }
    for (uint32_t slot : peer.down_direct_slots()) {
      test_require(slot<active*spec.top,"fused peer Down fallback used an inactive route");
      peer_tiny_routes += slot/spec.top==1u;
    }
    test_require(tiny_routes==(active>=tokens-1u ? spec.top : 0u) &&
        peer_tiny_routes==(active>=2u ? spec.top : 0u),"fused Down fallback missed a small SiTU row: active="+
        std::to_string(active)+" routes="+std::to_string(tiny_routes)+" peer="+std::to_string(peer_tiny_routes));
    if (active>=tokens-1u) {
      const auto tiny_expected = std::span(expected).subspan(size_t(tokens-2u)*spec.hidden,spec.hidden);
      const auto tiny_actual = std::span(output.data<float>(),expected.size()).subspan(size_t(tokens-2u)*spec.hidden,spec.hidden);
      float reference_scale=0.0f;
      for (float value : tiny_expected) reference_scale=std::max(reference_scale,std::abs(value));
      test_require(reference_scale>0.0f && test_value(kernel_max_error(tiny_actual,tiny_expected))/reference_scale<1e-2f,
                   "tiny SiTU Down fallback lost relative accuracy");
    }
  }
  std::cout << "PASS expert-prefill gathered eight-row parity, tails and fallback barriers="
            << batch.compute_barriers() << '\n';
}

void check_token_prefill(VkDeviceContext& ctx,bool q8,uint32_t rows=INKLING_DEFAULT_PREFILL_BATCH) {
  constexpr uint32_t width=64;
  const uint32_t capacity=std::max(rows,uint32_t(INKLING_EXPERT_PREFILL_BATCH));
  const ModelMoeSpec spec{width,width,12,8,0.7f,1.25f,1.75f};
  const auto make=q8 ? q8_fixture : fixture;
  const auto gate=make(2*width*spec.experts,19),down=make(width*spec.experts,23);
  std::vector<float> router(spec.experts*width),bias(spec.experts),scale(spec.experts,1.f);
  for (size_t i=0;i<router.size();++i) router[i]=float(int((i*37+i/11)%41)-20)/37.f;
  auto model_spec=spec;
  model_spec.top=10; // Routing capacity belongs to the scratch, including reduced Top-K.
  const auto weights=test_value(ModelMoeWeights::create(ctx,model_spec,{gate,down,router,bias,scale,scale,q8}));
  const auto input=test_value(kernel_buffer(ctx,capacity*width*sizeof(float)));
  for (uint32_t i=0;i<capacity*width;++i) input.data<float>()[i]=float(int((i*7+i/5)%251)-125)/251.f;
  input.data<float>()[width+7]=std::ldexp(1.f,-80);
  const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,20>{}));
  auto canonical=test_value(ModelMoeScratch::create(ctx,spec,INKLING_EXPERT_PREFILL_BATCH));
  const auto packing=rows<=8 ? ModelMoeScratch::InputPacking::tokens : ModelMoeScratch::InputPacking::automatic;
  auto tokens=test_value(ModelMoeScratch::create(ctx,spec,rows,nullptr,rows<=8,packing));
  const size_t words=capacity*width+1u;
  auto old_out=test_value(kernel_buffer(ctx,words*sizeof(float)));
  auto new_out=test_value(kernel_buffer(ctx,words*sizeof(float)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(batch,input,old_out,canonical,&step));
  test_ok(weights.record(batch,input,new_out,tokens,&step));
  for (uint32_t active : {0u,1u,2u,3u,4u,5u,7u,8u,9u,41u,3u,1u}) {
    if (active>rows) continue;
    step.data<uint32_t>()[1]=active;
    std::fill_n(old_out.data<float>(),words,1234.f);
    std::fill_n(new_out.data<float>(),words,1234.f);
    test_ok(batch.run());
    test_require(std::memcmp(old_out.mapped(),new_out.mapped(),words*sizeof(float))==0,
        "token-indexed Gate input changed MoE output or inactive rows");
    test_require(std::ranges::equal(canonical.gate_direct_slots(),tokens.gate_direct_slots()),
        "token-indexed Gate input changed precision fallback routes");
  }
  const auto* graph=test_value(batch.recorded_graph());
  std::vector<size_t> input_bytes;
  for (const auto& d : graph->dispatches) if (d.shader=="inkling_moe_gather_pack")
    for (const auto& use : d.buffers) if (use.binding==1u) input_bytes.push_back(use.bytes);
  test_require(input_bytes.size()==2 && input_bytes.back()==3*rows*width*sizeof(uint16_t),
      "token-indexed Gate input must allocate exactly three planes of batch rows");
}

void check_full_eight_budget(VkDeviceContext& ctx) {
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return;
  bool valid = true;
  for (const auto* shader : {"inkling_moe_xmx_gate", "inkling_moe_xmx_down",
                            "inkling_moe_prefill_bucket_gate", "inkling_moe_prefill_bucket_down",
                            "inkling_moe_prefill8_gate", "inkling_moe_prefill8_down",
                            "inkling_moe_prefill4_gate", "inkling_moe_prefill4_down",
                            "inkling_moe_prefill2_gate_pack", "inkling_moe_prefill2_down_pack",
                            "inkling_moe_prefill2_gate_q8_pack", "inkling_moe_prefill2_down_q8_pack",
                            "inkling_moe_prefill8_gate_pack", "inkling_moe_prefill4_gate_pack",
                            "inkling_moe_prefill8_down_pack", "inkling_moe_prefill4_down_pack",
                            "inkling_moe_prefill8_gate_q8_pack", "inkling_moe_prefill4_gate_q8_pack",
                            "inkling_moe_prefill8_down_q8_pack", "inkling_moe_prefill4_down_q8_pack",
                            "inkling_moe_gate_pack"}) {
    PipelineSpec spec{8,2304,1152,128,0,true,16};
    if (std::string_view(shader).ends_with("_pack")) spec.weight_format=8;
    const bool full_nvfp4_gate=std::string_view(shader)=="inkling_moe_prefill8_gate_pack";
    if (full_nvfp4_gate) spec.weight_format|=256u<<INKLING_MOE_PREFILL_ROWS_SHIFT;
    if (std::string_view(shader)=="inkling_moe_gate_pack") {
      spec.batch_m=64;
      spec.weight_format=INKLING_MOE_PACKED|INKLING_MOE_FALLBACK;
    }
    const auto pipeline = test_value(ComputePipeline::create(ctx,
        "build/" + std::string(shader) + ".spv", spec));
    const auto d = test_value(pipeline.diagnostics(false));
    std::cout << "full_eight shader=" << shader << " simd=" << d.subgroup_size << " registers=" << d.registers
              << " spills=" << d.spills << " fills=" << d.fills << " slm=" << d.slm_bytes << '\n';
    const uint32_t slm_budget=std::string_view(shader)=="inkling_moe_gate_pack" ? 64u : 0u;
    valid &= d.available && d.register_spill_stats && d.workgroup_memory_stats &&
        // Match prefill_resources_test's cap for this identical full NVFP4 Gate.
        d.subgroup_size == 8u && d.registers > 0 && d.registers <= (full_nvfp4_gate ? 56u : 64u) &&
        !d.spills && !d.fills && d.slm_bytes <= slm_budget;
  }
  const PipelineSpec token_gate{8,2304,1152,128,8u|(256u<<INKLING_MOE_PREFILL_ROWS_SHIFT)|
      INKLING_MOE_PREFILL_TOKEN_INPUT,true,16};
  const auto pipeline=test_value(ComputePipeline::create(ctx,"build/inkling_moe_prefill8_gate_pack.spv",token_gate));
  const auto d=test_value(pipeline.diagnostics(false));
  std::cout << "token_gate simd=" << d.subgroup_size << " registers=" << d.registers
            << " spills=" << d.spills << " fills=" << d.fills << " slm=" << d.slm_bytes << '\n';
  test_require(d.available && d.register_spill_stats && d.workgroup_memory_stats &&
      d.subgroup_size==8u && d.registers>0 && d.registers<=62u && !d.spills && !d.fills && !d.slm_bytes,
      "token-indexed NVFP4 Gate exceeded its SIMD8 resource budget");
  test_require(valid, "full eight-token projection resource budget exceeded");
}
}

bool run_model_moe_tests() {
  auto context = test_value(VkDeviceContext::create());
  check_full_eight_budget(context);
  check_token_prefill(context,false);
  check_token_prefill(context,true);
  check_token_prefill(context,true,4);
  check_token_prefill(context,true,8);
  check_narrow_route_selection(context);
  check_activation_components(context);
  check_packed_decode_gate(context,1152);
  check_packed_decode_gate(context,64,64); // Half the K chains are empty; no speculative load may touch them.
  check_packed_decode_gate(context,1152,2304,true);
  check_packed_decode_gate(context,64,64,true);
  check_packed_decode_gate(context,64,192,true);
  check_packed_decode_gate(context,64,192); // Odd K64 tile count leaves eight K chains shorter.
  check_packed_decode_gate(context,1156);
  check_model_moe(context, false);
  check_model_moe(context, true);
  check_prefill_moe(context, false);
  check_prefill_moe(context, true);
  check_expert_bucket_prefill(context);
  check_expert_bucket_prefill(context,true);
  check_expert_bucket_prefill(context,false,INKLING_PREFILL_BATCH);
  check_expert_bucket_prefill(context,true,INKLING_PREFILL_BATCH);
  // Q8 M4 verification must retain K32 scales and inline FP32 repair for
  // every active tail, including zero, rather than the ordinary vector path.
  check_expert_bucket_prefill(context,true,INKLING_SMALL_VERIFY_BATCH);
  check_decode_projection_budget(context);
  return true;
}
}
