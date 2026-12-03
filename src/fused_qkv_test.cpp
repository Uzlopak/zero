#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "specialization_ids.hpp"
#include <cmath>
#include <bit>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
std::vector<float> signal(size_t n, float phase) {
  std::vector<float> x(n);
  for (size_t i = 0; i < n; ++i) x[i] = 2.1f * std::sin(float(i) * 0.17f + phase);
  return x;
}
void check(const Buffer& a, const Buffer& b, size_t n, bool exact = false) {
  for (size_t i = 0; i < n; ++i) {
    const float x = a.data<float>()[i], y = b.data<float>()[i];
    if (!std::isfinite(x) || !std::isfinite(y) ||
        (exact ? std::bit_cast<uint32_t>(x)!=std::bit_cast<uint32_t>(y) : std::abs(x-y) > 3e-6f))
      test_require(false, "fused QKV mismatch at " + std::to_string(i));
  }
}
// Scalar reference uses chronological history and double norm accumulation,
// independently of the shader's subgroup partition and reduction implementation.
std::vector<float> cpu_output(const ModelConfig& c, uint32_t kind, uint32_t count,
    uint32_t past, uint32_t frames, const Buffer& input, const Buffer& weights,
    const Buffer& history, const Buffer& projected, bool dynamic) {
  const auto a=c.attention[0];
  const uint32_t heads=(kind==1 || kind==2)?a.kv_heads:a.heads;
  const uint32_t dim=kind==3?c.relative:a.dim, width=heads*dim;
  std::vector<float> result(size_t(count)*width);
  auto sample=[&](int token, uint32_t channel) {
    if (token>=0) return input.data<float>()[uint32_t(token)*width+channel];
    if (uint32_t(-token)>past) return 0.0f;
    return history.data<float>()[((past-uint32_t(-token))%frames)*width+channel];
  };
  for (uint32_t t=0; t<count; ++t) for (uint32_t h=0; h<heads; ++h) {
    double norm=0;
    for (uint32_t i=0; i<dim; ++i) {
      const uint32_t channel=h*dim+i, index=t*width+channel;
      float value=input.data<float>()[index];
      if (kind==0 || kind==3) value*=weights.data<float>()[channel];
      else {
        float sum=0;
        for (uint32_t tap=0; tap<c.taps; ++tap)
          sum=std::fma(sample(int(t)+int(tap)-int(c.taps-1),channel),
                       weights.data<float>()[channel*c.taps+tap],sum);
        if (dynamic) for (uint32_t lag=0; lag<c.taps; ++lag)
          sum=std::fma(sample(int(t)-int(lag),channel),
                       projected.data<float>()[(t*heads+h)*c.taps+lag],sum);
        value=(value+sum)/std::sqrt(float(c.taps*(dynamic?2:1)+1));
      }
      result[index]=value;
      norm+=double(value)*value;
    }
    const float threshold=kind==3?c.rel_clip:c.qk_clip;
    const float tau=(kind==0 || kind==3) && dynamic?1.1f+0.01f*float(t):1.0f;
    const float scale=kind==2?1/std::sqrt(float(norm/dim)+c.epsilon):
        threshold*tau/std::max(float(std::sqrt(norm)),threshold);
    for (uint32_t i=0; i<dim; ++i) result[t*width+h*dim+i]*=scale;
  }
  return result;
}
void scenario(VkDeviceContext& ctx, uint32_t m, uint32_t active, bool dynamic, uint32_t dim,
              uint32_t decode_heads = 0, bool consume = false) {
  auto file = model_runner_test::open_fixture();
  auto c = test_value(ModelConfig::create(file));
  const uint32_t heads=decode_heads ? decode_heads : 6u;
  c.attention[0] = {heads,heads/3,dim,!dynamic};
  if (decode_heads) c.relative = 16;
  const auto a = c.attention[0];
  const uint32_t qw = a.heads*dim, kw = a.kv_heads*dim, rw = a.heads*c.relative;
  const uint32_t frames = c.taps-1 + INKLING_EXPERT_PREFILL_BATCH;
  std::vector<uint32_t> steps(INKLING_STEP_WORDS,0);
  steps[0] = frames+2; steps[1] = active;
  for (uint32_t t=0; t<m; ++t) steps[INKLING_STEP_TAU_WORD+t] = std::bit_cast<uint32_t>(1.1f+0.01f*float(t));
  auto step = test_value(kernel_upload<uint32_t>(ctx,steps));
  auto q = test_value(kernel_upload<float>(ctx,signal(m*qw,0.2f)));
  auto k = test_value(kernel_upload<float>(ctx,signal(m*kw,0.6f)));
  auto v = test_value(kernel_upload<float>(ctx,signal(m*kw,1.2f)));
  auto r = test_value(kernel_upload<float>(ctx,signal(m*rw,1.6f)));
  auto kt = test_value(kernel_upload<float>(ctx,signal(c.taps*kw,0.4f)));
  auto vt = test_value(kernel_upload<float>(ctx,signal(c.taps*kw,0.8f)));
  auto qc = test_value(kernel_upload<float>(ctx,signal(qw,1.0f)));
  auto rc = test_value(kernel_upload<float>(ctx,signal(rw,1.4f)));
  auto kd = test_value(kernel_upload<float>(ctx,signal(m*a.kv_heads*c.taps,1.8f)));
  auto vd = test_value(kernel_upload<float>(ctx,signal(m*a.kv_heads*c.taps,2.2f)));
  auto matrix = [](const Buffer& b, uint32_t input_width, uint32_t n) {
    return ModelMatrix{&b,nullptr,input_width,n,GgufType::F32};
  };
  const auto qm = matrix(qc,dim,a.heads), rm = matrix(rc,c.relative,a.heads);
  auto old_state = test_value(ModelState::create(ctx,c,0,128)), new_state = test_value(ModelState::create(ctx,c,0,128));
  for (uint32_t stream=0; stream<2; ++stream) {
    auto initial = signal(old_state.convolution[stream].size()/4,0.3f+float(stream));
    std::ranges::copy(initial,old_state.convolution[stream].data<float>());
    std::ranges::copy(initial,new_state.convolution[stream].data<float>());
  }
  auto old_batch = test_value(KernelBatch::create(ctx)), fused_batch = test_value(KernelBatch::create(ctx));
  auto old = test_value(ModelGpu::create(ctx,old_batch,c,step,m)), fused = test_value(ModelGpu::create(ctx,fused_batch,c,step,m));
  const auto& ck = (*test_value(old.convolve(k,kt,old_state.convolution[0],kw,dynamic?a.kv_heads:0,dynamic?&kd:nullptr)));
  const auto& cv = (*test_value(old.convolve(v,vt,old_state.convolution[1],kw,dynamic?a.kv_heads:0,dynamic?&vd:nullptr)));
  const std::array baseline{&(*test_value(old.clip(q,a.heads,dim,c.qk_clip,dynamic,&qm))),
    &(*test_value(old.clip(ck,a.kv_heads,dim,c.qk_clip,false,nullptr))),
    &(*test_value(old.norm(cv,a.kv_heads,dim,nullptr))), &(*test_value(old.clip(r,a.heads,c.relative,c.rel_clip,dynamic,&rm)))};
  const auto out = test_value(fused.qkv_post(q,k,v,r,matrix(kt,c.taps,kw),matrix(vt,c.taps,kw),
                                 qm,rm,new_state,0,dynamic?&kd:nullptr,dynamic?&vd:nullptr,consume));
  const std::array widths{qw,kw,kw,rw};
  test_ok(old_batch.prepare()); test_ok(fused_batch.prepare());
  test_require(!fused_batch.measurements().empty(), "Missing fused QKV measurement");
  const auto& stats=fused_batch.measurements()[0].diagnostics;
  const bool decode=decode_heads && ctx.xmx_anv_accumulator_layout() &&
      ctx.subgroup_support().max_workgroup_subgroups>=INKLING_GQA_HEAD_WIDTH/8 &&
      require_kernel_subgroup(ctx.subgroup_support(),8,true).has_value();
  const auto& dispatches=test_value(fused_batch.recorded_graph())->dispatches;
  test_require(dispatches.size()==1,"QKV post must use one dispatch");
  const auto& dispatch=dispatches.front();
  test_require(dispatch.shader==(decode?"fused_qkv_post_decode":"fused_qkv_post") &&
      dispatch.requested_subgroup==8 && dispatch.grid[1]==m,"unexpected QKV post dispatch or requested subgroup");
  const std::array<const Buffer*,4> inputs{&q,&k,&v,&r};
  for (uint32_t j=0; j<4; ++j) {
    const bool aliases=consume && (j==0 || j==3 || decode);
    test_require((out[j]==inputs[j])==aliases,"consumed QKV projection aliases the wrong output");
  }
  if (decode) {
    test_require(dispatch.grid[0]==heads+2*a.kv_heads+(heads+7)/8 && dispatch.specialization[4]==frames &&
        stats.workgroup_memory_stats && stats.slm_bytes<=64 && stats.registers<=32,
        "decode QKV head grid, ring modulus or resources changed");
  }
  if (!stats.register_spill_stats || stats.subgroup_size!=8u || stats.registers>64 ||
      !stats.registers || stats.spills || stats.fills)
    test_require(false, "fused QKV exceeded its SIMD or register budget");
  std::cout << "fused QKV M=" << m << " dim=" << dim << " dynamic=" << dynamic
            << " GRFs=" << stats.registers << " spills=" << stats.spills << " fills=" << stats.fills << '\n';
  // Run a wrapped batch, then rewind inside it, exercising speculative rollback.
  for (uint32_t pass=0; pass<(decode ? 6u : 4u); ++pass) {
    if (pass==1) step.data<uint32_t>()[0] += active;
    if (pass==2) {
      const uint32_t tentative_end=step.data<uint32_t>()[0]+active;
      step.data<uint32_t>()[0]=tentative_end-(active>1?active-1:1);
    }
    if (pass>=3) step.data<uint32_t>()[0] = pass-3;
    for (uint32_t j=0; j<4; ++j) {
      if (out[j]==inputs[j]) {
        auto values=signal(m*widths[j],float(pass)*0.1f+float(j));
        std::fill(values.begin()+active*widths[j],values.end(),-9876.5f);
        std::ranges::copy(values,inputs[j]->data<float>());
      } else std::fill_n(out[j]->data<float>(),m*widths[j],-9876.5f);
    }
    const std::array cpu{
      cpu_output(c,0,active,step.data<uint32_t>()[0],frames,q,qc,old_state.convolution[0],kd,dynamic),
      cpu_output(c,1,active,step.data<uint32_t>()[0],frames,k,kt,old_state.convolution[0],kd,dynamic),
      cpu_output(c,2,active,step.data<uint32_t>()[0],frames,v,vt,old_state.convolution[1],vd,dynamic),
      cpu_output(c,3,active,step.data<uint32_t>()[0],frames,r,rc,old_state.convolution[0],vd,dynamic)};
    test_ok(old_batch.run()); test_ok(fused_batch.run());
    for (uint32_t j=0; j<4; ++j) {
      check(*out[j],*baseline[j],active*widths[j],true);
      for (size_t i=active*widths[j]; i<m*widths[j]; ++i)
        if (out[j]->data<float>()[i] != -9876.5f) test_require(false, "inactive QKV output changed");
    }
    for (uint32_t j=0; j<2; ++j)
      check(new_state.convolution[j],old_state.convolution[j],old_state.convolution[j].size()/4,true);
    for (uint32_t j=0; j<4; ++j) for (size_t i=0; i<cpu[j].size(); ++i)
      if (std::abs(out[j]->data<float>()[i]-cpu[j][i])>3e-6f)
        test_require(false, "independent QKV reference mismatch");
  }
}
}
bool run_fused_qkv_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  for (bool dynamic : {false,true}) {
    scenario(ctx,1,1,dynamic,128,24);
    scenario(ctx,1,0,dynamic,128,24);
    scenario(ctx,1,1,dynamic,128,6);
    scenario(ctx,1,1,dynamic,128,24,true);
    scenario(ctx,1,0,dynamic,128,24,true);
    scenario(ctx,8,5,dynamic,128,0,true);
  }
  for (bool dynamic : {false,true}) for (uint32_t dim : {16u,128u,256u}) {
    scenario(ctx,1,1,dynamic,dim);
    scenario(ctx,4,3,dynamic,dim);
    scenario(ctx,8,5,dynamic,dim);
    scenario(ctx,64,53,dynamic,dim);
  }
  std::cout << "fused QKV: outputs, inactive tails, complete rings and rollback passed\n";
  return true;
}
}
