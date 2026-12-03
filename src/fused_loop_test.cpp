#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <iostream>

namespace zero {
namespace {
using Values = std::vector<float>;
Values fixture(size_t count, uint32_t salt, float scale = 1.0f) {
  Values v(count);
  for (size_t i = 0; i < count; ++i)
    v[i] = float(int((i * (salt + 3) + i / 17 + salt * 13) % 239) - 119) * scale / 127.0f;
  return v;
}

// Independent scalar FP64 reference: no GPU reductions, scratch, or mutable state.
Values reference(uint32_t m, uint32_t h, uint32_t r, uint32_t branch, float epsilon,
                 const Values& x, const Values& messages, const Values& down,
                 const Values& gain, const Values& forget, const Values& weight) {
  Values out(size_t(m) * h);
  for (uint32_t t = 0; t < m; ++t) {
    const size_t xi = size_t(t) * h, mi = (size_t(t) * 4 + branch) * h;
    double xs = 0, ms = 0;
    for (uint32_t i = 0; i < h; ++i) {
      xs += double(x[xi+i]) * x[xi+i];
      ms += double(messages[mi+i]) * messages[mi+i];
    }
    xs = 1 / std::sqrt(xs / h + 1e-6);
    ms = 1 / std::sqrt(ms / h + 1e-6);
    std::vector<double> rank(r), blend(h);
    for (uint32_t j = 0; j < r; ++j)
      for (uint32_t i = 0; i < h; ++i)
        rank[j] += double(down[(2*j)*h+i]) * x[xi+i] * xs +
                   double(down[(2*j+1)*h+i]) * messages[mi+i] * ms;
    double squares = 0;
    for (uint32_t i = 0; i < h; ++i) {
      double g = 0, f = 0;
      for (uint32_t j = 0; j < r; ++j) {
        g += rank[j] * gain[i*r+j];
        f += rank[j] * forget[i*r+j];
      }
      blend[i] = x[xi+i] - std::tanh(f) * x[xi+i] + std::tanh(g) * messages[mi+i];
      squares += blend[i] * blend[i];
    }
    const double inv = 1 / std::sqrt(squares / h + epsilon);
    for (uint32_t i = 0; i < h; ++i) out[xi+i] = float((blend[i] * weight[i]) * inv);
  }
  return out;
}

Buffer compact_down(VkDeviceContext& ctx, const Values& values) {
  std::vector<uint16_t> halves;
  for (const float v : values) halves.push_back(uint16_t(std::bit_cast<uint32_t>(v)>>16));
  return test_value(kernel_upload<uint16_t>(ctx,halves));
}

void check_prefill_dispatch(VkDeviceContext& ctx, const RecordedDispatch& gate, bool exact_shape, unsigned branches) {
  const auto& limits=ctx.properties().limits;
  const bool expected=exact_shape && ctx.xmx_anv_accumulator_layout() &&
      require_kernel_subgroup(ctx.subgroup_support(),8,true) && ctx.subgroup_support().max_workgroup_subgroups>=64 &&
      limits.maxComputeWorkGroupInvocations>=512 && limits.maxComputeWorkGroupSize[0]>=512 &&
      limits.maxComputeSharedMemorySize>=18560;
  test_require((gate.shader=="loop_gate_prefill")==expected,"unexpected tiled prefill gate selection");
  if (expected)
    test_require(gate.grid==std::array{128u,branches,1u} && gate.workgroup==std::array{512u,1u,1u} &&
        gate.requested_subgroup==8 && gate.subgroup==8 && gate.registers>0 && gate.registers<=48 &&
        gate.slm_bytes==18560 && gate.spills==0 && gate.fills==0,"tiled prefill gate geometry or resources");
}

void check_shape(VkDeviceContext& ctx, ModelConfig cfg, uint32_t m, uint32_t h, uint32_t r, bool compact=false) {
  cfg.hidden = h; cfg.rank = r; cfg.epsilon = 3e-5f;
  const auto x = fixture(size_t(m)*h,3), messages = fixture(size_t(m)*4*h,7);
  auto down = fixture(size_t(2)*h*r,11,0.016f);
  auto gain = fixture(size_t(h)*r,17,0.04f), forget = fixture(size_t(h)*r,23,0.05f);
  if (compact) for (auto* values : {&down,&gain,&forget})
    for (auto& v : *values) v=std::bit_cast<float>(std::bit_cast<uint32_t>(v)&0xffff0000u);
  auto weight = fixture(h,29);
  for (auto& v : weight) v += 0.75f;
  const auto xb = test_value(kernel_upload<float>(ctx,x)), mb = test_value(kernel_upload<float>(ctx,messages));
  const auto db = test_value(kernel_upload<float>(ctx,down)), gb = test_value(kernel_upload<float>(ctx,gain));
  const auto fb = test_value(kernel_upload<float>(ctx,forget)), wb = test_value(kernel_upload<float>(ctx,weight));
  const auto step = test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,4>{19,m}));
  const auto params = test_value(kernel_upload<float>(ctx,std::array{cfg.epsilon,0.0f,1.0f,0.0f}));
  const ModelMatrix dm{&db,nullptr,2*h,r,GgufType::F32}, gm{&gb,nullptr,r,h,GgufType::F32};
  const ModelMatrix fm{&fb,nullptr,r,h,GgufType::F32}, wm{&wb,nullptr,h,1,GgufType::F32};
  Buffer compact_weights;
  auto projection=dm;
  if (compact) {
    compact_weights=compact_down(ctx,down);
    projection={&compact_weights,nullptr,2*h,r,GgufType::BF16};
  }
  constexpr size_t guards = 16;
  constexpr float canary = -32768.0f;
  for (uint32_t branch = 0; branch < 4; ++branch) {
    const size_t count = size_t(m)*h;
    const auto rank = test_value(kernel_buffer(ctx,(size_t(m)*r+guards)*sizeof(float)));
    const auto blend = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    const auto old = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    const auto fused = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    auto baseline = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx)), production = test_value(KernelBatch::create(ctx));
    test_ok(baseline.add("reference down","loop_down",{m,h,r,branch+1,0},{r,m,1},
                 {{0,xb},{1,mb},{2,db},{3,rank,true}}));
    test_ok(baseline.add("reference blend","loop_gate",{m,h,r,branch+1,1},{(h+7)/8,m,1},
                 {{0,rank},{1,gb},{2,fb},{3,xb},{4,mb},{5,blend,true}}));
    test_ok(baseline.add("reference weighted RMS","block_ops",{m,h,1,1,0},{m,1,1},
                 {{0,blend},{1,wb},{2,params},{3,old,true}}));
    test_ok(candidate.add("fused blend RMS","fused_loop_norm",{m,h,r,branch+1,0},{m,1,1},
                  {{0,rank},{1,gb},{2,fb},{3,xb},{4,mb},{5,fused,true},{6,wb},{7,params}}));
    auto gpu = test_value(ModelGpu::create(ctx,production,cfg,step,m));
    const auto& result = (*test_value(gpu.control_norm(xb,mb,branch,projection,gm,fm,wm)));
    const bool packed=m==1 && compact && ctx.xmx_anv_accumulator_layout() && require_kernel_subgroup(ctx.subgroup_support(),8,true);
    if (production.measurements().size() != (packed?3u:2u))
      test_require(false, "unexpected single-branch loop dispatch count");
    test_ok(production.prepare());
    const auto& dispatches=test_value(production.recorded_graph())->dispatches;
    test_require((dispatches.back().shader=="loop_gate_decode")==packed,"unexpected single-branch compact gate selection");
    check_prefill_dispatch(ctx,dispatches.back(),m==256 && h==2304 && compact && r==64,1);
    const auto& launch=dispatches.front();
    const bool grouped=!compact && m==1 && r==64;
    const bool tiled=compact && m==256u && r%8u==0;
    test_require(launch.shader==(tiled?"loop_down_bf16_prefill":compact?"loop_down_bf16":grouped?"loop_down_grouped":"loop_down") &&
        launch.workgroup==std::array{tiled?32u:grouped?INKLING_LOOP_DECODE_LOCAL_SIZE:8u,1u,1u} &&
        launch.grid==std::array{tiled?r/8u:grouped?r/4u:r,tiled?m/2u:m,1u},
        "unexpected single-branch rank dispatch geometry");
    if (tiled) {
      const auto& d=production.measurements().front().diagnostics;
      test_require(d.workgroup_memory_stats && !d.slm_bytes && d.subgroup_size==8u &&
          d.register_spill_stats && d.registers>0 && d.registers<=54u && !d.spills && !d.fills,
          "tiled rank projection requires SIMD8, <=54 GRFs, zero SLM and zero spills/fills");
    }
    if (compact && branch==3) {
      auto plain=test_value(KernelBatch::create(ctx));
      auto plain_gpu=test_value(ModelGpu::create(ctx,plain,cfg,step,m));
      const auto* raw=test_value(plain_gpu.control(xb,mb,branch,projection,gm,fm));
      test_ok(baseline.run()); test_ok(plain.run());
      test_require(std::equal(raw->data<uint32_t>(),raw->data<uint32_t>()+count,blend.data<uint32_t>()),
          "compact loop control changed the unnormalized blend");
    }
    const auto cpu = reference(m,h,r,branch,cfg.epsilon,x,messages,down,gain,forget,weight);
    // Cursor rewind and partial active counts must not mask padded loop rows.
    // Ring storage is owned by the runner; this kernel must remain state independent.
    for (uint32_t active : {m, std::max(1u,m-1), 1u}) {
      step.data<uint32_t>()[0] = active == m ? 19 : 17;
      step.data<uint32_t>()[1] = active;
      std::fill_n(rank.data<float>(),size_t(m)*r+guards,canary);
      for (const Buffer* b : {&blend,&old,&fused}) std::fill_n(b->data<float>(),count+guards,canary);
      test_ok(baseline.run()); test_ok(candidate.run()); test_ok(production.run());
      for (size_t i = 0; i < count; ++i) {
        if (!std::isfinite(fused.data<float>()[i]) ||
            std::bit_cast<uint32_t>(fused.data<float>()[i]) != std::bit_cast<uint32_t>(old.data<float>()[i]) ||
            std::bit_cast<uint32_t>(result.data<float>()[i]) != std::bit_cast<uint32_t>(old.data<float>()[i]))
          test_require(false, "fused loop differs from baseline: M="+std::to_string(m)+
              " H="+std::to_string(h)+" branch="+std::to_string(branch)+" index="+std::to_string(i));
      }
      test_ok(require_kernel_accuracy("fused loop independent CPU",test_value(kernel_max_error({result.data<float>(),count},cpu)),2e-4f));
      for (const Buffer* b : {&blend,&old,&fused})
        if (!std::all_of(b->data<float>()+count,b->data<float>()+count+guards,
                         [](float v) { return v == canary; }))
          test_require(false, "fused loop output canary overwritten");
      if (!std::all_of(rank.data<float>()+size_t(m)*r,rank.data<float>()+size_t(m)*r+guards,
                       [](float v) { return v == canary; }))
        test_require(false, "loop down rank canary overwritten");
    }
    for (const auto& measurement : production.measurements()) {
      const auto& d = measurement.diagnostics;
      const uint32_t limit = measurement.name == "loop_gate_norm" ? 50u : 64u;
      if (d.register_spill_stats && (d.registers > limit || d.spills || d.fills))
        test_require(false, "fused loop exceeds GRF limit or spills/fills");
    }
  }
}

