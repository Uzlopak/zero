#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <deque>
#include <iostream>

namespace zero {
namespace {
constexpr float sentinel = -12345.f, epsilon = 3e-5f;
Buffer blank(VkDeviceContext& ctx, size_t count) {
  return test_value(kernel_upload<float>(ctx,std::vector<float>(count,sentinel)));
}
// Independent double reference; it shares neither the shader's indexing helpers
// nor the lane/subgroup reduction implementation.
std::array<std::vector<float>,2> cpu_reference(const std::vector<std::vector<float>>& earlier,
    const Buffer& input, const Buffer& projected, const Buffer& taps, const Buffer& state,
    const Buffer& queries, const Buffer& norm, uint32_t past, uint32_t active,
    uint32_t width, uint32_t ntaps, uint32_t frames, bool residual, bool weighted) {
  std::array<std::vector<float>,2> out{std::vector<float>(size_t(active)*width),
                                       std::vector<float>(size_t(active)*width)};
  for (uint32_t t = 0; t < active; ++t) {
    std::vector<std::vector<double>> sources(earlier.size()+1,std::vector<double>(width));
    for (uint32_t c = 0; c < width; ++c) {
      double sum = 0;
      for (uint32_t tap = 0; tap < ntaps; ++tap) {
        const int position = int(t)+int(tap)-int(ntaps-1);
        const double v = position >= 0 ? projected.data<float>()[size_t(position)*width+c] :
            uint32_t(-position) > past ? 0 : state.data<float>()[((past-uint32_t(-position))%frames)*width+c];
        sum += v*taps.data<float>()[c*ntaps+tap];
      }
      double v = (projected.data<float>()[t*width+c]+sum)/std::sqrt(double(ntaps+1));
      if (residual) v += input.data<float>()[t*width+c];
      sources.back()[c] = v;
      out[0][t*width+c] = float(v);
      for (size_t s = 0; s < earlier.size(); ++s) sources[s][c] = earlier[s][t*width+c];
    }
    std::vector<double> scores(sources.size());
    for (size_t s = 0; s < sources.size(); ++s) {
      double squares = 0;
      for (double v : sources[s]) squares += v*v;
      const double inv = 1/std::sqrt(squares/width+1e-6);
      for (uint32_t c = 0; c < width; ++c) {
        sources[s][c] *= inv;
        scores[s] += sources[s][c]*queries.data<float>()[c];
      }
    }
    const auto maximum = std::max_element(scores.begin(),scores.end());
    test_require(maximum != scores.end(),"boundary reference requires at least one source");
    const double peak = *maximum;
    double denominator = 0;
    for (double& v : scores) { v = std::exp((v-peak)/std::sqrt(double(width))); denominator += v; }
    std::vector<double> mixed(width);
    double squares = 0;
    for (uint32_t c = 0; c < width; ++c) {
      for (size_t s = 0; s < sources.size(); ++s) mixed[c] += sources[s][c]*scores[s]/denominator;
      squares += mixed[c]*mixed[c];
    }
    const double inv = weighted ? 1/std::sqrt(squares/width+epsilon) : 1;
    for (uint32_t c = 0; c < width; ++c)
      out[1][t*width+c] = float(mixed[c]*inv*(weighted ? norm.data<float>()[c] : 1));
  }
  return out;
}

uint32_t check_case(VkDeviceContext& ctx, uint32_t m, uint32_t width, uint32_t sources,
                    uint32_t ntaps, bool add_residual, bool weighted, bool cancellation = false,
                    bool adversarial = false) {
  const uint32_t frames = ntaps-1+INKLING_EXPERT_PREFILL_BATCH;
  const size_t count = size_t(m)*width;
  auto input = blank(ctx,count), projected = blank(ctx,count), weights = blank(ctx,width*ntaps);
  auto queries = blank(ctx,width), norm = blank(ctx,width);
  // Every graph sharing production ModelState uses the same physical ring,
  // including narrow/decode graphs after a 64-token prompt chunk.
  const uint32_t allocated_frames = ntaps-1+INKLING_EXPERT_PREFILL_BATCH;
  auto state = blank(ctx,size_t(allocated_frames)*width), oldstate = blank(ctx,size_t(allocated_frames)*width);
  for (size_t i = 0; i < state.size()/4; ++i)
    state.data<float>()[i] = oldstate.data<float>()[i] = float(int(i%19)-9)*0.125f;
  for (uint32_t i = 0; i < width; ++i) {
    queries.data<float>()[i] = cancellation ? 0 : float(int(i%11)-5)*0.125f;
    norm.data<float>()[i] = float(int(i%9)-4)*0.25f;
    for (uint32_t tap = 0; tap < ntaps; ++tap)
      weights.data<float>()[i*ntaps+tap] = cancellation ? 0 : float(int((i+tap)%7)-3)*0.0625f;
  }
  std::vector<std::vector<float>> earlier(sources-1,std::vector<float>(count));
  std::deque<Buffer> bank;
  for (uint32_t s = 0; s+1 < sources; ++s) bank.push_back(blank(ctx,count));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u}));
  auto params = test_value(kernel_upload<float>(ctx,std::array{1e-6f,epsilon,float(ntaps),float(frames)}));
  auto conv_params = test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,6>{}));
  auto mix_params = test_value(kernel_upload<float>(ctx,std::array{1e-6f,0.f,1.f,0.f}));
  auto norm_params = test_value(kernel_upload<float>(ctx,std::array{epsilon,0.f,1.f,0.f}));
  auto conv = blank(ctx,count), residual = blank(ctx,count), expected = blank(ctx,count);
  auto normalized = blank(ctx,count*sources), scores = blank(ctx,size_t(m)*sources);
  auto mixed = blank(ctx,count), actual = blank(ctx,count), actual_residual = blank(ctx,count);
  const Buffer& current = add_residual ? residual : conv;
  std::array<const Buffer*,5> source;
  source.fill(&current);
  for (uint32_t s = 0; s+1 < sources; ++s) source[s] = &bank[s];
  auto old = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  test_ok(old.add("boundary reference conv",m == 64 ? "shortconv_gqa_expert_prefill" : "shortconv_gqa",
      {m,width,ntaps,1,16},{(width+127)/128,1,1},
      {{0,projected},{1,weights},{3,conv,true},{4,oldstate,true},{10,step},{11,conv_params}}));
  if (add_residual) test_ok(old.add("boundary reference residual","block_ops",{1,uint32_t(count),1,1,6},
      {uint32_t((count+127)/128),1,1},{{0,input},{1,conv},{3,residual,true}}));
  test_ok(old.add("boundary reference sources","block_ops",{sources,width,1,1,8},{sources,m,1},
      {{0,*source[0]},{1,*source[1]},{2,mix_params},{3,normalized,true},
       {4,*source[2]},{5,*source[3]},{6,*source[4]}}));
  test_ok(old.add("boundary reference scores","dense_proj",{m*sources,width,1,1,0},{1,m*sources,1},
      {{0,normalized},{1,queries},{3,scores,true}}));
  test_ok(old.add("boundary reference mix","block_ops",{1,width,sources,1,4},{(width+127)/128,1,m},
      {{0,normalized},{1,scores},{3,mixed,true}}));
  if (weighted) test_ok(old.add("boundary reference norm","block_ops",{m,width,1,1,0},{m,1,1},
      {{0,mixed},{1,norm},{2,norm_params},{3,expected,true}}));
  const auto label = "fused boundary M="+std::to_string(m)+" W="+std::to_string(width)+
      " S="+std::to_string(sources)+" residual="+std::to_string(add_residual)+" RMS="+std::to_string(weighted)+
      " adversarial="+std::to_string(adversarial);
  test_ok(candidate.add(label,m>=INKLING_EXPERT_PREFILL_BATCH?"fused_attention_boundary_prefill":"fused_attention_boundary",{m,width,ntaps,sources,(weighted ? 1u : 0u)|(add_residual ? 2u : 0u)},
      {m,1,1},{{0,*source[0]},{1,*source[1]},{2,*source[2]},{3,*source[3]},{4,*source[4]},
       {5,queries},{6,norm},{7,actual,true},{8,params},{10,step},{11,projected},{12,weights},
       {13,state,true},{14,actual_residual,true},{15,input}}));
  // Wrap, a rejected suffix, cursor-only rewind, partial prefix and empty batch.
  const std::array steps{std::array{0u,m},std::array{frames-1,m},std::array{frames,m},
      std::array{frames+1,m > 1 ? m-1 : 1u},std::array{frames+2,0u},std::array{frames+2,m}};
  uint32_t iteration = 0;
  for (const auto& [past,active] : steps) {
    ++iteration;
    step.data<uint32_t>()[0] = past; step.data<uint32_t>()[1] = active;
    for (size_t i = 0; i < count; ++i) {
      const float v = float(int((i+iteration*3)%29)-14)*0.125f;
      projected.data<float>()[i] = cancellation ? 0 : v;
      input.data<float>()[i] = cancellation ? -0.f : float(int((i+iteration)%17)-8)*0.25f;
      for (uint32_t s = 0; s+1 < sources; ++s) {
        float value = cancellation ? (s&1 ? -v : v) : v+float(s)*0.03125f;
        if (adversarial) {
          // Different magnitudes in each virtual SIMD16 group expose a changed
          // RMS reduction tree; irregular mantissas expose missing FP32 edges.
          constexpr std::array exponents{3,-12,0,-5,2,-10,-1,-3};
          const uint32_t column = uint32_t(i%width);
          const float mantissa = std::bit_cast<float>(0x3f000001u |
              ((column*193939u+s*34567u+iteration*1237u)&0x007fffffu));
          value = std::ldexp(mantissa,exponents[((column/16)+s)%8]);
          if ((column+s)&1) value = -value;
        }
        bank[s].data<float>()[i] = earlier[s][i] = value;
      }
    }
    const auto cpu = cpu_reference(earlier,input,projected,weights,state,queries,norm,
                                  past,active,width,ntaps,frames,add_residual,weighted);
    std::vector<float> cpu_ring(state.data<float>(),state.data<float>()+state.size()/4);
    for (uint32_t t = 0; t < active; ++t)
      std::copy_n(projected.data<float>()+t*width,width,cpu_ring.data()+((past+t)%frames)*width);
    std::fill_n(actual.data<float>(),count,sentinel);
    std::fill_n(actual_residual.data<float>(),count,sentinel);
    test_ok(old.run()); test_ok(candidate.run()); // Invoked only under the orchestrator's GPU lease.
    const size_t active_bytes = size_t(active)*width*sizeof(float);
    const Buffer& oldmix = weighted ? expected : mixed;
    if (std::memcmp(actual_residual.mapped(),current.mapped(),active_bytes))
      test_require(false, label+" residual differs from old convolution/residual");
    for (size_t i=0;i<active_bytes/sizeof(float);++i)
      test_require(test_fp32_close(actual.data<float>()[i],oldmix.data<float>()[i]),
          label+" depth differs from old chain");
    if (std::memcmp(state.mapped(),oldstate.mapped(),state.size()) ||
        std::memcmp(state.mapped(),cpu_ring.data(),state.size()))
      test_require(false, label+" full ring differs after wrap/rewind");
    if (active) {
      test_ok(require_kernel_accuracy("boundary CPU residual",test_value(kernel_max_error({actual_residual.data<float>(),cpu[0].size()},cpu[0])),3e-6f));
      test_ok(require_kernel_accuracy("boundary CPU depth",test_value(kernel_max_error({actual.data<float>(),cpu[1].size()},cpu[1])),2e-4f));
    }
    for (size_t i = size_t(active)*width; i < count; ++i)
      if (actual.data<float>()[i] != sentinel || actual_residual.data<float>()[i] != sentinel)
        test_require(false, label+" inactive output changed");
  }
  return candidate.measurements().back().diagnostics.registers;
}
}

