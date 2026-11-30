#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <iostream>

namespace zero {
bool run_model_moe_compact_tests() {
  constexpr uint32_t rows=INKLING_EXPERT_PREFILL_BATCH, experts=128, top=8;
  constexpr uint32_t capacity=rows*top, job_words=2+INKLING_PREFILL_BATCH;
  constexpr uint32_t max_jobs=(capacity+7*std::min(experts,capacity))/8;
  constexpr uint32_t sentinel=0xdeadbeefu;
  auto ctx=test_value(VkDeviceContext::create());
  auto routes=test_value(kernel_buffer(ctx,capacity*sizeof(ModelMoeRoute)));
  auto jobs=test_value(kernel_buffer(ctx,(1+max_jobs*job_words+4)*sizeof(uint32_t)));
  auto launch=test_value(kernel_buffer(ctx,9*sizeof(uint32_t)));
  auto state=test_value(kernel_buffer(ctx,3*capacity*sizeof(uint32_t)));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
  for (uint32_t slot=0; slot<capacity; ++slot) {
    const auto token=slot/top, rank=slot%top;
    // One long bucket plus dispersed short buckets, with no repeated expert
    // within a token. Slot order need not match the scatter's arrival order.
    routes.data<ModelMoeRoute>()[slot]={rank ? 1u+(token*17u+rank*7u)%127u : 0u,0.125f};
  }
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("count scan scatter","inkling_moe_compact_epilogue",{8,64,64,experts,top},{1,1,1},
      {{7,jobs,true},{8,launch,true},{9,routes},{10,step},{13,state,true}}));
  const auto& diagnostic=batch.measurements().front().diagnostics;
  test_require(diagnostic.subgroup_size==8,"integer bucket compaction must use SIMD8");
  test_require(diagnostic.workgroup_memory_stats && diagnostic.slm_bytes<=2048,
      "bucket compaction must use expert-sized SLM, independent of prompt rows");
  test_require(diagnostic.register_spill_stats && diagnostic.registers<=64 &&
      !diagnostic.spills && !diagnostic.fills,"bucket compaction register/spill budget");
  for (uint32_t active : {0u,1u,7u,8u,9u,rows/2u,rows-1u,rows,4u,0u}) {
    step.data<uint32_t>()[1]=active;
    std::fill_n(jobs.data<uint32_t>(),jobs.size()/4,sentinel);
    std::fill_n(state.data<uint32_t>(),3*capacity,sentinel);
    test_ok(batch.run());
    const auto* words=jobs.data<uint32_t>();
    const uint32_t count=words[0];
    test_require(count<=max_jobs,"bucket list exceeds checked capacity");
    std::vector<uint32_t> seen(capacity,0);
    for (uint32_t j=0; j<count; ++j) {
      const auto* job=words+1+j*job_words;
      test_require(job[0]<experts && job[1]>0 && job[1]<=8,"invalid bucket header");
      for (uint32_t n=0; n<job[1]; ++n) {
        const uint32_t slot=job[2+n]&65535u, token=job[2+n]>>16u;
        test_require(slot<active*top && token==slot/top,"scatter changed the route/token mapping");
        test_require(routes.data<ModelMoeRoute>()[slot].expert==job[0],"scatter mixed experts");
        test_require(state.data<uint32_t>()[capacity+slot]==0 &&
            state.data<uint32_t>()[2*capacity+slot]==j*8+n,"bad flags/inverse scatter map");
        ++seen[slot];
      }
    }
    for (uint32_t slot=0; slot<capacity; ++slot) {
      test_require(seen[slot]==uint32_t(slot<active*top),"missing or duplicate route");
      test_require(state.data<uint32_t>()[slot]==sentinel,"compaction touched input flags");
      if (slot>=active*top)
        test_require(state.data<uint32_t>()[capacity+slot]==sentinel &&
            state.data<uint32_t>()[2*capacity+slot]==sentinel,"compaction touched inactive metadata");
    }
    test_require(std::all_of(words+1+count*job_words,words+jobs.size()/4,
        [](uint32_t v){return v==sentinel;}),"compaction wrote beyond its job list");
    const std::array<uint32_t,9> expected{2,count,1,1,count,1,count*8,1,1};
    test_require(std::equal(expected.begin(),expected.end(),launch.data<uint32_t>()),"bad indirect dispatch counts");
  }
  std::cout << "PASS count/scan/scatter rows=" << rows << " slm=" << diagnostic.slm_bytes
            << " registers=" << diagnostic.registers << '\n';
  return true;
}
}