void check_qkv(VkDeviceContext& ctx, ModelConfig cfg, uint32_t m, uint32_t h, uint32_t r, bool compact=false, bool last_inexact=false) {
  cfg.hidden = h; cfg.rank = r; cfg.epsilon = 3e-5f;
  const auto messages = fixture(size_t(m)*4*h,31);
  const auto mb = test_value(kernel_upload<float>(ctx,messages));
  const auto step = test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,4>{23,m}));
  std::array<Values,3> x, down, gain, forget, weight, cpu;
  std::array<Buffer,3> xb, db, gb, fb, wb, compact_weights;
  std::array<ModelMatrix,3> dm, gm, fm, wm;
  std::array<const Buffer*,3> inputs, expected;
  auto baseline = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  auto old_gpu = test_value(ModelGpu::create(ctx,baseline,cfg,step,m)), gpu = test_value(ModelGpu::create(ctx,candidate,cfg,step,m));
  for (uint32_t b = 0; b < 3; ++b) {
    // Distinct inputs and weights detect branch descriptor and packed-offset swaps.
    x[b] = fixture(size_t(m)*h,3+b*7);
    down[b] = fixture(size_t(2)*h*r,11+b*3,0.016f);
    gain[b] = fixture(size_t(h)*r,17+b*5,0.04f);
    forget[b] = fixture(size_t(h)*r,23+b*7,0.05f);
    const bool pack_down=compact && !(last_inexact && b==2);
    if (pack_down) for (auto& v : down[b]) v=std::bit_cast<float>(std::bit_cast<uint32_t>(v)&0xffff0000u);
    if (compact) for (auto* values : {&gain[b],&forget[b]})
      for (auto& v : *values) v=std::bit_cast<float>(std::bit_cast<uint32_t>(v)&0xffff0000u);
    if (last_inexact && b==2) forget[b].back()=std::bit_cast<float>(std::bit_cast<uint32_t>(forget[b].back())|1u);
    weight[b] = fixture(h,29+b*11);
    for (auto& v : weight[b]) v += 0.75f;
    xb[b] = test_value(kernel_upload<float>(ctx,x[b])); db[b] = test_value(kernel_upload<float>(ctx,down[b]));
    gb[b] = test_value(kernel_upload<float>(ctx,gain[b])); fb[b] = test_value(kernel_upload<float>(ctx,forget[b]));
    wb[b] = test_value(kernel_upload<float>(ctx,weight[b])); inputs[b] = &xb[b];
    dm[b] = {&db[b],nullptr,2*h,r,GgufType::F32};
    gm[b] = {&gb[b],nullptr,r,h,GgufType::F32};
    fm[b] = {&fb[b],nullptr,r,h,GgufType::F32};
    wm[b] = {&wb[b],nullptr,h,1,GgufType::F32};
    const auto& blend = (*test_value(old_gpu.control(xb[b],mb,b,dm[b],gm[b],fm[b])));
    expected[b] = &(*test_value(old_gpu.norm(blend,1,h,&wm[b])));
    if (pack_down) {
      compact_weights[b]=compact_down(ctx,down[b]);
      dm[b]={&compact_weights[b],nullptr,2*h,r,GgufType::BF16};
    }
    cpu[b] = reference(m,h,r,b,cfg.epsilon,x[b],messages,down[b],gain[b],forget[b],weight[b]);
  }
  const auto result = test_value(gpu.control_qkv_norm(inputs,mb,dm,gm,fm,wm));
  const bool packed=m==1 && compact && !last_inexact && ctx.xmx_anv_accumulator_layout() && require_kernel_subgroup(ctx.subgroup_support(),8,true);
  if (candidate.measurements().size() != (packed?3u:2u) || baseline.measurements().size() != 9 ||
      candidate.measurements().front().name != "loop_down_qkv" ||
      candidate.measurements().back().name != "loop_qkv_gate_norm")
    test_require(false, "unexpected QKV loop dispatches");
  const bool tiled=compact && m==256u && r%8u==0;
  const auto& down_diagnostics=candidate.measurements().front().diagnostics;
  test_require(down_diagnostics.register_spill_stats && down_diagnostics.subgroup_size==8u &&
      down_diagnostics.registers>0 && down_diagnostics.registers<=(tiled?54u:45u) &&
      !down_diagnostics.spills && !down_diagnostics.fills,
      tiled?"tiled QKV rank projection requires SIMD8, <=54 GRFs and zero spills/fills"
           :"QKV rank projection requires SIMD8, <=45 GRFs and zero spills/fills");
  if (tiled)
    test_require(down_diagnostics.workgroup_memory_stats && !down_diagnostics.slm_bytes,
        "tiled QKV rank projection must use zero SLM");
  test_ok(candidate.prepare());
  const auto& launches=test_value(candidate.recorded_graph())->dispatches;
  test_require(launches.front().shader==(tiled?"loop_down_bf16_prefill":compact?"loop_down_bf16":"loop_down_qkv"),
      "unexpected QKV down weight layout");
  if (tiled)
    test_require(launches.front().workgroup==std::array{32u,1u,1u} &&
        launches.front().grid==std::array{3u*r/8u,m/2u,1u}, "unexpected QKV rank tile geometry");
  const auto& gate_launch=launches.back();
  check_prefill_dispatch(ctx,gate_launch,m==256 && h==2304 && compact && r==64 && !last_inexact,3);
  test_require((gate_launch.shader=="loop_gate_decode")==packed &&
      (!packed || (gate_launch.subgroup==8 && gate_launch.requested_subgroup==8)),"unexpected QKV compact gate selection");
  const auto& diagnostics = candidate.measurements().back().diagnostics;
  if (!diagnostics.register_spill_stats || diagnostics.registers == 0 || diagnostics.registers > 50 ||
      diagnostics.spills || diagnostics.fills)
    test_require(false, "QKV fused loop requires <=50 GRFs and zero spills/fills");
  for (uint32_t active : {m,std::max(1u,m-1),1u}) {
    step.data<uint32_t>()[0] = active == m ? 23 : 19;
    step.data<uint32_t>()[1] = active;
    for (const auto* out : result) std::fill_n(out->data<float>(),size_t(m)*h,-32768.0f);
    test_ok(baseline.run()); test_ok(candidate.run());
    for (uint32_t b = 0; b < 3; ++b) {
      for (size_t i = 0; i < size_t(m)*h; ++i)
        if (!std::isfinite(result[b]->data<float>()[i]) ||
            std::bit_cast<uint32_t>(result[b]->data<float>()[i]) !=
            std::bit_cast<uint32_t>(expected[b]->data<float>()[i]))
          test_require(false, "QKV fused loop baseline mismatch M="+std::to_string(m)+
              " H="+std::to_string(h)+" branch="+std::to_string(b)+" index="+std::to_string(i));
      test_ok(require_kernel_accuracy("QKV fused loop independent CPU",
          test_value(kernel_max_error({result[b]->data<float>(),size_t(m)*h},cpu[b])),2e-4f));
    }
  }
}

