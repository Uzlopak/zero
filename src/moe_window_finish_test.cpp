#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "nvfp4_codec.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <cstdlib>
#include <iostream>
#include <numeric>

namespace zero {
namespace {
constexpr uint32_t h=128,k=64,experts=128,top=8,taps=4,guard=17;
constexpr float canary=-713.25f;
std::vector<uint8_t> matrix(size_t blocks,uint32_t seed) {
  std::vector<uint8_t> out(blocks*36);
  for (size_t block=0;block<blocks;++block) {
    for (uint32_t group=0;group<4;++group) out[block*36+group]=uint8_t(8+(block+group+seed)%9);
    for (uint32_t i=0;i<32;++i) out[block*36+4+i]=uint8_t(block*31+i*17+seed);
  }
  return out;
}
float dot(std::span<const uint8_t> raw,size_t row,std::span<const float> x) {
  double sum=0;
  for (uint32_t group=0;group<x.size()/64;++group) {
    BlockNVFP4 block{};
    std::memcpy(&block,raw.data()+(row*(x.size()/64)+group)*36,36);
    for (uint32_t i=0;i<64;++i) sum+=double(nvfp4_value(block,i))*x[group*64+i];
  }
  return float(sum);
}
std::vector<float> reference(std::span<const uint8_t> gate,std::span<const uint8_t> down,
    std::span<const float> input,std::span<const ModelMoeRoute> routes,std::span<const float> scales,uint32_t rows) {
  std::vector<float> result(size_t(rows)*h),activation(k);
  for (uint32_t t=0;t<rows;++t) for (uint32_t slot=0;slot<top;++slot) {
    const auto route=routes[t*top+slot];
    for (uint32_t i=0;i<k;++i) {
      const auto x=input.subspan(size_t(t)*h,h);
      const float g=dot(gate,size_t(route.expert)*2*k+i,x)*scales[route.expert];
      const float u=dot(gate,size_t(route.expert)*2*k+k+i,x)*scales[route.expert];
      activation[i]=(0.7f*std::tanh(g/0.7f)*float(1./(1.+std::exp(-double(g)))))*(1.25f*std::tanh(u/1.25f));
    }
    for (uint32_t i=0;i<h;++i)
      result[t*h+i]+=(dot(down,size_t(route.expert)*h+i,activation)*scales[route.expert])*route.weight;
  }
  return result;
}
std::vector<ModelMoeRoute> select(std::span<const float> router,std::span<const float> input,uint32_t rows) {
  std::vector<ModelMoeRoute> routes;
  for (uint32_t t=0;t<rows;++t) {
    std::vector<float> p(experts);
    std::vector<uint32_t> order(experts);std::iota(order.begin(),order.end(),0u);
    for (uint32_t e=0;e<experts;++e) {
      double sum=0;for (uint32_t i=0;i<h;++i) sum+=double(router[e*h+i])*input[t*h+i];
      p[e]=float(1./(1.+std::exp(-sum)));
    }
    std::stable_sort(order.begin(),order.end(),[&](uint32_t a,uint32_t b){return p[a]>p[b];});
    float sum=0;for (uint32_t i=0;i<top;++i) sum+=p[order[i]];
    for (uint32_t i=0;i<top;++i) routes.push_back({order[i],p[order[i]]/(sum+1e-20f)});
  }
  return routes;
}
void check(VkDeviceContext& ctx,uint32_t rows,bool enabled) {
  const uint32_t frames=taps-1+rows+3;
  const ModelMoeSpec spec{h,k,experts,top,0.7f,1.25f,1.f};
  const auto gate=matrix(size_t(experts)*2*k*(h/64),3),down=matrix(size_t(experts)*h*(k/64),7);
  std::vector<float> scales(experts),router(size_t(experts)*h),bias(experts);
  for (uint32_t e=0;e<experts;++e) scales[e]=float(int(e%5)-2)*0.25f;
  for (uint32_t token=0;token<rows;++token) for (uint32_t slot=0;slot<top;++slot)
    router[((token*17+slot*13)%experts)*h+token]=float(top-slot);
  auto weights=test_value(ModelMoeWeights::create(ctx,spec,{gate,down,router,bias,scales,scales}));
  auto scratch=test_value(ModelMoeScratch::create(ctx,spec,rows));
  std::vector<uint32_t> header(20);header[1]=rows;
  auto step=test_value(kernel_upload<uint32_t>(ctx,header));
  std::vector<float> input(size_t(rows)*h),conv(h*taps),residual(size_t(rows)*h),initial(size_t(frames)*h+guard,canary);
  for (size_t i=0;i<conv.size();++i) conv[i]=float(int((i*11)%31)-15)*0.00473f;
  for (size_t i=0;i<residual.size();++i) residual[i]=float(int((i*7)%47)-23)*0.0083f;
  for (size_t i=0;i<size_t(frames)*h;++i) initial[i]=float(int((i*13)%41)-20)*0.0071f;
  auto x=test_value(kernel_upload<float>(ctx,input)),w=test_value(kernel_upload<float>(ctx,conv));
  auto r=test_value(kernel_upload<float>(ctx,residual)),state=test_value(kernel_upload<float>(ctx,initial));
  auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(rows*h+guard,canary)));
  auto batch=test_value(KernelBatch::create(ctx));
  const ModelMoeEpilogue epilogue{&w,&state,&r,taps,frames};
  test_ok(weights.record(batch,x,output,scratch,&step,nullptr,&epilogue));
  test_ok(batch.prepare());
  const auto& graph=*test_value(batch.recorded_graph());
  test_require(std::ranges::any_of(graph.dispatches,[](const auto& d){return d.shader=="inkling_moe_xmx_down_finish";})==enabled &&
      std::ranges::any_of(graph.dispatches,[](const auto& d){return d.shader=="inkling_moe_down_finish";})==enabled &&
      std::ranges::any_of(graph.dispatches,[](const auto& d){return d.shader=="fused_moe_output";})!=enabled,
      "window finish selection must preserve the faster control by default");
  for (const auto& d:graph.dispatches) if (d.shader.ends_with("down_finish"))
    test_require(d.grfs && *d.grfs<=64 && d.spills==0 && d.fills==0 && d.subgroup==8,"window finish resource gate");
  for (uint32_t replay=0;replay<rows+8;++replay) {
    const uint32_t active=replay%(rows+1),past=replay==rows+7?0xfffffffdu:replay*7;
    step.data<uint32_t>()[0]=past;step.data<uint32_t>()[1]=active;
    for (uint32_t t=0;t<rows;++t) for (uint32_t i=0;i<h;++i)
      input[t*h+i]=i<8?0.f:float(int((i*19+t*7+replay*13)%61)-30)/127.f;
    for (uint32_t t=0;t<rows;++t) input[t*h+(replay%2?t:0u)]=1.f;
    if (replay==3) for (float& value:input) value*=1e-10f;
    if (replay==2 && active>0) input[17]=0x1p-80f; // Force exact FP32 repair of an activation row.
    std::ranges::copy(input,x.data<float>());
    const auto routes=select(router,input,active);
    const auto sums=reference(gate,down,input,routes,scales,active);
    const std::vector<float> old(state.data<float>(),state.data<float>()+initial.size());
    auto expected_state=old;
    std::vector<float> expected(size_t(active)*h);
    for (uint32_t t=0;t<active;++t) for (uint32_t c=0;c<h;++c) {
      float sum=0;
      for (uint32_t tap=0;tap<taps;++tap) {
        const int offset=int(t)+int(tap)-int(taps-1);
        const float value=offset>=0?sums[uint32_t(offset)*h+c]:uint32_t(-offset)>past?0.f:
            old[((past-uint32_t(-offset))%frames)*h+c];
        sum=std::fma(value,conv[c*taps+tap],sum);
      }
      expected[t*h+c]=(sums[t*h+c]+sum)*(1.f/std::sqrt(float(taps+1)))+residual[t*h+c];
      expected_state[((past+t)%frames)*h+c]=sums[t*h+c];
    }
    std::fill_n(output.data<float>(),rows*h+guard,canary);
    test_ok(batch.run());
    for (size_t i=0;i<routes.size();++i)
      test_require(scratch.routes()[i].expert==routes[i].expert &&
          std::abs(scratch.routes()[i].weight-routes[i].weight)<=2e-6f,"window router CPU mismatch");
    for (size_t i=0;i<expected.size();++i)
      test_require(std::isfinite(output.data<float>()[i]) && std::abs(output.data<float>()[i]-expected[i])<=2e-5f,
          "fused window differs from independent CPU projection/convolution");
    for (size_t i=expected.size();i<size_t(rows)*h+guard;++i)
      test_require(output.data<float>()[i]==canary,"window wrote inactive output/guard");
    for (size_t i=0;i<old.size();++i) {
      const bool changed=i<size_t(frames)*h && expected_state[i]!=old[i];
      test_require(changed?std::abs(state.data<float>()[i]-expected_state[i])<=2e-5f:state.data<float>()[i]==old[i],
          "window history or guard differs from CPU reference");
    }
  }
}
}
}
int main() {
  auto ctx=zero::test_value(zero::VkDeviceContext::create());
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  zero::test_require(unsetenv("ZERO_MOE_WINDOW_FINISH")==0,"restore default finish");
  for (uint32_t rows:{4u,8u}) zero::check(ctx,rows,false);
  zero::test_require(setenv("ZERO_MOE_WINDOW_FINISH","1",1)==0,"select fused finish");
  for (uint32_t rows:{4u,8u}) zero::check(ctx,rows,true);
  zero::test_require(setenv("ZERO_MOE_WINDOW_FINISH","0",1)==0,"select control finish");
  zero::check(ctx,4,false);
  for (const char* invalid:{"2","bad"}) {
    zero::test_require(setenv("ZERO_MOE_WINDOW_FINISH",invalid,1)==0,"select invalid finish");
    zero::test_require(!zero::ModelMoeScratch::create(ctx,{128,64,128,8,0.7f,1.25f,1.f},4),"invalid finish mode accepted");
  }
  zero::test_require(unsetenv("ZERO_MOE_WINDOW_FINISH")==0,"restore finish setting");
  for (uint32_t rows:{4u,8u}) for (const auto* shader:{"inkling_moe_xmx_down_finish","inkling_moe_down_finish"}) {
    const uint32_t mode=std::string_view(shader)=="inkling_moe_down_finish"?INKLING_MOE_PACKED|INKLING_MOE_FALLBACK:0u;
    auto pipeline=zero::test_value(zero::ComputePipeline::create(ctx,"build/"+std::string(shader)+".spv",
        {rows,2304,1152,4u|(259u<<INKLING_DOWN_EPILOGUE_SHIFT),mode,true,16}));
    const auto d=zero::test_value(pipeline.diagnostics(false));
    zero::test_require(d.subgroup_size==8 && d.registers>0 && d.registers<=64 && !d.spills && !d.fills,
        "production window finish exceeds resources");
    std::cout<<"resources shader="<<shader<<" rows="<<rows<<" grf="<<d.registers<<" slm="<<d.slm_bytes
        <<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
  }
  zero::test_ok(ctx.validation_status());
  std::cout<<"PASS M4/M8 fused Down finish: CPU dots, repair, active rows, replay, history and guards\n";
}
