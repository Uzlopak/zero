#include "nvfp4_gpu.hpp"
#include "test_support.hpp"
#include "moe_dispatch_status.hpp"

#include <algorithm>
#include <cmath>
#include <array>
#include <numeric>
#include <vector>

namespace {
void check_scalar(uint32_t batch, uint32_t experts, uint32_t intermediate, bool near_tie=false) {
  constexpr uint32_t hidden=64;
  std::vector<float> x(size_t(batch)*hidden, 1.f), norm(hidden,1.f);
  std::vector<float> router(size_t(experts)*hidden), gate_scale(experts), down_scale(experts);
  const size_t records=size_t(experts)*intermediate;
  std::vector<uint8_t> gate_up(2*records*36), down(records*36);
  // Only K0 and K8 contribute to the two projections. Their nibbles share
  // a byte. The Down projection reads the very last SwiGLU row of each expert.
  for (uint32_t t=0; t<batch; ++t) x[t*hidden+8]=0.5f + float(t)/16;
  for (uint32_t e=0; e<experts; ++e) {
    router[e*hidden]=e<8 ? 0.125f*float(8-e) : -8.f;
    if (near_tie) router[e*hidden]=e==8 ? 0.f : -0x1p-26f;
    gate_scale[e]=0.25f+float(e%8)*0.0625f;
    down_scale[e]=0.75f+float(e%8)*0.125f;
    for (uint32_t row=0; row<intermediate; ++row) {
      auto* gate=gate_up.data()+(size_t(e)*2*intermediate+row)*36;
      auto* up=gate+size_t(intermediate)*36;
      gate[0]=up[0]=0x38;
      gate[4]=0x42; // K0=1, K8=2
      up[4]=0x21;   // K0=0.5, K8=1
    }
    for (uint32_t row=0; row<hidden; ++row) {
      auto* last=down.data()+((size_t(e)*hidden+row+1)*(intermediate/64)-1)*36;
      last[3]=0x38;
      last[35]=0x20; // K63=1 in the last block
    }
  }
  auto gpu=zero::test_value(zero::Nvfp4Gpu::create({batch,hidden,intermediate,experts,1},
      {x,norm,router,gate_scale,down_scale,gate_up,down},false));
  zero::test_require(zero::test_value(gpu.diagnostics()).subgroup_size==8,"scalar MoE must use physical SIMD8");
  zero::test_value(gpu.dispatch(2));
  for (uint32_t t=0; t<batch; ++t) {
    const float k8=x[t*hidden+8];
    const double inv=1.0/std::sqrt((63.0+k8*k8)/hidden+1e-6);
    double denom=0, expected=0;
    for (uint32_t e=0; e<experts; ++e) denom+=std::exp(inv*router[e*hidden]);
    std::vector<uint32_t> ranked(experts);
    std::iota(ranked.begin(),ranked.end(),0u);
    std::stable_sort(ranked.begin(),ranked.end(),[&](auto a,auto b){return router[a*hidden]>router[b*hidden];});
    for (uint32_t slot=0; slot<8; ++slot) {
      const auto e=ranked[slot];
      zero::test_require(gpu.routed_experts()[t*8+slot]==e,"scalar MoE chose the wrong expert");
      const double gate=inv*(1.0+2.0*k8)*gate_scale[e];
      const double up=inv*(0.5+k8)*gate_scale[e];
      const double probability=std::exp(inv*router[e*hidden])/denom;
      expected+=probability*down_scale[e]*up*gate/(1.0+std::exp(-gate));
    }
    for (float value : gpu.output().subspan(size_t(t)*hidden,hidden))
      zero::test_require(std::isfinite(value) && std::abs(value-expected)<1e-3,
                         "scalar MoE disagrees with independently scaled and routed projections");
  }
}
}

int main() {
  const std::array<uint32_t,4> done{0x33333333,0x40000002,80,48};
  zero::test_ok(zero::check_scalar_completion(done,2,64,32));
  for (const auto& [field,value] : {std::pair{0u,0u},std::pair{1u,0x80000002u},
                                   std::pair{2u,63u},std::pair{3u,31u},std::pair{2u,97u}}) {
    auto state=done;
    state[field]=value;
    zero::test_require(!zero::check_scalar_completion(state,2,64,32),"accepted incomplete scalar dispatch");
  }
  check_scalar(2,128,64);
  check_scalar(2,8,64);
  check_scalar(1,9,64,true); // Unequal raw logits can round to the same exponential.
  // 135168 Gate claims exceed 4096 claims for each of the 32 SIMD8 subgroups.
  check_scalar(8,8,2112);
}
