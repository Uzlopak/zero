#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <cmath>
#include <cstring>
#include <iostream>
#include <vector>

namespace zero {
namespace {
constexpr float sentinel = -713.25f;
Buffer values(VkDeviceContext& ctx, size_t count, uint32_t seed) {
  std::vector<float> x(count);
  for (size_t i = 0; i < count; ++i) x[i] = float(int((i * 17 + seed) % 53) - 26) * 0.015625f;
  return test_value(kernel_upload<float>(ctx, x));
}
Buffer blank(VkDeviceContext& ctx, size_t count) {
  return test_value(kernel_upload<float>(ctx, std::vector<float>(count, sentinel)));
}
void exact(const Buffer& a, const Buffer& b, const char* what) {
  if (a.size() != b.size() || std::memcmp(a.mapped(), b.mapped(), a.size()))
    test_require(false, what);
}
void budget(const KernelBatch& batch) {
  for (const auto& measurement : batch.measurements()) {
    if (measurement.name.find("fused") == std::string::npos) continue;
    const auto& d = measurement.diagnostics;
    if (d.register_spill_stats && (d.registers > 64 || d.spills || d.fills))
      test_require(false, "fused output exceeds register/spill budget");
  }
}

void attention(VkDeviceContext& ctx, uint32_t m, uint32_t capacity, bool gate, bool partial_batch, uint32_t window = 0) {
  constexpr uint32_t heads = 6, kv = 2, width = 128, rel = 19, extent = 79;
  const uint32_t chunks = (capacity + INKLING_GQA_CHUNK - 1) / INKLING_GQA_CHUNK;
  auto q = values(ctx, m * heads * width, 1), k = values(ctx, m * kv * width, 2);
  auto v = values(ctx, m * kv * width, 3), r = values(ctx, m * heads * rel, 4);
  auto b = values(ctx, extent * rel, 5), sink = values(ctx, m * heads, 6);
  auto g = values(ctx, m * heads * width, 7);
  auto ck = values(ctx, capacity * kv * width, 8), cv = values(ctx, capacity * kv * width, 9);
  auto fk = values(ctx, capacity * kv * width, 8), fv = values(ctx, capacity * kv * width, 9);
  auto y = blank(ctx, m * heads * width), expected = blank(ctx, m * heads * width);
  auto merged = blank(ctx, m * heads * width);
  auto scratch = blank(ctx, size_t(m) * heads * chunks * INKLING_GQA_PARTIAL_STRIDE);
  auto fscratch = blank(ctx, size_t(m) * heads * chunks * INKLING_GQA_PARTIAL_STRIDE);
  auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t, 132>{}));
  auto params = test_value(kernel_upload<uint32_t>(ctx, std::array{0u,capacity,window,rel,extent,chunks}));
  auto reference = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  test_ok(reference.add("reference partials", "shortconv_gqa", {m,width,heads,kv,13}, {kv,m,chunks},
    {{0,q},{1,k},{2,v},{4,ck},{5,cv},{6,r},{7,b},{9,scratch,true},{10,step},{11,params}}));
  test_ok(reference.add("reference merge", "shortconv_gqa", {m,width,heads,kv,14}, {heads,m,1},
    {{3,gate ? merged : expected,true},{8,sink},{9,scratch},{10,step},{11,params}}));
  test_ok(reference.add("reference append", "shortconv_gqa", {m,width,heads,kv,12}, {2,m,1},
    {{1,k},{2,v},{4,ck,true},{5,cv,true},{10,step},{11,params}}));
  if (gate) test_ok(reference.add("reference gate", "block_ops", {1,m*heads*width,1,1,2},
    {(m*heads*width+127)/128,1,1}, {{0,merged},{1,g},{3,expected,true}}));
  test_ok(candidate.add("producer", "shortconv_gqa", {m,width,heads,kv,13}, {kv,m,chunks},
    {{0,q},{1,k},{2,v},{4,fk},{5,fv},{6,r},{7,b},{9,fscratch,true},{10,step},{11,params}}));
  test_ok(candidate.add("fused gqa", "fused_gqa_output", {m,width,heads,kv,gate ? 1u : 0u}, {heads,m,1},
    {{1,k},{2,v},{3,y,true},{4,fk,true},{5,fv,true},{8,sink},{9,fscratch},
     {10,step},{11,params},{12,g}}));
  // Forward, wrap, partial batch and cursor-only rollback. Extra ring frames
  // retain all history needed when the accepted prefix is shorter than M.
  const uint32_t active = partial_batch && m > 1 ? m - 1 : m;
  for (const uint32_t past : {0u, capacity-1, capacity+active, capacity+1}) {
    step.data<uint32_t>()[0] = past;
    step.data<uint32_t>()[1] = active;
    std::fill_n(y.data<float>(), m*heads*width, sentinel);
    std::fill_n(expected.data<float>(), m*heads*width, sentinel);
    std::vector<float> cpu_keys(fk.data<float>(),fk.data<float>()+capacity*kv*width);
    std::vector<float> cpu_values(fv.data<float>(),fv.data<float>()+capacity*kv*width);
    for (uint32_t t = 0; t < active; ++t) for (uint32_t c = 0; c < kv*width; ++c) {
      cpu_keys[((past+t)%capacity)*kv*width+c] = k.data<float>()[t*kv*width+c];
      cpu_values[((past+t)%capacity)*kv*width+c] = v.data<float>()[t*kv*width+c];
    }
    test_ok(reference.run());
    test_ok(candidate.run());
    if (std::memcmp(fk.mapped(),cpu_keys.data(),fk.size()) ||
        std::memcmp(fv.mapped(),cpu_values.data(),fv.size()))
      test_require(false, "fused GQA CPU ring mismatch");
    // The old block gate has no active mask; compare its active prefix only.
    if (std::memcmp(y.mapped(), expected.mapped(), size_t(active)*heads*width*sizeof(float)))
      test_require(false, "fused GQA differs from old merge/gate");
    for (size_t i = size_t(active)*heads*width; i < size_t(m)*heads*width; ++i)
      if (y.data<float>()[i] != sentinel) test_require(false, "GQA inactive output changed");
    exact(ck,fk,"fused GQA key ring mismatch");
    exact(cv,fv,"fused GQA value ring mismatch");
  }
  // Independent CPU softmax at sequence start (no cached keys) checks the
  // complete values, relative bias, causal mask and the zero-value sink.
  step.data<uint32_t>()[0] = 0;
  step.data<uint32_t>()[1] = active;
  test_ok(candidate.run());
  for (uint32_t t = 0; t < active; ++t) for (uint32_t h = 0; h < heads; ++h) {
    std::vector<double> weights(std::min(t+1,window ? std::min(capacity,window) : capacity));
    double den = std::exp(double(sink.data<float>()[t*heads+h]));
    for (uint32_t d = 0; d < weights.size(); ++d) {
      double score = 0;
      for (uint32_t c = 0; c < width; ++c)
        score += double(q.data<float>()[(t*heads+h)*width+c]) * k.data<float>()[((t-d)*kv+h/3)*width+c];
      score /= std::sqrt(double(width));
      if (d < extent) for (uint32_t c = 0; c < rel; ++c)
        score += double(r.data<float>()[(t*heads+h)*rel+c]) * b.data<float>()[d*rel+c];
      weights[d] = std::exp(score);
      den += weights[d];
    }
    for (uint32_t c = 0; c < width; ++c) {
      double num = 0;
      for (uint32_t d = 0; d < weights.size(); ++d)
        num += weights[d] * v.data<float>()[((t-d)*kv+h/3)*width+c];
      const uint32_t i = (t*heads+h)*width+c;
      double result = num/den;
      if (gate) result /= 1+std::exp(-double(g.data<float>()[i]));
      if (std::abs(y.data<float>()[i]-result) > 2e-6)
        test_require(false, "fused GQA CPU reference mismatch");
    }
  }
  step.data<uint32_t>()[1] = 0;
  std::fill_n(y.data<float>(),m*heads*width,sentinel);
  std::vector<float> saved_keys(fk.data<float>(),fk.data<float>()+capacity*kv*width);
  std::vector<float> saved_values(fv.data<float>(),fv.data<float>()+capacity*kv*width);
  test_ok(candidate.run());
  for (size_t i = 0; i < size_t(m)*heads*width; ++i)
    if (y.data<float>()[i] != sentinel) test_require(false, "GQA empty batch wrote output");
  if (std::memcmp(fk.mapped(),saved_keys.data(),fk.size()) ||
      std::memcmp(fv.mapped(),saved_values.data(),fv.size()))
    test_require(false, "GQA empty batch changed ring");
  budget(candidate);
}

