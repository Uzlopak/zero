#include "model_gpu.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <string>

namespace {
using namespace zero;
constexpr float canary=-713.25f;

void check(VkDeviceContext& ctx,uint32_t m,uint32_t k,uint32_t n,bool deferred=false) {
  std::vector<uint8_t> raw(size_t(k)*n/32*34);
  std::vector<float> decoded(size_t(k)*n),x(size_t(m)*k);
  for (size_t b=0;b<raw.size()/34;++b) {
    const auto scale=_Float16(0.0031f+float(b%7)*0.0007f);
    const auto bits=std::bit_cast<uint16_t>(scale);
    raw[b*34]=uint8_t(bits); raw[b*34+1]=uint8_t(bits>>8);
    for (uint32_t i=0;i<32;++i) {
      const auto q=int8_t(int((b*37+i*11)%255)-127);
      raw[b*34+2+i]=uint8_t(q); decoded[b*32+i]=float(q)*float(scale);
    }
  }
  const auto packed=test_value(pack_q8_rows(raw));
  auto payload=test_value(kernel_upload<uint32_t>(ctx,packed.payload));
  auto scales=test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  auto input=test_value(kernel_buffer(ctx,x.size()*4));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{9u,m,0u,0u}));
  auto batch=test_value(KernelBatch::create(ctx)),legacy=test_value(KernelBatch::create(ctx));
  ModelConfig cfg{}; cfg.hidden=k; cfg.epsilon=1e-5f;
  auto gpu=test_value(ModelGpu::create(ctx,batch,cfg,step,m,false,deferred));
  const ModelMatrix weights{&payload,&scales,k,n,GgufType::Q8_0};
  const auto* output=test_value(gpu.dense("attention_project",input,weights));
  const bool xmx=m>=64 && ctx.xmx_bfloat16_supported() && ctx.xmx_anv_accumulator_layout();
  test_require(batch.measurements().size()==(xmx?3u:1u),"dense prefill needs pack, XMX and exact FP32 fallback");
  if (deferred) {
    const std::array keep{output};
    test_value(batch.alias_transient(gpu.transient(keep)));
    test_ok(gpu.materialize());
  }
  test_ok(batch.prepare());
  const auto& graph=*test_value(batch.recorded_graph());
  if (xmx) {
    const auto& d=graph.dispatches[1];
    test_require(d.shader=="dense_prefill_xmx" && d.subgroup==8 &&
        d.workgroup==std::array{64u,1u,1u} && d.grid==std::array{(m+15u)/16u,(n+63u)/64u,1u},
        "dense prefill did not select SIMD8 cooperative tiles");
    test_require(d.registers && d.registers<=64 && d.spills==0 && d.fills==0 && d.slm_bytes==0,
        "dense XMX exceeded register/spill/SLM gates");
    test_require(graph.dispatches.back().shader=="dense_prefill_fallback" &&
        graph.dispatches.back().subgroup==16 &&
        graph.dispatches.back().workgroup==std::array{128u,1u,1u} &&
        graph.dispatches.back().grid==std::array{(n+7u)/8u,1u,1u},
        "nonrepresentable input fallback lost logical subgroup16 mapping");
  } else if (m==1) {
    const auto& d=graph.dispatches.front();
    test_require(d.shader=="dense_proj" && d.subgroup==16 &&
        d.workgroup==std::array{128u,1u,1u} && d.grid==std::array{(n+7)/8,1u,1u},
        "dense decode selected the wrong shape or workgroup");
    test_require(d.registers && d.registers<=41u && d.spills==0 && d.fills==0 && d.slm_bytes==0,
        "dense decode exceeded its register/spill/SLM budget: K="+std::to_string(k)+
        " N="+std::to_string(n)+" GRF="+std::to_string(d.registers));
  } else {
    const auto& d=graph.dispatches.front();
    test_require(d.shader=="dense_prefill" && d.subgroup==16 &&
        d.workgroup==std::array{128u,1u,1u},"scalar dense prefill lost logical subgroup16 mapping");
    test_require(d.registers && d.registers<=64 && d.spills==0 && d.fills==0,
        "scalar dense prefill exceeded register/spill gates");
  }
  auto reference=test_value(kernel_buffer(ctx,size_t(m)*n*4));
  // Four-token scalar arithmetic is the differential reference for wide
  // graphs. Decode/verification retain their existing production dispatches.
  const char* old_shader=m>=64?"dense_prefill_simd":m>1?"dense_prefill":"dense_proj";
  const uint32_t tile=m>=64?4:m>1?2:1;
  test_ok(legacy.add("reference",old_shader,{m,k,n,1,8},{(n+7)/8,(m+tile-1)/tile,1},
      {{0,input},{1,payload},{2,scales},{3,reference,true},{10,step}}));
  const std::array active{m,m-1,1u,0u,std::min(m,17u),std::min(m,7u)};
  for (uint32_t replay=0;replay<active.size();++replay) {
    const uint32_t count=active[replay]; step.data<uint32_t>()[1]=count;
    for (size_t i=0;i<x.size();++i)
      x[i]=float(int((i*11+replay*17)%47)-23)*0.0137f*(1.f+float(i%5)*0.017f);
    if (m==1 && replay==4) std::ranges::fill(x,0.f);
    // Tiny subnormals force the exact FP32 fallback; combine one with a
    // value outside FP16 range to cover the full FP32 source without rounding.
    if (replay%2) {
      x[k-1]=std::ldexp(1.f,-140);
      if (m>1) {x[k]=std::ldexp(1.f,-140);x[2*k-1]=70000.f;}
      // A flagged row in the last token tile as well as in the first.
      if (count>2) x[size_t(count)*k-1]=std::ldexp(1.f,-140);
    }
    std::ranges::copy(x,input.data<float>());
    std::fill_n(output->data<float>(),size_t(m)*n,canary);
    test_ok(legacy.run()); test_ok(batch.run());
    // M1 dense writes its full specialization; active counts mask prefill rows.
    for (uint32_t t=0;t<(m==1?m:count);++t) for (uint32_t r=0;r<n;++r) {
      double expected=0;
      for (uint32_t c=0;c<k;++c) expected+=double(x[size_t(t)*k+c])*decoded[size_t(r)*k+c];
      const float actual=output->data<float>()[size_t(t)*n+r];
      test_require(std::isfinite(actual) && std::abs(double(actual)-expected)<=2e-5+2e-5*std::abs(expected),
          "dense prefill independent FP64 oracle mismatch");
      if (m==1 || (replay%2 && (t<2 || t+1==count))) test_require(std::memcmp(&actual,reference.data<float>()+size_t(t)*n+r,4)==0,
          "nonrepresentable dense input changed the SIMD8 arithmetic");
      else test_require(std::abs(actual-reference.data<float>()[size_t(t)*n+r])<=2e-5,
          "dense XMX differs from the original projection");
    }
    if (m>1) for (size_t i=size_t(count)*n;i<size_t(m)*n;++i)
      test_require(output->data<float>()[i]==canary,"dense inactive output guard changed");
  }
}
}