void check_invalid_control(VkDeviceContext& ctx, ModelConfig cfg) {
  constexpr uint32_t h=32, r=8, m=4;
  cfg.hidden=h; cfg.rank=r;
  const auto input=test_value(kernel_buffer(ctx,m*h*4));
  const auto messages=test_value(kernel_buffer(ctx,m*4*h*4));
  const auto down=test_value(kernel_buffer(ctx,2*h*r*4));
  const auto full=test_value(kernel_buffer(ctx,h*r*4));
  const auto short_matrix=test_value(kernel_buffer(ctx,(h*r-1)*4));
  const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u}));
  const ModelMatrix dm{&down,nullptr,2*h,r,GgufType::F32};
  const ModelMatrix gm{&full,nullptr,r,h,GgufType::F32};
  const auto reject = [&](bool forget, const Buffer* payload) {
    auto gain=gm, loss=gm;
    (forget?loss:gain).payload=payload;
    auto batch=test_value(KernelBatch::create(ctx));
    auto gpu=test_value(ModelGpu::create(ctx,batch,cfg,step,m));
    const auto result=gpu.control(input,messages,0,dm,gain,loss);
    test_require(!result && result.error().code==ErrorCode::invalid_argument,
                 "loop control accepted an incomplete gain/forget matrix");
    test_require(batch.measurements().empty(),"invalid loop control recorded a partial graph");
  };
  // Fail safely on the old recorder before exercising its null dereference.
  for (bool forget : {false,true}) reject(forget,&short_matrix);
  for (bool forget : {false,true}) reject(forget,nullptr);
}