void moe(VkDeviceContext& ctx, uint32_t m, bool partial_batch) {
  constexpr uint32_t hidden = 192, top = 8, taps = 4;
  const uint32_t frames = taps-1+(m == 64 ? 64 : 8);
  auto partial = values(ctx, m*top*hidden, 1), weights = values(ctx, hidden*taps, 2);
  auto residual = values(ctx, m*hidden, 3), state = values(ctx, frames*hidden, 4);
  auto oldstate = values(ctx, frames*hidden, 4), reduced = blank(ctx, m*hidden);
  auto conv = blank(ctx, m*hidden), expected = blank(ctx, m*hidden), out = blank(ctx, m*hidden);
  // Large cancellation distinguishes routing-order addition from a tree sum.
  for (uint32_t t = 0; t < m; ++t) for (uint32_t c = 0; c < hidden; ++c) {
    partial.data<float>()[(t*top+0)*hidden+c] = 65536.0f;
    partial.data<float>()[(t*top+1)*hidden+c] = 0.001f;
    partial.data<float>()[(t*top+2)*hidden+c] = -65536.0f;
  }
  auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t,132>{}));
  auto params = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t,6>{}));
  auto old = test_value(KernelBatch::create(ctx)), fused = test_value(KernelBatch::create(ctx));
  test_ok(old.add("reference reduction", "inkling_moe_reduce", {m,hidden,1,1,0}, {(hidden+127)/128,m,1},
    {{5,partial},{7,reduced,true},{10,step}}));
  test_ok(old.add("reference conv", m == 64 ? "shortconv_gqa_expert_prefill" : "shortconv_gqa",
    {m,hidden,taps,1,16}, {(hidden+127)/128,1,1},
    {{0,reduced},{1,weights},{3,conv,true},{4,oldstate,true},{10,step},{11,params}}));
  test_ok(old.add("reference residual", "block_ops", {1,m*hidden,1,1,6}, {(m*hidden+127)/128,1,1},
    {{0,conv},{1,residual},{3,expected,true}}));
  test_ok(fused.add("fused moe", "fused_moe_output", {m,hidden,taps,frames,0}, {(hidden+127)/128,1,1},
    {{1,weights},{4,state,true},{5,partial},{6,residual},{7,out,true},{10,step}}));
  const uint32_t active = partial_batch && m > 1 ? m-1 : m;
  for (const uint32_t past : {0u,frames-1,frames+active,frames+1}) {
    step.data<uint32_t>()[0] = past;
    step.data<uint32_t>()[1] = active;
    std::vector<float> cpu_state(state.data<float>(),state.data<float>()+frames*hidden);
    auto reduce = [&](uint32_t t, uint32_t c) {
      float sum = 0;
      for (uint32_t route = 0; route < top; ++route) sum += partial.data<float>()[(t*top+route)*hidden+c];
      return sum;
    };
    std::vector<float> cpu(active*hidden);
    for (uint32_t t = 0; t < active; ++t) for (uint32_t c = 0; c < hidden; ++c) {
      float sum = 0;
      for (uint32_t tap = 0; tap < taps; ++tap) {
        const int lag_token = int(t)+int(tap)-int(taps-1);
        const float x = lag_token >= 0 ? reduce(uint32_t(lag_token),c) :
          uint32_t(-lag_token) > past ? 0 : cpu_state[((past-uint32_t(-lag_token))%frames)*hidden+c];
        sum = std::fma(x,weights.data<float>()[c*taps+tap],sum);
      }
      const float scaled = (reduce(t,c)+sum)/std::sqrt(float(taps+1));
      cpu[t*hidden+c] = scaled+residual.data<float>()[t*hidden+c];
    }
    std::fill_n(out.data<float>(),m*hidden,sentinel);
    test_ok(old.run());
    test_ok(fused.run());
    if (std::memcmp(out.mapped(),expected.mapped(),size_t(active)*hidden*sizeof(float)))
      test_require(false, "fused MoE differs from old reduction/conv/residual");
    test_ok(require_kernel_accuracy("fused MoE CPU",test_value(kernel_max_error({out.data<float>(),cpu.size()},cpu)),2e-6f));
    for (size_t i = size_t(active)*hidden; i < size_t(m)*hidden; ++i)
      if (out.data<float>()[i] != sentinel) test_require(false, "MoE inactive output changed");
    exact(state,oldstate,"fused MoE state mismatch");
    for (uint32_t t = 0; t < active; ++t) for (uint32_t c = 0; c < hidden; ++c)
      cpu_state[((past+t)%frames)*hidden+c] = reduce(t,c);
    if (std::memcmp(state.mapped(),cpu_state.data(),state.size()))
      test_require(false, "fused MoE CPU state mismatch");
  }
  step.data<uint32_t>()[1] = 0;
  std::fill_n(out.data<float>(),m*hidden,sentinel);
  std::vector<float> saved(state.data<float>(),state.data<float>()+frames*hidden);
  test_ok(fused.run());
  for (size_t i = 0; i < size_t(m)*hidden; ++i)
    if (out.data<float>()[i] != sentinel) test_require(false, "MoE empty batch wrote output");
  if (std::memcmp(state.mapped(),saved.data(),state.size()))
    test_require(false, "MoE empty batch changed ring");
  budget(fused);
}
}
bool run_fused_output_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  for (uint32_t m : {1u,4u,8u,64u}) {
    for (bool partial_batch : {false,true}) {
      attention(ctx,m,137,false,partial_batch);
      attention(ctx,m,137,true,partial_batch);
      attention(ctx,m,137,true,partial_batch,71);
      attention(ctx,m,3,true,partial_batch); // Capacity < active: last writer wins.
      moe(ctx,m,partial_batch);
    }
  }
  std::cout << "PASS fused GQA and MoE tails, old shader/CPU parity, inactive rows and ring rollback\n";
  return true;
}
}
