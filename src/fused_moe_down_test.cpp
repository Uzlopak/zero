#include "test_support.hpp"
#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <optional>

namespace zero {
namespace {
constexpr float canary=-713.25f;
bool same_values(const void* a,const void* b,size_t bytes) {
  const auto* actual=static_cast<const float*>(a);
  const auto* expected=static_cast<const float*>(b);
  for (size_t i=0;i<bytes/sizeof(float);++i)
    if (expected[i]==canary ? actual[i]!=canary : !test_fp32_close(actual[i],expected[i])) return false;
  return true;
}
void check_production_decode(VkDeviceContext& ctx,uint32_t frames,bool q8=false) {
  constexpr uint32_t h=2304,k=1152,experts=8,top=8,taps=4,guards=16;
  const ModelMoeSpec spec{h,k,experts,top,4.f,25.f,1.f};
  const auto raw=[q8](size_t blocks,uint32_t seed) {
    std::vector<uint8_t> data(blocks*(q8?68:36));
    if (q8) {
      const std::array<uint16_t,4> scales{0u,0x2110u,0x9800u,0x1a00u};
      for (size_t b=0;b<blocks*2;++b) {
        std::memcpy(data.data()+b*34,&scales[(b+seed)%4],2);
        for (uint32_t j=0;j<32;++j) data[b*34+2+j]=uint8_t(b*53+j*37+seed);
      }
      return data;
    }
    for(size_t b=0;b<blocks;++b) {
      for(uint32_t s=0;s<4;++s)data[b*36+s]=uint8_t(24+(b+s+seed)%9);
      for(uint32_t j=0;j<32;++j)data[b*36+4+j]=uint8_t(b*31+j*17+seed);
    }
    return data;
  };
  const auto gate=raw(size_t(experts)*2*k*(h/64),3);
  const auto down=raw(size_t(experts)*h*(k/64),7);
  const std::vector<float> router(size_t(experts)*h),bias(experts),scales(experts,1.f);
  auto weights=test_value(ModelMoeWeights::create(ctx,spec,{gate,down,router,bias,scales,scales,q8}));
  auto scratch=test_value(ModelMoeScratch::create(ctx,spec));
  const auto routing=test_value(weights.routing(scratch,nullptr));
  for(uint32_t s=0;s<top;++s)routing.routes->data<ModelMoeRoute>()[s]={uint32_t((s*3+7)%experts),float(s+1)/36.f};
  const auto fixture=[&](size_t n,uint32_t seed) {
    std::vector<float> x(n);
    for(size_t j=0;j<n;++j)x[j]=float(int((j*17+seed)%53)-26)*0.015625f;
    return test_value(kernel_upload<float>(ctx,x));
  };
  auto input=fixture(h,1),residual=fixture(h,3),conv=fixture(h*taps,4);
  auto state=fixture(size_t(frames)*h+guards,5),old_state=fixture(size_t(frames)*h+guards,5);
  for(auto* s:{&state,&old_state})std::fill_n(s->data<float>()+size_t(frames)*h,guards,canary);
  auto out=test_value(kernel_buffer(ctx,(h+guards)*sizeof(float)));
  auto expected=test_value(kernel_buffer(ctx,(h+guards)*sizeof(float)));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  const ModelMoeEpilogue epilogue{&conv,&state,&residual,taps,frames};
  auto production=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(production,input,out,scratch,&step,nullptr,&epilogue,true));
  test_ok(production.prepare());
  const auto& graph=*test_value(production.recorded_graph());
  test_require(graph.dispatches.size()==2 && graph.dispatches[0].shader=="inkling_moe_gate_decode" &&
      graph.dispatches[0].subgroup==8 && graph.dispatches[1].subgroup==8 &&
      graph.dispatches[1].shader=="inkling_moe_down_decode" &&
      graph.dispatches[1].grid==std::array{h/8,1u,1u},
      "production packed M1 must use the SIMD8 gate and local Down reduction");
  auto packed_gate=test_value(kernel_buffer(ctx,gate.size())),packed_down=test_value(kernel_buffer(ctx,down.size()));
  const auto pack=q8?pack_xmx_q8:pack_xmx_nvfp4;
  pack(gate,packed_gate.data<uint8_t>(),k,h/64,experts,true);
  pack(down,packed_down.data<uint8_t>(),h,k/64,experts,false);
  auto handoff=test_value(kernel_buffer(ctx,size_t(top)*k*sizeof(float)));
  auto scale=test_value(kernel_upload<float>(ctx,scales));
  auto params=test_value(kernel_upload<float>(ctx,std::array{spec.beta,spec.linear_beta,spec.route_scale}));
  auto reference=test_value(KernelBatch::create(ctx));
  const uint32_t format=INKLING_MOE_PACKED|(q8?uint32_t(INKLING_MOE_Q8_FORMAT):0u);
  test_ok(reference.add("reference Gate/Up","inkling_moe_gate",{1,h,k,experts,format},{k/8,top,1},
      {{0,input},{1,packed_gate},{2,packed_gate},{3,packed_gate},{4,packed_gate},{6,handoff,true},
       {8,params},{9,*routing.routes},{10,scale},{11,step}}));
  test_ok(reference.add("reference Down owner","inkling_moe_down_output",
      {1,h,k,taps|(frames<<INKLING_DOWN_EPILOGUE_SHIFT),format},{h/8,1,1},
      {{1,packed_down},{2,packed_down},{3,packed_down},{4,packed_down},{5,expected,true},{6,handoff},
       {9,*routing.routes},{10,step},{11,scale},{12,old_state,true},{13,residual},{14,conv}}));
  for(uint32_t replay=0;replay<6;++replay) {
    const std::array positions{0u,31u,frames-1,frames+1,frames+2,frames+1};
    step.data<uint32_t>()[0]=positions[replay];
    for(uint32_t j=0;j<h;++j)input.data<float>()[j]=float(int((j*19+replay*23)%61)-30)*0.0125f;
    for(auto* o:{&out,&expected})std::fill_n(o->data<float>(),h+guards,canary);
    test_ok(reference.run());test_ok(production.run());
    test_require(same_values(out.mapped(),expected.mapped(),out.size()) &&
        same_values(state.mapped(),old_state.mapped(),state.size()),
        "production expert-parallel Down changed output, ring, replay or guard bits");
  }
  // The standalone projection publishes the same ordered sum saved by the
  // stateful epilogue at this position. Reduced draft routing uses its own grid.
  auto bare=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(bare,input,out,scratch,nullptr,nullptr,nullptr,true));
  test_ok(bare.prepare());
  test_require(test_value(bare.recorded_graph())->dispatches.back().shader=="inkling_moe_down_decode",
      "standalone top-eight Down did not use the local reduction");
  test_ok(bare.run());
  const auto last_frame=step.data<uint32_t>()[0]%frames;
  test_require(same_values(out.mapped(),old_state.data<float>()+size_t(last_frame)*h,h*sizeof(float)),
      "standalone Down changed the routed sum");

