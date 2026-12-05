#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
void check_scatter_planes(VkDeviceContext& ctx, uint32_t rows, uint32_t top, uint32_t active,
                          const Buffer& jobs, const Buffer& inverse, const Buffer& step,
                          const Buffer& launch, uint32_t max_jobs, bool token_input) {
  constexpr uint32_t width=64;
  auto input=test_value(kernel_buffer(ctx,rows*width*sizeof(float)));
  for (uint32_t i=0;i<rows*width;++i)
    input.data<float>()[i]=i%659==0 ? std::ldexp(1.f,-100) : float(int(i%251)-125)/357.f;
  std::array<Buffer,2> parts, flags;
  auto batch=test_value(KernelBatch::create(ctx));
  const uint32_t jobs_count=jobs.data<uint32_t>()[0];
  const uint32_t gather=launch.data<uint32_t>()[3u*INKLING_MOE_LAUNCH_GATHER];
  test_require(gather==(token_input ? active : std::max(jobs_count,active)),
      "unexpected gather workgroup count for packed input layout");
  for (uint32_t arm=0;arm<2;++arm) {
    const size_t plane_rows=arm && token_input ? rows : max_jobs*8u;
    parts[arm]=test_value(kernel_buffer(ctx,3*plane_rows*width*sizeof(uint16_t)));
    std::memset(parts[arm].mapped(),0xb7,parts[arm].size());
    flags[arm]=test_value(kernel_buffer(ctx,inverse.size()));
    std::memcpy(flags[arm].mapped(),inverse.mapped(),inverse.size());
    const uint32_t mode=INKLING_MOE_PACK_BY_TOKEN|INKLING_MOE_PACK_TIGHT_ROWS|
        (arm ? uint32_t(INKLING_MOE_PACK_SCATTER) : 0u) |
        (arm && token_input ? uint32_t(INKLING_MOE_PACK_TOKEN_INPUT) : 0u);
    test_ok(batch.add("packed input","inkling_moe_gather_pack",{rows,width,1,1,mode},
        {arm ? gather : jobs_count*8u,1,1},{{0,input},{1,parts[arm],true},{2,flags[arm],true},{7,jobs},{10,step}}));
  }
  test_ok(batch.run());
  if (token_input) {
    std::vector<bool> present(rows);
    for (uint32_t j=0;j<jobs_count;++j) {
      const auto* job=jobs.data<uint32_t>()+1+j*10u;
      for (uint32_t t=0;t<job[1];++t) {
        const auto token=job[2+t]>>16u;
        present[token]=true;
        for (uint32_t part=0;part<3;++part)
          test_require(std::memcmp(parts[0].data<uint16_t>()+(part*max_jobs*8u+j*8u+t)*width,
              parts[1].data<uint16_t>()+(part*rows+token)*width,width*sizeof(uint16_t))==0,
              "per-token components differ from the canonical route row");
      }
    }
    for (uint32_t t=0;t<rows;++t) if (!present[t])
      for (uint32_t part=0;part<3;++part) {
        const auto* start=parts[1].data<uint16_t>()+(part*rows+t)*width;
        test_require(std::all_of(start,start+width,[](uint16_t v){return v==0xb7b7u;}),
            "token packing wrote an inactive or completely unrouted row");
      }
  } else {
    test_require(std::memcmp(parts[0].mapped(),parts[1].mapped(),parts[0].size())==0,
        "token scatter changed packed gate input or padding");
  }
  test_require(std::memcmp(flags[0].mapped(),flags[1].mapped(),flags[0].size())==0,
      "token scatter changed repair flags or inverse map");
  test_require(flags[1].data<uint32_t>()[0]==1u && flags[1].data<uint32_t>()[top]==0u,
      "token scatter did not propagate exact and inexact token flags");
}