bool run_fused_boundary_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t registers = 0;
  const auto check = [&](uint32_t m,uint32_t width,uint32_t sources,uint32_t ntaps,
                         bool residual,bool weighted,bool cancellation=false,bool adversarial=false) {
    registers = std::max(registers,check_case(ctx,m,width,sources,ntaps,residual,weighted,cancellation,adversarial));
  };
  for (uint32_t m : {1u,4u,8u,64u}) {
    for (bool residual : {false,true}) for (bool weighted : {false,true}) {
      for (uint32_t sources : {1u,2u,3u,4u,5u}) check(m,160,sources,4,residual,weighted);
      check(m,2304,5,4,residual,weighted);
    }
    check(m,160,3,4,true,true,true);
    check(m,160,1,1,false,true);
    // Single-source RMS now uses the same prepare/finish path as all other
    // source counts; cover both long strided chains and the scalar score tail.
    check(m,2304,1,4,true,true);
    check(m,131,1,4,false,false);
    for (uint32_t sources : {2u,3u,4u,5u}) {
      check(m,2304,sources,4,true,true,false,true);
      check(m,131,sources,4,true,true,false,true);
    }
  }
  std::cout << "PASS fused attention boundary exact old chain/CPU, full ring, inactive/wrap/rewind; max GRFs="
            << registers << ", zero spills/fills\n";
  return true;
}
}
