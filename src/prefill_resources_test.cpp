#include "test_support.hpp"
#include "vk_pipeline.hpp"
#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include <iostream>

using namespace zero;
namespace {
void check_two_source_boundary(VkDeviceContext& ctx) {
  constexpr uint32_t m=256, width=2304;
  ModelConfig c{};
  c.hidden=width; c.taps=4; c.epsilon=1e-6f;
  auto batch=test_value(KernelBatch::create(ctx));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,200u,0u,0u}));
  auto gpu=test_value(ModelGpu::create(ctx,batch,c,step,m));
  auto input=test_value(kernel_buffer(ctx,m*width*sizeof(float)));
  auto ring=test_value(kernel_buffer(ctx,(m+c.taps-1)*width*sizeof(float)));
  const ModelMatrix taps{&input,nullptr,c.taps,width,GgufType::F32};
  const ModelMatrix query{&input,nullptr,width,1,GgufType::F32};
  const std::array<const Buffer*,2> earlier{&input,&input};
  for (size_t count : {1u,2u})
    test_value(gpu.attention_boundary(std::span(earlier).first(count),input,input,taps,ring,query,&query,true));
  test_ok(batch.prepare());
  const auto& d=test_value(batch.recorded_graph())->dispatches;
  test_require(d.size()==2,"expected two recorded boundary dispatches");
  test_require(d[1].workgroup[0]==128 && d[1].subgroup==8,
      "three-source M256 prefill must keep the direct boundary");
  const auto& limits=ctx.properties().limits;
  if (limits.maxComputeSharedMemorySize<28*1024 || limits.maxComputeWorkGroupInvocations<256 ||
      limits.maxComputeWorkGroupSize[0]<256) {
    test_require(d[0].workgroup[0]==128,"two-source boundary must fit device limits");
    return;
  }
  test_require(d[0].shader=="fused_attention_boundary_prefill_staged" && d[0].workgroup[0]==256 &&
      d[0].subgroup==8 && d[0].grfs && *d[0].grfs>0 && *d[0].grfs<=24 &&
      d[0].slm_bytes && *d[0].slm_bytes<=28*1024 && d[0].spills==0 && d[0].fills==0,
      "two-source M256 prefill must select the staged SIMD8 boundary");
}
}
int main() {
  auto ctx=test_value(VkDeviceContext::create());
  check_two_source_boundary(ctx);
  bool passed=true;
  const auto check=[&](const std::string& name,PipelineSpec spec,uint32_t maximum,uint32_t slm,
                       uint32_t simd=8,uint32_t threads=64) {
    auto pipeline=test_value(ComputePipeline::create(ctx,"build/"+name+".spv",spec));
    const auto d=test_value(pipeline.diagnostics(false));
    const bool good=d.register_spill_stats && d.workgroup_memory_stats && d.subgroup_size==simd &&
        pipeline.workgroup_size()==std::array{threads,1u,1u} &&
        d.registers && d.registers<=maximum && d.slm_bytes<=slm && !d.spills && !d.fills;
    std::cout<<name<<" M="<<spec.batch_m<<" config="<<spec.weight_format<<" GRF="<<d.registers
        <<" SLM="<<d.slm_bytes<<" spills="<<d.spills<<" fills="<<d.fills<<" passed="<<good<<'\n';
    passed=passed && good;
  };
  // Full cooperative tiles retain weight reuse. Mesa 26.3 reports 59 GRFs
  // for dense and 64 for attention with SPIR-V optimization.
  check("fused_attention_proj_xmx",{8,2304,3072,1024,17070344,true,16},62,0,8,64);
  for(uint32_t m:{64u,256u,512u}) {
    for (const char* name : {"dense_prefill", "dense_prefill_simd", "dense_prefill_fallback"})
      check(name,{m,3072,2304,1,8,true,16},64,0,16,128);
    // Logical subgroup16 uses 41 GRFs on Mesa 26.3, without spilling.
    check("fused_depth_prefill",{m,2304,1,5,256,true,16},44,9468,16,128);
    check("fused_depth_pair_prefill",{m,2304,4,2,1,true,16},44,176,16,128);
    check("fused_attention_boundary_prefill",{m,2304,4,5,3,true,16},24,9680,8,INKLING_PREFILL_BOUNDARY_LOCAL_SIZE);
    check("fused_attention_boundary_prefill",{m,2304,4,2,3,true,16},24,9680,8,INKLING_PREFILL_BOUNDARY_LOCAL_SIZE);
    check("fused_attention_proj_xmx",{m,2304,3072,1024,17070344,true,16},64,0,8,64);
    check("dense_prefill_xmx",{m,3072,2304,1,8,true,16},60,0);
    check("inkling_moe_prefill8_gate_pack",{INKLING_PREFILL_BATCH,2304,1152,128,
        8u|(m<<INKLING_MOE_PREFILL_ROWS_SHIFT)|INKLING_MOE_PREFILL_TOKEN_INPUT,true,16},62,0);
    check("inkling_moe_prefill8_gate_q8_pack",{INKLING_PREFILL_BATCH,2304,1152,128,
        8u|(m<<INKLING_MOE_PREFILL_ROWS_SHIFT)|INKLING_MOE_PREFILL_TOKEN_INPUT,true,16},64,0);
    check("shortconv_gqa_expert_prefill",{m,128,24,8,13,true,16},62,2656,16,128);
    const uint32_t config=8u|(m<<INKLING_MOE_PREFILL_ROWS_SHIFT);
    for(uint32_t rows:{8u,4u,2u}) for(bool q8:{false,true}) for(bool gate:{false,true}) {
      const auto name="inkling_moe_prefill"+std::to_string(rows)+(gate?"_gate":"_down")+(q8?"_q8_pack":"_pack");
      // Mesa 26.3 bounds for full token tiles and unrolled residual planes:
      // row tile (8/4/2), weight format (NVFP4/Q8), projection (Down/Gate).
      constexpr uint32_t budgets[3][2][2]={{{54,56},{58,60}},
                                         {{50,58},{52,58}},
                                         {{48,52},{50,54}}};
      const uint32_t maximum=budgets[rows==8?0:rows==4?1:2][q8][gate];
      // Canonical compact jobs always contain eight slots; the module name
      // selects its live two/four/eight-row fragment, not SPEC_ID_BATCH_M.
      check(name,{INKLING_PREFILL_BATCH,2304,1152,128,config,true,16},maximum,0);
    }
  }
  test_require(passed,"prefill kernels exceed reduced resource budgets");
}
