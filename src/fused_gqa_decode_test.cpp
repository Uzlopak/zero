#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "specialization_ids.hpp"
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
constexpr uint32_t width = 128, rel = 19, extent = 137, guards = 16;
constexpr float sentinel = -713.25f;
Buffer fixture(VkDeviceContext& ctx, size_t count, uint32_t seed) {
  std::vector<float> x(count);
  for (size_t i = 0; i < count; ++i) x[i] = float(int((i*17+seed)%53)-26)*0.015625f;
  return test_value(kernel_upload<float>(ctx,x));
}
Buffer blank(VkDeviceContext& ctx, size_t count) {
  return test_value(kernel_upload<float>(ctx,std::vector<float>(count,sentinel)));
}
void exact(const Buffer& a, const Buffer& b, size_t count, const char* what) {
  if (std::memcmp(a.mapped(),b.mapped(),count*sizeof(float))) test_require(false, what);
}
void close(const Buffer& a, const Buffer& b, size_t count, const char* what) {
  // Native SIMD8 changes the sum tree. Guards and unwritten chunks stay exact;
  // written values must agree within FP32 rounding, independently checked in FP64 below.
  for (size_t i = 0; i < count; ++i) {
    const float actual = a.data<float>()[i], expected = b.data<float>()[i];
    test_require(expected == sentinel ? actual == sentinel :
        std::isfinite(actual) && std::abs(actual-expected) <= 2e-6f*(1+std::abs(expected)),what);
  }
}
// Scalar FP64 reference uses bounded causal distances and direct ring modulo;
// it shares neither vec4/subgroup products nor the shader's chunk softmax tree.
std::vector<float> reference(uint32_t past, uint32_t capacity, uint32_t window, uint32_t heads,
    const Buffer& q, const Buffer& k, const Buffer& v, const Buffer& ck, const Buffer& cv,
    const Buffer& relative, const Buffer& bias, const Buffer& sink, const Buffer* gate) {
  auto count = uint32_t(std::min(uint64_t(past)+1,uint64_t(capacity)));
  if (window) count = std::min(count,window);
  const uint32_t kv = heads/3, stride = kv*width;
  std::vector<float> out(heads*width);
  std::vector<double> logits(count), weights(count);
  for (uint32_t h = 0; h < heads; ++h) {
    double peak = sink.data<float>()[h];
    for (uint32_t distance = 0; distance < count; ++distance) {
      const uint32_t offset = (distance ? ((past-distance)%capacity)*kv : 0)+h/3;
      const float* key = (distance ? ck : k).data<float>()+offset*width;
      double score = 0;
      for (uint32_t c = 0; c < width; ++c) score += double(q.data<float>()[h*width+c])*key[c];
      score /= std::sqrt(double(width));
      if (distance < extent) for (uint32_t c = 0; c < rel; ++c)
        score += double(relative.data<float>()[h*rel+c])*bias.data<float>()[distance*rel+c];
      logits[distance] = score;
      peak = std::max(peak,score);
    }
    double den = std::exp(double(sink.data<float>()[h])-peak);
    for (uint32_t d = 0; d < count; ++d) { weights[d] = std::exp(logits[d]-peak); den += weights[d]; }
    for (uint32_t c = 0; c < width; ++c) {
      double num = 0;
      for (uint32_t d = 0; d < count; ++d) {
        const uint32_t offset = d ? ((past-d)%capacity)*stride+(h/3)*width+c : (h/3)*width+c;
        num += weights[d]*(d ? cv : v).data<float>()[offset];
      }
      double value = num/den;
      if (gate) value /= 1+std::exp(-double(gate->data<float>()[h*width+c]));
      out[h*width+c] = float(value);
    }
  }
  return out;
}

