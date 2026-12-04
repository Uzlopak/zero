#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <cmath>
#include <cstring>
#include <iostream>

namespace {
using namespace zero;
constexpr float canary=-713.25f;
constexpr uint32_t guard=17;

Buffer make(VkDeviceContext& ctx,size_t count) {
  return test_value(kernel_upload<float>(ctx,std::vector<float>(count,canary)));
}
void fixture(VkDeviceContext& ctx,uint32_t m,uint32_t taps,uint32_t top,bool small_ring=false,uint32_t token_tile=32) {
  constexpr uint32_t h=193;
  const uint32_t frames=small_ring?taps+2:taps-1+std::max(8u,m)+7u;
  auto partials=make(ctx,size_t(m)*top*h),weights=make(ctx,h*taps),residual=make(ctx,size_t(m)*h);
  auto state=make(ctx,size_t(frames)*h+guard),old_state=make(ctx,state.size()/4);
  auto output=make(ctx,size_t(m)*h+guard),reference=make(ctx,output.size()/4);
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u}));
  for (size_t i=0;i<size_t(frames)*h;++i) state.data<float>()[i]=float(int((i*13)%41)-20)*0.0071f;
  std::memcpy(old_state.mapped(),state.mapped(),state.size());
  auto candidate=test_value(KernelBatch::create(ctx)),old=test_value(KernelBatch::create(ctx));
  const uint32_t mode=token_tile==32?0u:token_tile<<INKLING_MOE_OUTPUT_TOKEN_SHIFT;
  test_ok(candidate.add("fused MoE output","fused_moe_output",{m,h,taps,frames,mode},
      {(h+127)/128,taps<=8?(m+token_tile-1)/token_tile:1u,1},
      {{1,weights},{4,state,true},{5,partials},{6,residual},{7,output,true},{10,step}}));
  test_ok(old.add("original fused arithmetic","fused_moe_output",
      {m,h,taps,frames,INKLING_MOE_OUTPUT_LEGACY},{(h+127)/128,1,1},
      {{1,weights},{4,old_state,true},{5,partials},{6,residual},{7,reference,true},{10,step}}));
  const auto& d=candidate.measurements().front().diagnostics;
  test_require(d.register_spill_stats && d.workgroup_memory_stats && d.subgroup_size==8 &&
      d.registers && d.registers<=64 && !d.spills && !d.fills && !d.slm_bytes,
      "MoE output compiler resource gate failed");
  std::vector<uint32_t> counts{m,m-1,1u,0u,std::min(m,17u),std::min(m,7u),std::min(m,17u)};
  if (m<=8) for (uint32_t count=0;count<=m;++count) counts.push_back(count);
  const std::array positions{0u,2u,frames-1,frames+1,frames+3,2*frames+5,0xfffffffdu};
  for (uint32_t replay=0;replay<counts.size();++replay) {
    const uint32_t count=counts[replay],past=positions[replay%positions.size()];
    step.data<uint32_t>()[0]=past;step.data<uint32_t>()[1]=count;
    for (size_t i=0;i<partials.size()/4;++i)
      partials.data<float>()[i]=float(int((i*17+replay*23)%53)-26)*0.00637f;
    for (uint32_t t=0;t<m;++t) for (uint32_t c=0;c<h;++c) if (top>=3) {
      partials.data<float>()[(size_t(t)*top)*h+c]=65536.f;
      partials.data<float>()[(size_t(t)*top+1)*h+c]=0.001f;
      partials.data<float>()[(size_t(t)*top+2)*h+c]=-65536.f;
    }
    for (uint32_t i=0;i<h*taps;++i) weights.data<float>()[i]=float(int((i*11+replay)%31)-15)*0.00473f;
    for (size_t i=0;i<residual.size()/4;++i) residual.data<float>()[i]=float(int((i*7+replay)%47)-23)*0.0083f;
    const std::vector<float> saved_partials(partials.data<float>(),partials.data<float>()+partials.size()/4);
    std::vector<float> expected_state(state.data<float>(),state.data<float>()+state.size()/4);
    std::vector<float> cpu(size_t(count)*h);
    // Independent scalar oracle intentionally recomputes routing-order sums
    // from immutable partials, reading the pre-dispatch history for old tokens.
    const auto sum_routes=[&](uint32_t t,uint32_t c) {
      float sum=0;
      for (uint32_t r=0;r<top;++r) sum+=saved_partials[(size_t(t)*top+r)*h+c];
      return sum;
    };
    const float scale=1.f/std::sqrt(float(taps+1));
    for (uint32_t t=0;t<count;++t) for (uint32_t c=0;c<h;++c) {
      float sum=0;
      for (uint32_t tap=0;tap<taps;++tap) {
        const int index=int(t)+int(tap)-int(taps-1);
        const float x=index>=0?sum_routes(uint32_t(index),c):uint32_t(-index)>past?0.f:
            expected_state[size_t((past-uint32_t(-index))%frames)*h+c];
        sum=std::fma(x,weights.data<float>()[c*taps+tap],sum);
      }
      const float conv=(sum_routes(t,c)+sum)*scale;
      cpu[size_t(t)*h+c]=conv+residual.data<float>()[size_t(t)*h+c];
    }
    for (uint32_t t=0;t<count;++t) for (uint32_t c=0;c<h;++c)
      expected_state[size_t((past+t)%frames)*h+c]=sum_routes(t,c);
    std::fill_n(output.data<float>(),output.size()/4,canary);
    test_ok(old.run());
    test_ok(candidate.run());
    test_require(!std::memcmp(output.mapped(),reference.mapped(),size_t(count)*h*4),
        "MoE output differs from original fused arithmetic M="+std::to_string(m)+
        " taps="+std::to_string(taps)+" top="+std::to_string(top)+" replay="+std::to_string(replay));
    for (size_t i=0;i<cpu.size();++i)
      test_require(std::isfinite(output.data<float>()[i]) && std::abs(output.data<float>()[i]-cpu[i])<=2e-6f,
          "MoE output independent CPU oracle mismatch");
    for (size_t i=size_t(count)*h;i<output.size()/4;++i)
      test_require(output.data<float>()[i]==canary,"MoE inactive output or tail guard changed");
    test_require(!std::memcmp(state.mapped(),old_state.mapped(),state.size()),"MoE reference ring mismatch");
    test_require(!std::memcmp(state.mapped(),expected_state.data(),state.size()),"MoE CPU ring or guard mismatch");
    test_require(!std::memcmp(partials.mapped(),saved_partials.data(),partials.size()),"MoE partials mutated");
  }
}
}

