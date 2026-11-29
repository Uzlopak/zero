#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <iostream>

namespace zero {
namespace {
using Values = std::vector<float>;
constexpr uint32_t branches = INKLING_LOOP_QKV_BRANCHES;
constexpr size_t guards = 16;
constexpr float canary = -32768.0f;

Values fixture(size_t count, uint32_t seed, float scale = 1.0f) {
  Values values(count);
  for (size_t i = 0; i < count; ++i)
    values[i] = float(int((i*(seed+3)+i/17+seed*13)%239)-119)*scale/127.0f;
  return values;
}
// Independent scalar FP64 reference with separate dot and RMS accumulation;
// no vec4 panels, SIMD16 reductions, or shader address-selection helpers.
Values reference(uint32_t m, uint32_t h, uint32_t rank, uint32_t branch,
                 const Values& current, const Values& messages, const Values& down) {
  Values result(size_t(m)*rank);
  for (uint32_t t = 0; t < m; ++t) {
    const size_t ci = size_t(t)*h, mi = (size_t(t)*4+branch)*h;
    double cn = 0.0, mn = 0.0;
    for (uint32_t c = 0; c < h; ++c) {
      cn += double(current[ci+c])*current[ci+c];
      mn += double(messages[mi+c])*messages[mi+c];
    }
    const double cs = 1.0/std::sqrt(cn/h+1e-6), ms = 1.0/std::sqrt(mn/h+1e-6);
    for (uint32_t r = 0; r < rank; ++r) {
      double cd = 0.0, md = 0.0;
      for (uint32_t c = 0; c < h; ++c) {
        cd += double(current[ci+c])*down[size_t(2*r)*h+c];
        md += double(messages[mi+c])*down[size_t(2*r+1)*h+c];
      }
      result[size_t(t)*rank+r] = float(cd*cs+md*ms);
    }
  }
  return result;
}

uint32_t check_case(VkDeviceContext& ctx, uint32_t m, uint32_t h, uint32_t rank) {
  const auto message_values = fixture(size_t(m)*4*h,29);
  const auto messages = test_value(kernel_upload<float>(ctx,message_values));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{23u,m,0u,0u}));
  const size_t count = size_t(m)*rank;
  std::array<Values,branches> x, weights, cpu;
  std::array<Buffer,branches> current, down, expected, actual;
  auto baseline = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  for (uint32_t b = 0; b < branches; ++b) {
    // Each branch and token differs: swaps must not pass via shared fixtures.
    x[b] = fixture(size_t(m)*h,3+b*7);
    weights[b] = fixture(size_t(2)*h*rank,11+b*3,0.016f);
    current[b] = test_value(kernel_upload<float>(ctx,x[b]));
    down[b] = test_value(kernel_upload<float>(ctx,weights[b]));
    expected[b] = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    actual[b] = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    cpu[b] = reference(m,h,rank,b,x[b],message_values,weights[b]);
    test_ok(baseline.add("old down branch "+std::to_string(b),"loop_down",{m,h,rank,b+1,0},
        {rank,m,1},{{0,current[b]},{1,messages},{2,down[b]},{3,expected[b],true}}));
  }
  // Extra workgroups exercise uniform rank/role and token guards. Step is
  // intentionally irrelevant: every padded row must still match the old path.
  test_ok(candidate.add("horizontal down","loop_down_qkv",{m,h,rank,1,0},{branches*rank+2,m+1,1},
      {{0,current[0]},{1,messages},{2,down[0]},{3,actual[0],true},
       {4,current[1]},{5,current[2]},{6,down[1]},{7,down[2]},
       {8,actual[1],true},{9,actual[2],true},{10,step}}));
  const auto& d = candidate.measurements().back().diagnostics;
  if (!d.register_spill_stats || d.subgroup_size != 16 || !d.registers || d.registers > 45 ||
      d.spills || d.fills)
    test_require(false, "horizontal down requires SIMD16, <=45 GRFs and zero spills/fills");
  for (uint32_t active : {m,m-1,0u}) {
    step.data<uint32_t>()[0] = active == m ? 23 : 17;
    step.data<uint32_t>()[1] = active;
    for (uint32_t b = 0; b < branches; ++b) {
      std::fill_n(expected[b].data<float>(),count+guards,canary);
      std::fill_n(actual[b].data<float>(),count+guards,canary);
    }
    test_ok(baseline.run()); test_ok(candidate.run()); // Only under the orchestrator's GPU lease.
    for (uint32_t b = 0; b < branches; ++b) {
      for (size_t i = 0; i < count; ++i)
        if (!std::isfinite(actual[b].data<float>()[i]) ||
            std::bit_cast<uint32_t>(actual[b].data<float>()[i]) !=
            std::bit_cast<uint32_t>(expected[b].data<float>()[i]))
          test_require(false, "horizontal down mismatch M="+std::to_string(m)+
              " H="+std::to_string(h)+" R="+std::to_string(rank)+
              " branch="+std::to_string(b)+" index="+std::to_string(i));
      test_ok(require_kernel_accuracy("loop down independent FP64",
          test_value(kernel_max_error({actual[b].data<float>(),count},cpu[b])),2e-5f));
      for (const auto* output : {&expected[b],&actual[b]})
        if (!std::all_of(output->data<float>()+count,output->data<float>()+count+guards,
                         [](float v) { return v == canary; }))
          test_require(false, "horizontal down output canary overwritten");
    }
  }
  return d.registers;
}
}

bool run_loop_down_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t registers = 0;
  for (uint32_t m : {1u,4u,8u,64u})
    for (auto [h,rank] : {std::array{4u,1u},std::array{68u,7u},
                          std::array{160u,65u},std::array{2304u,64u}})
      registers = std::max(registers,check_case(ctx,m,h,rank));
  std::cout << "PASS horizontal loop down: bitwise old/FP64, distinct branches, rank tails, "
               "padded rows, extra workgroups and canaries; max GRFs=" << registers << '\n';
  return true;
}
}