uint32_t check_case(VkDeviceContext& ctx, uint32_t capacity, uint32_t window, uint32_t kv, bool gated) {
  const uint32_t heads = 3*kv, n = heads*width, kn = kv*width, ring = capacity*kn;
  const uint32_t chunks = ((window ? std::min(capacity,window) : capacity)+63)/64;
  const size_t partials = size_t(heads)*chunks*INKLING_GQA_PARTIAL_STRIDE;
  auto q = fixture(ctx,n,1), k = fixture(ctx,kn,2), v = fixture(ctx,kn,3);
  auto relative = fixture(ctx,heads*rel,4), bias = fixture(ctx,extent*rel,5);
  auto sink = fixture(ctx,heads,6), gate = fixture(ctx,n,7);
  sink.data<float>()[0] = -INFINITY; sink.data<float>()[1] = 6; sink.data<float>()[2] = -6;
  auto ck = fixture(ctx,ring+guards,8), cv = fixture(ctx,ring+guards,9);
  auto fk = fixture(ctx,ring+guards,8), fv = fixture(ctx,ring+guards,9);
  auto expected = blank(ctx,n+guards), merged = blank(ctx,n+guards), actual = blank(ctx,n+guards);
  auto scratch = blank(ctx,partials+guards), fscratch = blank(ctx,partials+guards);
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  auto params = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,capacity,window,rel,extent,chunks}));
  auto old = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx)), production = test_value(KernelBatch::create(ctx));
  test_ok(old.add("old chunks","shortconv_gqa",{1,width,heads,kv,13},{kv,1,chunks},
      {{0,q},{1,k},{2,v},{4,ck},{5,cv},{6,relative},{7,bias},{9,scratch,true},{10,step},{11,params}}));
  test_ok(old.add("old merge","shortconv_gqa",{1,width,heads,kv,14},{heads,1,1},
      {{3,gated ? merged : expected,true},{8,sink},{9,scratch},{10,step},{11,params}}));
  test_ok(old.add("old append","shortconv_gqa",{1,width,heads,kv,12},{kv,1,1},
      {{1,k},{2,v},{4,ck,true},{5,cv,true},{10,step},{11,params}}));
  if (gated) test_ok(old.add("old gate","block_ops",{1,n,1,1,2},{heads,1,1},
      {{0,merged},{1,gate},{3,expected,true}}));
  test_ok(candidate.add("fused decode","fused_gqa_decode",{1,width,heads,kv,gated?1u:0u},{kv,1,1},
      {{0,q},{1,k},{2,v},{3,actual,true},{4,fk,true},{5,fv,true},{6,relative},{7,bias},
       {8,sink},{9,fscratch,true},{10,step},{11,params},{12,gate}}));
  auto file = model_runner_test::open_fixture();
  auto cfg = test_value(ModelConfig::create(file));
  cfg.relative = rel; cfg.extent = extent; cfg.attention[0] = {heads,kv,width,false};
  auto state = test_value(ModelState::create(ctx,cfg,0,capacity));
  std::copy_n(ck.data<float>(),ring,state.cache.keys().data<float>());
  std::copy_n(cv.data<float>(),ring,state.cache.values().data<float>());
  std::copy_n(params.data<uint32_t>(),6,state.position.data<uint32_t>());
  auto gpu = test_value(ModelGpu::create(ctx,production,cfg,step,1));
  const auto& result = (*test_value(gpu.attention(q,k,v,relative,bias,sink,state,0,gated?&gate:nullptr)));
  test_ok(production.prepare());
  if (production.measurements().size() != 1 ||
      (*test_value(production.recorded_graph())).dispatches.front().grid != std::array{kv,1u,1u})
    test_require(false, "M1 grouped GQA must record one dispatch per KV-head grid");
  test_ok(candidate.prepare());
  const auto& diag = candidate.measurements().front().diagnostics;
  test_require((*test_value(candidate.recorded_graph())).dispatches.front().workgroup == std::array{1024u,1u,1u},
      "native SIMD8 GQA must cover each chunk's 128 channels directly");
  if (!diag.register_spill_stats || diag.subgroup_size != 8 || !diag.registers || diag.registers > 64 ||
      diag.spills || diag.fills || !diag.workgroup_memory_stats || diag.slm_bytes > 32768)
    test_require(false, "decode GQA exceeds SIMD8/GRF/spill/SLM budget");
  std::vector<uint32_t> positions{0,1,62,63,64,126,127,128,191,192,255,256,
      510,511,512,569,570,571,575,576,1022,1023};
  if (capacity > 1024 && window == 0) positions.insert(positions.end(),{1024,2047,2048});
  if (capacity > 4096 && window == 0) positions.insert(positions.end(),{4030,4031,4032});
  positions.insert(positions.end(),{capacity-1,capacity+2,capacity+3,capacity+2});
  for (uint32_t past : positions) {
    step.data<uint32_t>()[0] = past;
    const auto cpu = reference(past,capacity,window,heads,q,k,v,ck,cv,relative,bias,sink,gated?&gate:nullptr);
    std::vector<float> cpu_k(ck.data<float>(),ck.data<float>()+ring+guards);
    std::vector<float> cpu_v(cv.data<float>(),cv.data<float>()+ring+guards);
    std::copy_n(k.data<float>(),kn,cpu_k.data()+(past%capacity)*kn);
    std::copy_n(v.data<float>(),kn,cpu_v.data()+(past%capacity)*kn);
    for (const auto* buffer : {&expected,&merged,&actual}) std::fill_n(buffer->data<float>(),n+guards,sentinel);
    std::fill_n(scratch.data<float>(),partials+guards,sentinel);
    std::fill_n(fscratch.data<float>(),partials+guards,sentinel);
    test_ok(old.run()); test_ok(candidate.run()); test_ok(production.run()); // Only under an orchestrator GPU lease.
    close(actual,expected,n+guards,"decode GQA differs from old merge/gate or wrote output guard");
    close(fscratch,scratch,partials+guards,"decode GQA changed chunk partials or scratch guard");
    exact(fk,ck,ring+guards,"decode GQA changed key ring/guard");
    exact(fv,cv,ring+guards,"decode GQA changed value ring/guard");
    exact(result,actual,n,"production decode output differs");
    exact(state.cache.keys(),ck,ring,"production key ring differs"); exact(state.cache.values(),cv,ring,"production value ring differs");
    if (std::memcmp(fk.mapped(),cpu_k.data(),fk.size()) || std::memcmp(fv.mapped(),cpu_v.data(),fv.size()))
      test_require(false, "decode GQA disagrees with CPU cache append");
    test_ok(require_kernel_accuracy("decode GQA independent FP64",test_value(kernel_max_error({actual.data<float>(),n},cpu)),2e-6f));
  }
  const std::vector<float> inactive_scratch(fscratch.data<float>(),fscratch.data<float>()+partials+guards);
  step.data<uint32_t>()[1] = 0;
  std::fill_n(actual.data<float>(),n+guards,sentinel);
  std::fill_n(result.data<float>(),n,sentinel);
  test_ok(candidate.run()); test_ok(production.run());
  for (uint32_t i = 0; i < n+guards; ++i)
    if (actual.data<float>()[i] != sentinel) test_require(false, "inactive decode wrote output/guard");
  for (uint32_t i = 0; i < n; ++i)
    if (result.data<float>()[i] != sentinel) test_require(false, "inactive production decode wrote output");
  exact(fk,ck,ring+guards,"inactive decode changed key ring"); exact(fv,cv,ring+guards,"inactive decode changed value ring");
  test_require(std::memcmp(fscratch.mapped(),inactive_scratch.data(),fscratch.size()) == 0,
      "inactive decode changed scratch");
  exact(state.cache.keys(),ck,ring,"inactive production key ring changed"); exact(state.cache.values(),cv,ring,"inactive production value ring changed");
  return diag.registers;
}
}
bool run_fused_gqa_decode_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t registers = 0;
  for (bool gated : {false,true}) for (uint32_t kv : {1u,2u}) {
    registers = std::max(registers,check_case(ctx,1024,0,kv,gated));
    registers = std::max(registers,check_case(ctx,1087,1024,kv,gated));
    registers = std::max(registers,check_case(ctx,137,71,kv,gated));
    registers = std::max(registers,check_case(ctx,1,0,kv,gated));
    if (kv == 2) registers = std::max(registers,check_case(ctx,2113,0,kv,gated));
  }
  for (uint32_t capacity : {640u,641u})
    registers = std::max(registers,check_case(ctx,capacity,0,8,true));
  registers = std::max(registers,check_case(ctx,4161,0,1,true));
  std::cout << "PASS native SIMD8 decode GQA: old chunk/output accuracy, FP64, chunk edges, rings/rewind, guards; max GRFs="
            << registers << '\n';
  return true;
}
}