int main() {
  auto ctx=test_value(VkDeviceContext::create());
  for (uint32_t m:{1u,4u,8u,64u,65u,256u,768u,1024u}) fixture(ctx,m,4,8);
  for (uint32_t taps:{1u,2u,7u,8u,9u,17u}) fixture(ctx,64,taps,3);
  fixture(ctx,8,4,1);
  fixture(ctx,64,4,8,true);
  for (uint32_t m:{4u,8u}) for (uint32_t tile:{1u,2u,4u,32u}) {
    fixture(ctx,m,4,8,false,tile);
    fixture(ctx,m,4,8,true,tile);
    fixture(ctx,m,9,3,false,tile);
  }
  for (uint32_t m:{4u,8u,64u,128u,256u,512u,768u,1024u}) {
    auto pipeline=test_value(ComputePipeline::create(ctx,"build/fused_moe_output.spv",
        {m,2304,4,std::max(m,256u)+3u,0,true,16}));
    const auto d=test_value(pipeline.diagnostics(false));
    test_require(d.register_spill_stats && d.workgroup_memory_stats && d.subgroup_size==8 &&
        d.registers && d.registers<=64 && !d.spills && !d.fills && !d.slm_bytes,
        "production MoE output resource gate failed");
    std::cout<<"M="<<m<<" H=2304 SIMD="<<d.subgroup_size<<" GRF="<<d.registers
        <<" spills="<<d.spills<<" fills="<<d.fills<<" SLM="<<d.slm_bytes<<'\n';
  }
  std::cout<<"PASS MoE output exact legacy/CPU parity, routing cancellation, changed-input replay, tails and history wrap\n";
}
