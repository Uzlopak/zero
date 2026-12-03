#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <numeric>

namespace zero {
namespace {
using Values=std::vector<float>;
Values values(size_t n,uint32_t seed) {
  Values v(n);
  for (size_t i=0;i<n;++i) v[i]=float(int((i*17+seed*11)%53)-26)/127.f;
  return v;
}
void exact(const Buffer& a,const Buffer& b,const char* message) {
  if (a.size()!=b.size() || std::memcmp(a.mapped(),b.mapped(),a.size())) {
    if (a.size()==b.size()) for (size_t i=0;i<a.size()/4;++i)
      if (a.data<uint32_t>()[i]!=b.data<uint32_t>()[i]) {
        std::cerr<<message<<" index="<<i<<" actual="<<a.data<float>()[i]
                 <<" expected="<<b.data<float>()[i]<<" actual_bits="<<std::hex<<a.data<uint32_t>()[i]
                 <<" expected_bits="<<b.data<uint32_t>()[i]<<std::dec<<'\n';
        break;
      }
    test_require(false, message);
  }
}
uint32_t check(VkDeviceContext& ctx,ModelConfig cfg,uint32_t h,uint32_t sources,
               uint32_t experts,bool add,bool ties) {
  cfg.hidden=h;
  constexpr uint32_t taps=4,frames=11,top=8,guards=16;
  const auto input_values=values(h,1), projected_values=values(h,2), tap_values=values(h*taps,3);
  auto query_values=values(h,4), norm_values=values(h,5);
  for (auto& v:norm_values) v+=1.f;
  auto input=test_value(kernel_upload<float>(ctx,input_values)), projected=test_value(kernel_upload<float>(ctx,projected_values));
  auto weights=test_value(kernel_upload<float>(ctx,tap_values)), query=test_value(kernel_upload<float>(ctx,query_values));
  auto norm=test_value(kernel_upload<float>(ctx,norm_values));
  std::vector<Buffer> banks;
  std::vector<const Buffer*> earlier;
  for (uint32_t s=0;s+1<sources;++s) banks.push_back(test_value(kernel_upload<float>(ctx,values(h,s+7))));
  for (const auto& b:banks) earlier.push_back(&b);
  auto initial=values(size_t(frames)*h+guards,9);
  auto state=test_value(kernel_upload<float>(ctx,initial)), old_state=test_value(kernel_upload<float>(ctx,initial));
  Values router_values(size_t(experts)*h), bias_values(experts);
  for (uint32_t e=0;e<experts;++e) {
    // A large stable bias gap prevents the CPU's different reduction tree
    // from changing the selected boundary. The tie fixture checks lower IDs.
    if (!ties) { router_values[size_t(e)*h]=float(e+1)/1024.f; bias_values[e]=float(e)/32.f; }
  }
  auto router=test_value(kernel_upload<float>(ctx,router_values)), bias=test_value(kernel_upload<float>(ctx,bias_values));
  auto params=test_value(kernel_upload<float>(ctx,std::array{1.f,1.f,1.7f}));
  auto logits=test_value(kernel_buffer(ctx,experts*4)), old_logits=test_value(kernel_buffer(ctx,experts*4));
  auto routes=test_value(kernel_buffer(ctx,top*sizeof(ModelMoeRoute))), old_routes=test_value(kernel_buffer(ctx,top*sizeof(ModelMoeRoute)));
  auto error=test_value(kernel_upload<uint32_t>(ctx,std::array{0u})), old_error=test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));
  const ModelMatrix tw{&weights,&weights,taps,h,GgufType::F32};
  const ModelMatrix qw{&query,&query,h,1,GgufType::F32}, nw{&norm,&norm,h,1,GgufType::F32};
  const ModelMoeSpec spec{h,64,experts,top,1.f,1.f,1.7f};
  ModelMoeRouting routing{spec,&router,&bias,&params,&logits,&routes,&error};
  Buffer compact_router;
  if (h==2304) {
    std::vector<uint16_t> halves;
    for (float v : router_values) halves.push_back(uint16_t(std::bit_cast<uint32_t>(v)>>16));
    compact_router=test_value(kernel_upload<uint16_t>(ctx,halves));
    routing.router=&compact_router;
    routing.router_bf16=true;
  }
  auto old = test_value(KernelBatch::create(ctx)), fused = test_value(KernelBatch::create(ctx));
  auto baseline = test_value(ModelGpu::create(ctx,old,cfg,step,1)), candidate = test_value(ModelGpu::create(ctx,fused,cfg,step,1));
  if (h==64 && sources==1 && !add) {
    Buffer missing;
    auto tiny=test_value(kernel_buffer(ctx,4));
    const auto reject=[&](ModelMoeRouting invalid,std::span<const Buffer* const> inputs) {
      const auto result = candidate.attention_boundary(inputs,input,projected,tw,state,qw,&nw,add,&invalid);
      test_require(!result && result.error().code == ErrorCode::invalid_argument,
                   "Invalid boundary routing ABI was accepted");
      test_require(fused.measurements().empty(), "Invalid boundary routing recorded work");
    };
    auto invalid=routing; invalid.spec.hidden++; reject(invalid,earlier);
    invalid=routing; invalid.spec.top=0; reject(invalid,earlier);
    invalid=routing; invalid.spec.top=experts+1; reject(invalid,earlier);
    for (const auto* bad:std::array<const Buffer*,3>{nullptr,&missing,&tiny}) {
      invalid=routing; invalid.router=bad; reject(invalid,earlier);
      invalid=routing; invalid.bias=bad; reject(invalid,earlier);
      invalid=routing; invalid.params=bad; reject(invalid,earlier);
      invalid=routing; invalid.logits=bad; reject(invalid,earlier);
      invalid=routing; invalid.routes=bad; reject(invalid,earlier);
      const std::array<const Buffer*,1> bad_source{bad}; reject(routing,bad_source);
    }
    invalid=routing; invalid.error=&missing; reject(invalid,earlier);
  }
  const auto expected=test_value(baseline.attention_boundary(earlier,input,projected,tw,old_state,qw,&nw,add));
  test_ok(old.add("old routing","fused_moe_route",{1,h,64,experts,1},{1,1,1},
      {{0,*expected[1]},{1,bias},{2,router},{3,old_error,true},{7,old_logits,true},
       {8,params},{9,old_routes,true},{10,step}}));
  const auto actual=test_value(candidate.attention_boundary(earlier,input,projected,tw,state,qw,&nw,add,&routing));
  if (fused.measurements().size()!=1) test_require(false, "Boundary routing must record one dispatch");
  const auto& d=fused.measurements().front().diagnostics;
  if (!d.register_spill_stats || d.registers>56 || d.spills || d.fills || d.slm_bytes>32768)
    test_require(false, "Boundary routing exceeded56 GRFs/zero-spill/32KiB gate");
  for (uint32_t past : {0u,1u,10u,11u,25u,12u}) {
    step.data<uint32_t>()[0]=past;
    const Values prior(state.data<float>(),state.data<float>()+frames*h);
    test_ok(old.run()); test_ok(fused.run());
    exact(*actual[0],*expected[0],"Boundary router changed residual bits");
     { exact(*actual[1],*expected[1],"Boundary router changed normalized mix bits"); }
    exact(state,old_state,"Boundary router changed state or guards");
    exact(logits,old_logits,"Boundary router changed logit bits");
    exact(routes,old_routes,"Boundary router changed route IDs/weight bits");
    exact(error,old_error,"Boundary router changed error flag");
    // Independent FP64 boundary/softmax/RMS reference, with no GPU tree or
    // packed producer representation shared with the implementation.
    std::vector<Values> src;
    for (const auto& b:banks) src.emplace_back(b.data<float>(),b.data<float>()+h);
    Values current(h);
    for (uint32_t c=0;c<h;++c) {
      double sum=0;
      for (uint32_t t=0;t<taps;++t) {
        const uint32_t lag=taps-1-t;
        const double v=lag==0?projected_values[c]:lag>past?0:prior[((past-lag)%frames)*h+c];
        sum+=v*tap_values[c*taps+t];
      }
      current[c]=float((projected_values[c]+sum)/std::sqrt(double(taps+1))+(add?input_values[c]:0));
    }
    src.push_back(current);
    std::vector<double> score(sources), inv(sources), probability(sources), mixed(h);
    for (uint32_t s=0;s<sources;++s) {
      double sq=0;
      for (float v:src[s]) sq+=double(v)*v;
      inv[s]=1/std::sqrt(sq/h+1e-6);
      for (uint32_t c=0;c<h;++c) score[s]+=src[s][c]*inv[s]*query_values[c];
    }
    const double peak=*std::max_element(score.begin(),score.end());
    double total=0;
    for (uint32_t s=0;s<sources;++s) total+=(probability[s]=std::exp((score[s]-peak)/std::sqrt(double(h))));
    double squares=0;
    for (uint32_t c=0;c<h;++c) {
      for (uint32_t s=0;s<sources;++s) mixed[c]+=src[s][c]*inv[s]*probability[s]/total;
      squares+=mixed[c]*mixed[c];
    }
    const double out_inv=1/std::sqrt(squares/h+cfg.epsilon);
    Values normalized(h);
    for (uint32_t c=0;c<h;++c) normalized[c]=float(mixed[c]*norm_values[c]*out_inv);
    test_ok(require_kernel_accuracy("Boundary routing CPU residual",test_value(kernel_max_error({actual[0]->data<float>(),h},current)),3e-5f));
    test_ok(require_kernel_accuracy("Boundary routing CPU normalization",test_value(kernel_max_error({actual[1]->data<float>(),h},normalized)),3e-5f));
    std::vector<double> p(experts), scores(experts);
    std::vector<uint32_t> order(experts); std::iota(order.begin(),order.end(),0u);
    for (uint32_t e=0;e<experts;++e) {
      const double logit=double(normalized[0])*router_values[size_t(e)*h];
      p[e]=1/(1+std::exp(-logit)); scores[e]=p[e]+bias_values[e];
      if (std::abs(logits.data<float>()[e]-logit)>3e-5) test_require(false, "Boundary router CPU logit mismatch");
    }
    std::stable_sort(order.begin(),order.end(),[&](uint32_t a,uint32_t b){return scores[a]>scores[b];});
    double den=0; for (uint32_t s=0;s<top;++s) den+=p[order[s]];
    for (uint32_t s=0;s<top;++s) {
      const auto r=routes.data<ModelMoeRoute>()[s];
      if (r.expert!=order[s] || std::abs(r.weight-p[order[s]]/std::max(den,6.103515625e-5)*1.7f)>3e-6)
        test_require(false, "Boundary router CPU Top8 mismatch");
    }
  }
  step.data<uint32_t>()[1]=0;
  test_ok(old.run()); test_ok(fused.run()); // Boundary holds its state; M1 routing still reads the retained mix.
  exact(*actual[1],*expected[1],"Empty boundary router changed retained mix");
  exact(state,old_state,"Empty boundary router changed history");
  exact(routes,old_routes,"Empty boundary router changed retained-input routing");
  return d.registers;
}
}
bool run_boundary_route_tests() {
  const auto file=model_runner_test::open_fixture();
  const auto cfg = test_value(ModelConfig::create(file)); auto ctx = test_value(VkDeviceContext::create());
  uint32_t registers=0;
  for (uint32_t sources=1;sources<=5;++sources) for (bool add:{false,true})
    registers=std::max(registers,check(ctx,cfg,64,sources,17,add,false));
  for (bool ties:{false,true}) registers=std::max(registers,check(ctx,cfg,2304,5,128,true,ties));
  std::cout<<"PASS boundary routing exact old/CPU,128-expert Top8,ties,source counts,rings/rewind; max GRFs="<<registers<<'\n';
  return true;
}
}