int main() {
  auto ctx=test_value(VkDeviceContext::create());
  test_require(ctx.xmx_bfloat16_supported() && ctx.xmx_anv_accumulator_layout(),"dense test needs target BF16 XMX layout");
  // Odd K32 block counts and row counts exercise packed scale parity, partial
  // output tiles, changed-input replay and every supported graph capacity.
  for (uint32_t m:{1u,4u,8u,64u,128u,256u,512u,768u,1024u}) check(ctx,m,160,67,m==256);
  // Decode widths cover panel-loop tails, odd packed-scale row parity, and
  // production attention output rows with changed and zero activations.
  check(ctx,1,3072,2304);
  check(ctx,1,3072,2305);
  check(ctx,4,3072,2304);
  check(ctx,1,3104,65);
  check(ctx,1,2304,33);
  for (uint32_t n:{1u,7u,8u,63u,64u,65u}) check(ctx,64,32,n);
  check(ctx,64,2304,65);
  // Production widths are resource probes, outside any timing loop.
  for (uint32_t m:{64u,128u,256u,512u,768u,1024u}) {
    auto pipeline=test_value(ComputePipeline::create(ctx,"build/dense_prefill_xmx.spv",{m,3072,2304,1,8,true,16}));
    const auto d=test_value(pipeline.diagnostics(false));
    test_require(d.subgroup_size==8 && d.registers && d.registers<=64 && !d.spills && !d.fills && !d.slm_bytes,
        "production dense XMX specialization exceeds resources");
    std::cout<<"M="<<m<<" K=3072 N=2304 SIMD="<<d.subgroup_size<<" GRF="<<d.registers
        <<" spills="<<d.spills<<" fills="<<d.fills<<" SLM="<<d.slm_bytes<<'\n';
  }
  std::cout<<"PASS dense prefill CPU/legacy, tails, fallback, replay and resource gates\n";
}