void check_large_capacity(VkDeviceContext& ctx,uint32_t rows,uint32_t active,uint32_t top=8,
                          bool missing=false,bool token_input=false) {
  constexpr uint32_t experts=144,job_words=10;
  const uint32_t capacity=rows*top,max_jobs=(capacity+7*experts)/8;
  std::vector<ModelMoeRoute> selected(capacity);
  for (uint32_t slot=0;slot<capacity;++slot) selected[slot]={uint32_t((slot/top*17+slot%top*7)%experts),0.125f};
  test_require(selected.size()>=3*size_t(top) && selected.size()>9, "fixture needs three tokens of routes");
  if (missing) {
    selected[1].expert=UINT32_MAX;
    selected[9].expert=experts;
    for (uint32_t slot=2*top;slot<3*top;++slot) selected[slot].expert=experts+1u;
  }
  auto routes=test_value(kernel_upload<ModelMoeRoute>(ctx,selected));
  auto jobs=test_value(kernel_buffer(ctx,(3+max_jobs*(job_words+1))*4));
  auto launch=test_value(kernel_buffer(ctx,INKLING_MOE_PREFILL_LAUNCHES*12));
  auto state=test_value(kernel_buffer(ctx,capacity*3*4));
  std::fill_n(state.data<uint32_t>(),capacity*3,0xdeadc0deu);
  if (missing) state.data<uint32_t>()[2*capacity+1]=0u; // Stale, in-bounds row from a previous replay.
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,active,0u,0u}));
  auto batch=test_value(KernelBatch::create(ctx));
  const auto config=top|(rows<<INKLING_MOE_PREFILL_ROWS_SHIFT)|
      (token_input ? INKLING_MOE_PREFILL_TOKEN_INPUT : 0u);
  test_ok(batch.add("large compaction","inkling_moe_compact_epilogue",
      {8,192,192,experts,config},{1,1,1},
      {{7,jobs,true},{8,launch,true},{9,routes},{10,step},{13,state,true}}));
  test_ok(batch.run());
  auto* data=jobs.data<uint32_t>();
  test_require(data[0]<=max_jobs,"large compaction overflowed job storage");
  std::vector<uint32_t> seen(capacity,0);
  for (uint32_t j=0;j<data[0];++j) {
    const auto* job=data+1+j*job_words;
    test_require(job[0]<experts && job[1]>0 && job[1]<=8,"invalid large bucket");
    for (uint32_t t=0;t<job[1];++t) {
      const uint32_t slot=job[2+t]&65535u,token=job[2+t]>>16u;
      test_require(slot<capacity && token==slot/top && selected[slot].expert==job[0],"large route encoding changed");
      test_require(state.data<uint32_t>()[2*capacity+slot]==j*8+t,"large inverse map changed");
      ++seen[slot];
    }
  }
  for (uint32_t i=0;i<capacity;++i) {
    const bool present=i<active*top && selected[i].expert<experts;
    test_require(seen[i]==uint32_t(present),"large compaction lost, duplicated or invented a route");
    if (missing && i<active*top && !present)
      test_require(state.data<uint32_t>()[2*capacity+i]==UINT32_MAX,
          "token scatter must invalidate inverse indices for dropped routes");
  }
  if (INKLING_MOE_SCATTER_SHAPE(rows,top))
    check_scatter_planes(ctx,rows,top,active,jobs,state,step,launch,max_jobs,token_input);
  else
    test_require(launch.data<uint32_t>()[3u*INKLING_MOE_LAUNCH_GATHER]==8u*data[0],
        "row-wise gather must launch once per canonical row");
}
void check_tight_gather(VkDeviceContext& ctx) {
  constexpr uint32_t width=64, plane=8*width/2, sentinel=0xdeadbeefu;
  auto input=test_value(kernel_upload<float>(ctx,std::vector<float>(8*width,1.f)));
  auto parts=test_value(kernel_buffer(ctx,3*plane*sizeof(uint32_t)));
  auto flags=test_value(kernel_buffer(ctx,8*sizeof(uint32_t)));
  auto jobs=test_value(kernel_buffer(ctx,11*sizeof(uint32_t)));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,8u,0u,0u}));
  auto batch=test_value(KernelBatch::create(ctx));
  // Short projection operands synthesize padding in registers.
  test_ok(batch.add("tight gather","inkling_moe_gather_pack",{64,width,1,1,INKLING_MOE_PACK_BY_TOKEN|INKLING_MOE_PACK_TIGHT_ROWS},{8,1,1},
      {{0,input},{1,parts,true},{2,flags,true},{7,jobs},{10,step}}));
  for (uint32_t count : {1u,2u,3u,4u,5u,8u,1u}) {
    auto* words=jobs.data<uint32_t>();
    words[0]=1; words[1]=0; words[2]=count;
    for (uint32_t row=0;row<count;++row) words[3+row]=(row<<16u)|row;
    std::fill_n(parts.data<uint32_t>(),3*plane,sentinel);
    std::fill_n(flags.data<uint32_t>(),8,sentinel);
    test_ok(batch.run());
    for (uint32_t row=0;row<8;++row) {
      test_require(flags.data<uint32_t>()[row]==(row<count ? 0u : sentinel),
          "gather wrote an inactive route flag");
      for (uint32_t part=0;part<3;++part) {
        const uint32_t expected=row<count ? (part ? 0u : 0x3c003c00u)
            : count<=4 ? sentinel : 0u;
        for (uint32_t word=0;word<width/2;++word)
          test_require(parts.data<uint32_t>()[part*plane+row*(width/2)+word]==expected,
              "short gather must leave padding untouched and preserve exact active components");
      }
    }
  }
}
}
bool run_model_moe_compact_tests() {
  constexpr uint32_t rows=INKLING_EXPERT_PREFILL_BATCH, experts=144, top=8;
  constexpr uint32_t capacity=rows*top, job_words=2+INKLING_PREFILL_BATCH;
  constexpr uint32_t max_jobs=(capacity+7*std::min(experts,capacity))/8;
  constexpr uint32_t sentinel=0xdeadbeefu;
  auto ctx=test_value(VkDeviceContext::create());
  for (uint32_t large_rows:{128u,256u,512u,768u,1024u}) check_large_capacity(ctx,large_rows,large_rows);
  check_large_capacity(ctx,256,200);
  check_large_capacity(ctx,256,5);
  check_large_capacity(ctx,256,11,8,true);
  check_large_capacity(ctx,256,200,4);
  check_large_capacity(ctx,256,200,8,false,true);
  check_large_capacity(ctx,256,11,8,true,true);
  check_tight_gather(ctx);
  auto routes=test_value(kernel_buffer(ctx,capacity*sizeof(ModelMoeRoute)));
  auto jobs=test_value(kernel_buffer(ctx,(2+max_jobs*(job_words+1)+4)*sizeof(uint32_t)));
  auto launch=test_value(kernel_buffer(ctx,3*INKLING_MOE_PREFILL_LAUNCHES*sizeof(uint32_t)));
  auto state=test_value(kernel_buffer(ctx,3*capacity*sizeof(uint32_t)));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("count scan scatter","inkling_moe_compact_epilogue",{8,64,64,experts,top},{1,1,1},
      {{7,jobs,true},{8,launch,true},{9,routes},{10,step},{13,state,true}}));
  const auto& diagnostic=batch.measurements().front().diagnostics;
  test_require(diagnostic.subgroup_size==8,"integer bucket compaction must use SIMD8");
  test_require(diagnostic.workgroup_memory_stats && diagnostic.slm_bytes<=4*experts*sizeof(uint32_t),
      "bucket compaction must use expert-sized SLM, independent of prompt rows");
  test_require(diagnostic.register_spill_stats && diagnostic.registers<=64 &&
      !diagnostic.spills && !diagnostic.fills,"bucket compaction register/spill budget");
  // Mixed jobs, only short jobs, and only full jobs exercise both zero grids.
  for (uint32_t pattern : {0u,1u,2u}) {
    for (uint32_t slot=0;slot<capacity;++slot) {
      const auto token=slot/top, rank=slot%top;
      const uint32_t expert=pattern==1u ? slot%experts : pattern==2u ? rank
          : rank ? 1u+(token*17u+rank*7u)%127u : 0u;
      routes.data<ModelMoeRoute>()[slot]={expert,0.125f};
    }
  for (uint32_t active : {0u,1u,4u,5u,7u,8u,9u,rows/2u,rows-1u,rows,4u,0u}) {
    step.data<uint32_t>()[1]=active;
    std::fill_n(jobs.data<uint32_t>(),jobs.size()/4,sentinel);
    std::fill_n(state.data<uint32_t>(),3*capacity,sentinel);
    std::fill_n(launch.data<uint32_t>(),launch.size()/4,sentinel);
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
    const uint32_t* partition=words+1+count*job_words;
    uint32_t long_count=0, medium_count=0;
    for (uint32_t j=0;j<count;++j) {
      const uint32_t n=words[1+j*job_words+1];
      long_count+=n>4u;
      medium_count+=n>2u && n<=4u;
    }
    test_require(partition[0]==long_count && partition[1]==medium_count,"missing disjoint M8/M4/M2 job partition");
    std::vector<uint32_t> job_seen(count,0u);
    for (uint32_t i=0;i<count;++i) {
      const uint32_t j=partition[2+i];
      test_require(j<count,"partition index outside canonical jobs");
      const uint32_t n=words[1+j*job_words+1];
      test_require(i<long_count ? n>4u : i<long_count+medium_count ? n>2u && n<=4u : n<=2u,
          "job assigned to wrong projection tile");
      ++job_seen[j];
    }
    test_require(std::ranges::all_of(job_seen,[](auto n){return n==1u;}),"missing or duplicate projection job");
    test_require(std::all_of(partition+2+count,words+jobs.size()/4,
        [](uint32_t v){return v==sentinel;}),"compaction wrote beyond its job list");
    const std::array<uint32_t,3*INKLING_MOE_PREFILL_LAUNCHES> expected{2,long_count,1,1,long_count,1,count*8,1,1,
        2,medium_count,1,1,medium_count,1,2,count-long_count-medium_count,1,1,count-long_count-medium_count,1};
    test_require(std::equal(expected.begin(),expected.end(),launch.data<uint32_t>()),"bad indirect dispatch counts");
  }
  }
  std::cout << "PASS count/scan/scatter rows=" << rows << " slm=" << diagnostic.slm_bytes
            << " registers=" << diagnostic.registers << '\n';
  return true;
}
}