void check_invalid_qkv(VkDeviceContext& ctx, ModelConfig cfg) {
  constexpr uint32_t h = 32, r = 8, m = 4;
  cfg.hidden = h; cfg.rank = r;
  const auto input = test_value(kernel_buffer(ctx,m*h*4)), messages = test_value(kernel_buffer(ctx,m*4*h*4));
  const auto down = test_value(kernel_buffer(ctx,2*h*r*4)), gain = test_value(kernel_buffer(ctx,h*r*4));
  const auto norm = test_value(kernel_buffer(ctx,h*4));
  const auto short_input = test_value(kernel_buffer(ctx,(m*h-1)*4));
  const auto short_messages = test_value(kernel_buffer(ctx,(m*4*h-1)*4));
  const auto short_bf16 = test_value(kernel_buffer(ctx,2*h*r*sizeof(uint16_t)-4));
  const auto short_down = test_value(kernel_buffer(ctx,(2*h*r-1)*4));
  const auto short_gain = test_value(kernel_buffer(ctx,(h*r-1)*4)), short_norm = test_value(kernel_buffer(ctx,(h-1)*4));
  const Buffer empty;
  const auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u}));
  struct Arguments {
    ModelConfig cfg;
    uint32_t batch;
    std::array<const Buffer*,3> inputs;
    const Buffer* messages;
    std::array<ModelMatrix,3> down, gain, forget, norm;
  };
  const ModelMatrix dm{&down,nullptr,2*h,r,GgufType::F32};
  const ModelMatrix gm{&gain,nullptr,r,h,GgufType::F32}, nm{&norm,nullptr,h,1,GgufType::F32};
  const auto reject = [&](std::string_view name, auto mutate) {
    Arguments args{cfg,m,{&input,&input,&input},&messages,{dm,dm,dm},{gm,gm,gm},{gm,gm,gm},{nm,nm,nm}};
    mutate(args);
    auto batch = test_value(KernelBatch::create(ctx));
    auto gpu = test_value(ModelGpu::create(ctx,batch,args.cfg,step,args.batch));
    const auto result = gpu.control_qkv_norm(args.inputs,*args.messages,args.down,args.gain,args.forget,args.norm);
    test_require(!result && result.error().code == ErrorCode::invalid_argument,
                 "QKV call accepted invalid "+std::string(name));
    test_require(batch.measurements().empty(),
                 "invalid QKV call recorded a partial graph: "+std::string(name));
  };
  for (uint32_t width : {0u,31u,0xfffffffcu})
    reject("hidden width",[&](auto& a) { a.cfg.hidden = width; });
  for (uint32_t batch : {0u,2u,16u})
    reject("batch width",[&](auto& a) { a.batch = batch; });
  for (uint32_t rank : {0u,ctx.properties().limits.maxComputeWorkGroupCount[0]/3+1})
    reject("rank/grid",[&](auto& a) { a.cfg.rank = rank; });
  reject("short messages",[&](auto& a) { a.messages = &short_messages; });
  reject("empty messages",[&](auto& a) { a.messages = &empty; });
  for (uint32_t b = 0; b < INKLING_LOOP_QKV_BRANCHES; ++b) {
    reject("short BF16 down",[&](auto& a) { a.down[b]={&short_bf16,nullptr,2*h,r,GgufType::BF16}; });
    reject("null input",[&](auto& a) { a.inputs[b] = nullptr; });
    reject("short input",[&](auto& a) { a.inputs[b] = &short_input; });
    reject("empty input",[&](auto& a) { a.inputs[b] = &empty; });
    for (uint32_t kind = 0; kind < 4; ++kind) {
      const auto matrix = [&](Arguments& a) -> ModelMatrix& {
        return kind == 0 ? a.down[b] : kind == 1 ? a.gain[b] : kind == 2 ? a.forget[b] : a.norm[b];
      };
      reject("null matrix",[&](auto& a) { matrix(a).payload = nullptr; });
      reject("matrix type",[&](auto& a) { matrix(a).type = GgufType::F16; });
      reject("matrix columns",[&](auto& a) { --matrix(a).k; });
      reject("matrix rows",[&](auto& a) { ++matrix(a).n; });
      reject("short matrix",[&](auto& a) {
        matrix(a).payload = kind == 0 ? &short_down : kind == 3 ? &short_norm : &short_gain;
      });
      reject("empty matrix",[&](auto& a) { matrix(a).payload = &empty; });
    }
  }
}

}