  auto draft_spec=spec;
  draft_spec.top=2;
  auto draft_scratch=test_value(ModelMoeScratch::create(ctx,draft_spec));
  auto draft=test_value(KernelBatch::create(ctx));
  test_ok(weights.record(draft,input,out,draft_scratch,&step,nullptr,&epilogue));
  test_ok(draft.prepare());
  const auto* draft_graph=test_value(draft.recorded_graph());
  test_require(std::ranges::any_of(draft_graph->dispatches,[q8](const auto& d) {
        return q8 ? d.shader=="inkling_moe_down_output_virtual16" :
                    d.shader=="inkling_moe_down" && d.grid[1]==2;
      }),"top-two draft Down lost its original projection");
  step.data<uint32_t>()[1]=0;
  const std::vector<uint32_t> saved(state.data<uint32_t>(),state.data<uint32_t>()+state.size()/4);
  std::fill_n(out.data<float>(),h+guards,canary);test_ok(production.run());
  for(uint32_t j=0;j<h+guards;++j)test_require(out.data<float>()[j]==canary,"inactive production Down wrote output");
  test_require(!std::memcmp(state.mapped(),saved.data(),state.size()),"inactive production Down changed history");
}
float weight(std::span<const uint8_t> raw, size_t row, uint32_t k, uint32_t c) {
  const auto* b=raw.data()+(row*(k/64)+c/64)*36;
  const uint32_t within=c%64, group=within/16, scale=b[group];
  if (scale==127) return 0.f;
  const uint32_t e=scale>>3, m=scale&7;
  const double s=e?std::ldexp(1.+double(m)/8,int(e)-7):std::ldexp(double(m),-9);
  const uint8_t q=b[4+group*8+within%8];
  const uint32_t nibble=within%16<8?q&15:q>>4;
  const std::array<double,8> lut{0,.5,1,1.5,2,3,4,6};
  return float(s*lut[nibble&7]*(nibble&8?-1.:1.));
}
uint32_t check(VkDeviceContext& ctx, uint32_t h, uint32_t k, uint32_t top,
               bool q8, bool packed, bool sharded, bool epilogue) {
  constexpr uint32_t experts=8, taps=4, frames=11, guards=16;
  const size_t row_bytes=k/64*(q8?68:36);
  std::vector<uint8_t> raw(experts*h*row_bytes), uploaded(raw.size());
  for (size_t b=0;b<raw.size()/(q8?34:36);++b) {
    auto* p=raw.data()+b*(q8?34:36);
    if (q8) {
      const uint16_t scale=uint16_t(0x1800+b%13);
      std::memcpy(p,&scale,2);
      for (uint32_t i=0;i<32;++i) p[2+i]=uint8_t(int8_t(int((b*3+i*7)%23)-11));
    } else {
      for (uint32_t g=0;g<4;++g) p[g]=uint8_t(24+(b+g)%9);
      for (uint32_t i=0;i<32;++i) p[4+i]=uint8_t(b*31+i*17);
    }
  }
  if (q8 && packed) pack_xmx_q8(raw,uploaded.data(),h,k/64,experts,false);
  else if (q8) for (size_t b=0;b<raw.size();b+=68) {
    std::memcpy(uploaded.data()+b,raw.data()+b,2);
    std::memcpy(uploaded.data()+b+2,raw.data()+b+34,2);
    std::memcpy(uploaded.data()+b+4,raw.data()+b+2,32);
    std::memcpy(uploaded.data()+b+36,raw.data()+b+36,32);
  } else if (packed) pack_xmx_nvfp4(raw,uploaded.data(),h,k/64,experts,false);
  else uploaded=raw;
  std::array<Buffer,4> weights;
  const uint32_t shard_experts=sharded?2:experts;
  for (uint32_t b=0;b<experts/shard_experts;++b)
    weights[b]=test_value(kernel_upload<uint8_t>(ctx,std::span(uploaded).subspan(size_t(b)*shard_experts*h*row_bytes,
                                                           size_t(shard_experts)*h*row_bytes)));
  std::vector<ModelMoeRoute> routes(top);
  std::vector<float> x(size_t(top)*k), scale(experts), residual(h), conv(h*taps), initial(frames*h+guards,canary);
  for (uint32_t e=0;e<experts;++e) scale[e]=float(int(e)-3)*.125f;
  for (uint32_t s=0;s<top;++s) routes[s]={uint32_t((s*3+7)%experts),float(s+1)/float(top*top)};
  for (size_t i=0;i<x.size();++i) x[i]=float(int((i*19+i/k*3)%53)-26)/61.f;
  for (uint32_t c=0;c<h;++c) {
    residual[c]=float(int(c%19)-9)/31.f;
    for (uint32_t t=0;t<taps;++t) conv[c*taps+t]=float(int((c+t*7)%23)-11)/127.f;
  }
  for (size_t i=0;i<size_t(frames)*h;++i) initial[i]=float(int((i*13)%47)-23)/97.f;
  auto rb=test_value(kernel_upload<ModelMoeRoute>(ctx,routes)), xb=test_value(kernel_upload<float>(ctx,x)), sb=test_value(kernel_upload<float>(ctx,scale));
  auto res=test_value(kernel_upload<float>(ctx,residual)), cb=test_value(kernel_upload<float>(ctx,conv));
  auto state=test_value(kernel_upload<float>(ctx,initial)), old_state=test_value(kernel_upload<float>(ctx,initial));
  auto out=test_value(kernel_buffer(ctx,(h+guards)*4)), expected=test_value(kernel_buffer(ctx,(h+guards)*4));
  auto partials=test_value(kernel_buffer(ctx,size_t(top)*h*4));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  const uint32_t format=(q8?uint32_t(INKLING_MOE_Q8_FORMAT):0u)|
      (packed?uint32_t(INKLING_MOE_PACKED):0u)|(sharded?shard_experts:0u);
  const auto binding=[&](uint32_t i)->const Buffer& { return weights[i].handle()?weights[i]:weights[0]; };
  auto old = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  test_ok(old.add("old down","inkling_moe_down",{1,h,k,experts,format},{h/8,top,1},
      {{1,binding(0)},{2,binding(1)},{3,binding(2)},{4,binding(3)},
       {5,partials,true},{6,xb},{9,rb},{10,step},{11,sb}}));
  if (epilogue) test_ok(old.add("old reduce tail","fused_moe_output",{1,h,taps,frames,0},{(h+127)/128,1,1},
      {{1,cb},{4,old_state,true},{5,partials},{6,res},{7,expected,true},{10,step}}));
  else test_ok(old.add("old reduce","inkling_moe_reduce",{1,h,k,experts,0},{(h+127)/128,1,1},
      {{5,partials},{7,expected,true},{10,step}}));
  const uint32_t shape=epilogue?taps|(frames<<INKLING_DOWN_EPILOGUE_SHIFT):1u;
  test_ok(candidate.add("fused down output","inkling_moe_down_output",{1,h,k,shape,format},{h/8+1,1,1},
      {{1,binding(0)},{2,binding(1)},{3,binding(2)},{4,binding(3)},
       {5,out,true},{6,xb},{9,rb},{10,step},{11,sb},{12,state,true},{13,res},{14,cb}}));
  std::optional<KernelBatch> virtual_batch;
  Buffer virtual_state,virtual_out;
  if (q8 && packed) {
    virtual_state=test_value(kernel_upload<float>(ctx,initial));
    virtual_out=test_value(kernel_buffer(ctx,(h+guards)*4));
    virtual_batch.emplace(test_value(KernelBatch::create(ctx)));
    test_ok(virtual_batch->add("virtual SIMD16 down","inkling_moe_down_output_virtual16",
        {1,h,k,shape,format},{h/8+1,1,1},
        {{1,binding(0)},{2,binding(1)},{3,binding(2)},{4,binding(3)},
         {5,virtual_out,true},{6,xb},{9,rb},{10,step},{11,sb},{12,virtual_state,true},{13,res},{14,cb}}));
  }
  const auto& d=candidate.measurements().front().diagnostics;
  if (d.registers>64 || d.spills || d.fills || d.slm_bytes>32768)
    test_require(false, "fused down output exceeded register/spill/SLM gate");
  std::vector<float> decoded(k), cpu(h);
  for (uint32_t s=0;s<top;++s) for (uint32_t c=0;c<h;++c) {
    const size_t row=size_t(routes[s].expert)*h+c;
    if (q8) test_ok(q8_decode_row(std::span(raw).subspan(row*row_bytes,row_bytes),decoded));
    double sum=0;
    for (uint32_t j=0;j<k;++j) sum+=double(x[size_t(s)*k+j])*(q8?decoded[j]:weight(raw,row,k,j));
    cpu[c]+=float((float(sum)*scale[routes[s].expert])*routes[s].weight);
  }
  for (uint32_t past : {0u,1u,10u,11u,25u,12u}) {
    step.data<uint32_t>()[0]=past;
    std::fill_n(out.data<float>(),h+guards,canary);
    std::fill_n(expected.data<float>(),h+guards,canary);
    const std::vector<float> prior(state.data<float>(),state.data<float>()+frames*h);
    test_ok(old.run()); test_ok(candidate.run());
    if (virtual_batch) {
      std::fill_n(virtual_out.data<float>(),h+guards,canary);
      test_ok(virtual_batch->run());
      test_require(same_values(virtual_out.mapped(),expected.mapped(),expected.size()) &&
                   same_values(virtual_state.mapped(),old_state.mapped(),old_state.size()),
                   "physical SIMD8 changed virtual SIMD16 Down output/ring bits");
    }
    if (!same_values(out.mapped(),expected.mapped(),out.size()) ||
        !same_values(state.mapped(),old_state.mapped(),state.size()))
      test_require(false, "Down owner changed old output/state bits H="+std::to_string(h)+
          " K="+std::to_string(k)+" packed="+std::to_string(packed)+" q8="+std::to_string(q8));
    std::vector<float> reference=cpu;
    if (epilogue) for (uint32_t c=0;c<h;++c) {
      double sum=0;
      for (uint32_t t=0;t<taps;++t) {
        const uint32_t lag=taps-1-t;
        const double v=lag==0?cpu[c]:lag>past?0:prior[((past-lag)%frames)*h+c];
        sum+=v*conv[c*taps+t];
      }
      reference[c]=float((cpu[c]+sum)/std::sqrt(double(taps+1))+residual[c]);
    }
    test_ok(require_kernel_accuracy("fused down independent CPU",test_value(kernel_max_error({out.data<float>(),h},reference)),2e-5f));
    for (uint32_t i=h;i<h+guards;++i)
      if (out.data<float>()[i]!=canary) test_require(false, "Down owner wrote output tail");
  }
  if (epilogue) {
    step.data<uint32_t>()[1]=0;
    std::fill_n(out.data<float>(),h+guards,canary);
    const std::vector<float> prior(state.data<float>(),state.data<float>()+frames*h+guards);
    test_ok(candidate.run());
    for (uint32_t c=0;c<h+guards;++c)
      if (out.data<float>()[c]!=canary) test_require(false, "Empty Down epilogue wrote output");
    if (std::memcmp(state.mapped(),prior.data(),state.size()))
      test_require(false, "Empty Down epilogue changed history");
    if (virtual_batch) {
      std::fill_n(virtual_out.data<float>(),h+guards,canary);
      const std::vector<uint32_t> before(virtual_state.data<uint32_t>(),
          virtual_state.data<uint32_t>()+virtual_state.size()/4);
      test_ok(virtual_batch->run());
      test_require(!std::memcmp(virtual_out.mapped(),out.mapped(),out.size()) &&
                   !std::memcmp(virtual_state.mapped(),before.data(),virtual_state.size()),
                   "empty virtual SIMD16 Down changed output/history");
    }
  }
  return d.registers;
}
}
bool run_fused_moe_down_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  for(uint32_t frames:{11u,259u})check_production_decode(ctx,frames);
  check_production_decode(ctx,11,true);
  uint32_t registers=0;
  for (bool epi : {false,true}) for (uint32_t top : {1u,3u,8u})
    for (uint32_t mode=0;mode<6;++mode)
      registers=std::max(registers,check(ctx,192,192,top,mode==1||mode==3,mode>=4,
                                       mode==2||mode==3||mode==5,epi));
  for (uint32_t k : {3584u,3648u})
    registers=std::max(registers,check(ctx,64,k,3,false,true,false,true));
  for (bool epilogue : {false,true}) for (bool sharded : {false,true})
    registers=std::max(registers,check(ctx,192,192,3,true,true,sharded,epilogue));
  registers=std::max(registers,check(ctx,2304,1152,8,false,true,false,true));
  std::cout<<"PASS fused Down owner: exact old bits/state, independent CPU, raw/packed/sharded NVFP4/Q8, ring rewind; max GRFs="<<registers<<'\n';
  return true;
}
}