bool run_fused_loop_tests() {
  const auto file = model_runner_test::open_fixture();
  const auto cfg = test_value(ModelConfig::create(file));
  auto ctx = test_value(VkDeviceContext::create());
  check_invalid_control(ctx,cfg);
  check_invalid_qkv(ctx,cfg);
  for (uint32_t m : {1u,4u,8u,64u}) {
    check_shape(ctx,cfg,m,32,8);
    check_shape(ctx,cfg,m,2304,64);
    check_qkv(ctx,cfg,m,32,8);
    check_qkv(ctx,cfg,m,2304,64);
  }
  // Every coefficient here is exactly representable in BF16. The normal
  // dispatch must retain FP32 results for the compact decode path as well.
  check_shape(ctx,cfg,1,2304,64,true);
  check_qkv(ctx,cfg,1,2304,64,true);
  check_qkv(ctx,cfg,1,2304,64,true,true);
  check_qkv(ctx,cfg,4,2304,64,true,true);
  check_shape(ctx,cfg,4,2304,64,true);
  check_shape(ctx,cfg,256,2304,64,true);
  check_qkv(ctx,cfg,256,2304,64,true);
  check_qkv(ctx,cfg,256,2304,64,true,true);
  check_shape(ctx,cfg,256,32,8,true);
  check_qkv(ctx,cfg,256,32,8,true,true);
  check_qkv(ctx,cfg,256,32,7,true,true);
  // Uniform quad loops must retain scalar ranks, masked final quads and
  // multiple iterations; each lane's original FP32 accumulation order holds.
  for (uint32_t r : {7u,68u,128u}) {
    check_shape(ctx,cfg,4,32,r);
    check_qkv(ctx,cfg,4,32,r);
  }
  std::cout << "Fused loop gates passed: exact old shaders, independent CPU, branches, padded rows and canaries\n";
  return true;
}
}
