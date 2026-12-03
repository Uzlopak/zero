#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <algorithm>
#include <bit>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <vector>

namespace zero {
namespace {
using Values = std::vector<float>;
constexpr uint32_t branches = INKLING_LOOP_QKV_BRANCHES;
constexpr size_t guards = 16;
constexpr float canary = -32768.0f;

Values fixture(size_t count, uint32_t seed, float scale = 1.0f) {
  Values values(count);
  for (size_t i = 0; i < count; ++i)
    values[i] = float(int((i*(seed+3)+i/17+seed*13)%239)-119)*scale/127.0f;
  return values;
}
// Independent scalar FP64 reference with separate dot and RMS accumulation;
// no vec4 panels, SIMD16 reductions, or shader address-selection helpers.
Values reference(uint32_t m, uint32_t h, uint32_t rank, uint32_t branch,
                 const Values& current, const Values& messages, const Values& down) {
  Values result(size_t(m)*rank);
  for (uint32_t t = 0; t < m; ++t) {
    const size_t ci = size_t(t)*h, mi = (size_t(t)*4+branch)*h;
    double cn = 0.0, mn = 0.0;
    for (uint32_t c = 0; c < h; ++c) {
      cn += double(current[ci+c])*current[ci+c];
      mn += double(messages[mi+c])*messages[mi+c];
    }
    const double cs = 1.0/std::sqrt(cn/h+1e-6), ms = 1.0/std::sqrt(mn/h+1e-6);
    for (uint32_t r = 0; r < rank; ++r) {
      double cd = 0.0, md = 0.0;
      for (uint32_t c = 0; c < h; ++c) {
        cd += double(current[ci+c])*down[size_t(2*r)*h+c];
        md += double(messages[mi+c])*down[size_t(2*r+1)*h+c];
      }
      result[size_t(t)*rank+r] = float(cd*cs+md*ms);
    }
  }
  return result;
}

uint32_t check_case(VkDeviceContext& ctx, uint32_t m, uint32_t h, uint32_t rank) {
  const auto message_values = fixture(size_t(m)*4*h,29);
  const auto messages = test_value(kernel_upload<float>(ctx,message_values));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{23u,m,0u,0u}));
  const size_t count = size_t(m)*rank;
  std::array<Values,branches> x, weights, cpu;
  std::array<Buffer,branches> current, down, expected, actual, grouped_actual;
  auto baseline = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  auto grouped = test_value(KernelBatch::create(ctx));
  for (uint32_t b = 0; b < branches; ++b) {
    // Each branch and token differs: swaps must not pass via shared fixtures.
    x[b] = fixture(size_t(m)*h,3+b*7);
    weights[b] = fixture(size_t(2)*h*rank,11+b*3,0.016f);
    current[b] = test_value(kernel_upload<float>(ctx,x[b]));
    down[b] = test_value(kernel_upload<float>(ctx,weights[b]));
    expected[b] = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    actual[b] = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    grouped_actual[b] = test_value(kernel_buffer(ctx,(count+guards)*sizeof(float)));
    cpu[b] = reference(m,h,rank,b,x[b],message_values,weights[b]);
    test_ok(baseline.add("old down branch "+std::to_string(b),"loop_down",{m,h,rank,b+1,0},
        {rank,m,1},{{0,current[b]},{1,messages},{2,down[b]},{3,expected[b],true}}));
  }
  // Extra role and token groups exercise the candidate's uniform guards. Step
  // is intentionally irrelevant: every padded token still matches the old path.
  const uint32_t groups=(rank+INKLING_LOOP_SLM_ROWS-1)/INKLING_LOOP_SLM_ROWS;
  test_ok(candidate.add("SLM horizontal down","loop_down_qkv_slm",{m,h,rank,1,0},{branches*groups+2,m+1,1},
      {{0,current[0]},{1,messages},{2,down[0]},{3,actual[0],true},
       {4,current[1]},{5,current[2]},{6,down[1]},{7,down[2]},
       {8,actual[1],true},{9,actual[2],true},{10,step}}));
  const uint32_t row_groups=(rank+INKLING_LOOP_DECODE_ROWS-1)/INKLING_LOOP_DECODE_ROWS;
  test_ok(grouped.add("grouped non-SLM horizontal down","loop_down_qkv_grouped",{m,h,rank,1,0},
      {branches*row_groups+1,m+1,1},
      {{0,current[0]},{1,messages},{2,down[0]},{3,grouped_actual[0],true},
       {4,current[1]},{5,current[2]},{6,down[1]},{7,down[2]},
       {8,grouped_actual[1],true},{9,grouped_actual[2],true}}));
  const auto& d = candidate.measurements().back().diagnostics;
  if (!d.register_spill_stats || d.subgroup_size != 8 || !d.registers ||
      d.spills || d.fills)
    test_require(false, "SLM horizontal down requires SIMD8 and zero spills/fills");
  for (uint32_t active : {m,m-1,0u}) {
    step.data<uint32_t>()[0] = active == m ? 23 : 17;
    step.data<uint32_t>()[1] = active;
    for (uint32_t b = 0; b < branches; ++b) {
      std::fill_n(expected[b].data<float>(),count+guards,canary);
      std::fill_n(actual[b].data<float>(),count+guards,canary);
      std::fill_n(grouped_actual[b].data<float>(),count+guards,canary);
    }
    test_ok(baseline.run()); test_ok(candidate.run()); test_ok(grouped.run());
    for (uint32_t b = 0; b < branches; ++b) {
      for (size_t i = 0; i < count; ++i)
        if (!std::isfinite(actual[b].data<float>()[i]))
          test_require(false, "horizontal down mismatch M="+std::to_string(m)+
              " H="+std::to_string(h)+" R="+std::to_string(rank)+
              " branch="+std::to_string(b)+" index="+std::to_string(i));
      test_ok(require_kernel_accuracy("SLM loop down independent FP64",
          test_value(kernel_max_error({actual[b].data<float>(),count},cpu[b])),2e-5f));
      test_ok(require_kernel_accuracy("grouped non-SLM loop down independent FP64",
          test_value(kernel_max_error({grouped_actual[b].data<float>(),count},cpu[b])),2e-5f));
      const std::array<std::pair<const Buffer*,std::string_view>,3> outputs{
          std::pair{&expected[b],"baseline"},std::pair{&actual[b],"SLM"},
          std::pair{&grouped_actual[b],"grouped non-SLM"}};
      for (const auto& [output,label] : outputs)
        if (!std::all_of(output->data<float>()+count,output->data<float>()+count+guards,
                         [](float v) { return v == canary; }))
          test_require(false, "horizontal down "+std::string(label)+" output canary overwritten M="+
              std::to_string(m)+" H="+std::to_string(h)+" R="+std::to_string(rank)+
              " branch="+std::to_string(b));
    }
  }
  return d.registers;
}

double dispatch_us(KernelBatch& batch) {
  test_ok(batch.run(true));
  const auto profile=test_value(batch.profile());
  test_require(profile.entries.size()==1,"loop benchmark expected one profiled dispatch");
  return profile.entries.front().gpu_ms*1000.0;
}
double percentile(std::vector<double> samples,double p) {
  std::ranges::sort(samples);
  const size_t index=p<=0.0?0:std::min(samples.size()-1,size_t(std::ceil(p*double(samples.size()))-1.0));
  return samples[index];
}
void report_pair(std::string_view label,const std::vector<double>& baseline,
                 const std::vector<double>& candidate) {
  std::vector<double> ratios;
  for(size_t i=0;i<baseline.size();++i) ratios.push_back(baseline[i]/candidate[i]);
  std::cout<<label<<" subgroup=8 warm_cache_us baseline[min/med/p95]="
      <<std::fixed<<std::setprecision(3)<<percentile(baseline,0.0)<<"/"<<percentile(baseline,0.5)
      <<"/"<<percentile(baseline,0.95)<<" candidate[min/med/p95]="
      <<percentile(candidate,0.0)<<"/"<<percentile(candidate,0.5)<<"/"<<percentile(candidate,0.95)
      <<" paired_speedup_median="<<percentile(ratios,0.5)<<'\n';
}
void timed_pair(KernelBatch& baseline,KernelBatch& candidate,std::string_view label) {
  const auto validate=[&](const KernelBatch& batch,std::string_view arm) {
    const auto& d=batch.measurements().front().diagnostics;
    if(!d.register_spill_stats || d.subgroup_size!=8 || !d.registers || d.spills || d.fills)
      test_require(false,std::string(label)+" "+std::string(arm)+" pipeline is not valid SIMD8/no-spill");
  };
  validate(baseline,"baseline");validate(candidate,"candidate");
  const auto& old_d=baseline.measurements().front().diagnostics;
  const auto& new_d=candidate.measurements().front().diagnostics;
  std::cout<<label<<" resources subgroup=8 baseline_grf="<<old_d.registers
      <<" candidate_grf="<<new_d.registers<<" candidate_slm_bytes="<<new_d.slm_bytes<<'\n';
  constexpr uint32_t warmups=5,samples=30;
  for(uint32_t i=0;i<warmups;++i) {
    if(i&1u) { (void)dispatch_us(candidate); (void)dispatch_us(baseline); }
    else { (void)dispatch_us(baseline); (void)dispatch_us(candidate); }
  }
  std::vector<double> old_times,new_times;
  old_times.reserve(samples);new_times.reserve(samples);
  for(uint32_t i=0;i<samples;++i) {
    if(i&1u) { new_times.push_back(dispatch_us(candidate));old_times.push_back(dispatch_us(baseline)); }
    else { old_times.push_back(dispatch_us(baseline));new_times.push_back(dispatch_us(candidate)); }
  }
  report_pair(label,old_times,new_times);
}
}

bool run_loop_down_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t registers = 0;
  for (uint32_t m : {1u,4u,8u,64u})
    for (auto [h,rank] : {std::array{4u,1u},std::array{68u,7u},
                          std::array{160u,65u},std::array{2304u,64u}})
      registers = std::max(registers,check_case(ctx,m,h,rank));
  std::cout << "PASS SIMD8 horizontal loop down: FP64, distinct branches, rank tails, "
               "padded rows, extra workgroups and canaries; max GRFs=" << registers << '\n';
  return true;
}

bool run_loop_down_benchmark() {
  constexpr uint32_t m=1,h=2304,rank=64;
  auto ctx=test_value(VkDeviceContext::create());
  const auto message_values=fixture(size_t(m)*4*h,29);
  auto messages=test_value(kernel_upload<float>(ctx,message_values));
  std::array<Values,branches> x_values,weight_values;
  std::array<Buffer,branches> x,weight,old_output,new_output,grouped_output;
  for(uint32_t b=0;b<branches;++b) {
    x_values[b]=fixture(size_t(m)*h,3+b*7);
    weight_values[b]=fixture(size_t(2)*h*rank,11+b*3,0.016f);
    x[b]=test_value(kernel_upload<float>(ctx,x_values[b]));
    weight[b]=test_value(kernel_upload<float>(ctx,weight_values[b]));
    old_output[b]=test_value(kernel_buffer(ctx,size_t(m)*rank*sizeof(float)));
    new_output[b]=test_value(kernel_buffer(ctx,size_t(m)*rank*sizeof(float)));
    grouped_output[b]=test_value(kernel_buffer(ctx,size_t(m)*rank*sizeof(float)));
  }
  auto grouped_old=test_value(KernelBatch::create(ctx)),grouped_new=test_value(KernelBatch::create(ctx));
  test_ok(grouped_old.add("grouped baseline","loop_down_grouped",{m,h,rank,4,0},
      {(rank+INKLING_LOOP_DECODE_ROWS-1)/INKLING_LOOP_DECODE_ROWS,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,old_output[0],true}}));
  const uint32_t groups=(rank+INKLING_LOOP_SLM_ROWS-1)/INKLING_LOOP_SLM_ROWS;
  test_ok(grouped_new.add("grouped tiled SLM","loop_down_grouped_slm",{m,h,rank,4,0},{groups,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,new_output[0],true}}));
  test_ok(grouped_old.prepare());test_ok(grouped_new.prepare());
  auto qkv_old=test_value(KernelBatch::create(ctx)),qkv_new=test_value(KernelBatch::create(ctx));
  test_ok(qkv_old.add("QKV baseline","loop_down_qkv",{m,h,rank,1,0},{branches*rank,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,old_output[0],true},
       {4,x[1]},{5,x[2]},{6,weight[1]},{7,weight[2]},
       {8,old_output[1],true},{9,old_output[2],true}}));
  const uint32_t row_groups=(rank+INKLING_LOOP_DECODE_ROWS-1)/INKLING_LOOP_DECODE_ROWS;
  auto qkv_grouped=test_value(KernelBatch::create(ctx));
  test_ok(qkv_grouped.add("QKV grouped without SLM","loop_down_qkv_grouped",{m,h,rank,1,0},
      {branches*row_groups,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,grouped_output[0],true},
       {4,x[1]},{5,x[2]},{6,weight[1]},{7,weight[2]},
       {8,grouped_output[1],true},{9,grouped_output[2],true}}));
  test_ok(qkv_new.add("QKV tiled SLM","loop_down_qkv_slm",{m,h,rank,1,0},{branches*groups,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,new_output[0],true},
       {4,x[1]},{5,x[2]},{6,weight[1]},{7,weight[2]},
       {8,new_output[1],true},{9,new_output[2],true}}));
  test_ok(qkv_old.prepare());test_ok(qkv_grouped.prepare());test_ok(qkv_new.prepare());
  std::cout<<"loop_down benchmark M=1 H=2304 RANK=64 warmups=5 samples=30 paired=AB/BA\n";
  timed_pair(grouped_old,grouped_new,"grouped");
  timed_pair(qkv_old,qkv_grouped,"qkv-grouped-no-slm");
  timed_pair(qkv_grouped,qkv_new,"qkv-tiled-slm-vs-no-slm");
  return true;
}

bool run_loop_down_counter_profile() {
  constexpr uint32_t m=1,h=2304,rank=64;
  auto ctx=test_value(VkDeviceContext::create(false,true));
  const auto message_values=fixture(size_t(m)*4*h,29);
  auto messages=test_value(kernel_upload<float>(ctx,message_values));
  std::array<Buffer,branches> x,weight,out_old,out_grouped,out_slm;
  for(uint32_t b=0;b<branches;++b) {
    auto xv=fixture(size_t(m)*h,3+b*7),wv=fixture(size_t(2)*h*rank,11+b*3,0.016f);
    x[b]=test_value(kernel_upload<float>(ctx,xv));
    weight[b]=test_value(kernel_upload<float>(ctx,wv));
    out_old[b]=test_value(kernel_buffer(ctx,size_t(rank)*sizeof(float)));
    out_grouped[b]=test_value(kernel_buffer(ctx,size_t(rank)*sizeof(float)));
    out_slm[b]=test_value(kernel_buffer(ctx,size_t(rank)*sizeof(float)));
  }
  const uint32_t row_groups=(rank+INKLING_LOOP_DECODE_ROWS-1)/INKLING_LOOP_DECODE_ROWS;
  auto old=test_value(KernelBatch::create(ctx)),grouped=test_value(KernelBatch::create(ctx));
  auto slm=test_value(KernelBatch::create(ctx));
  test_ok(old.add("QKV baseline","loop_down_qkv",{m,h,rank,1,0},{branches*rank,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,out_old[0],true},{4,x[1]},{5,x[2]},
       {6,weight[1]},{7,weight[2]},{8,out_old[1],true},{9,out_old[2],true}}));
  test_ok(grouped.add("QKV grouped without SLM","loop_down_qkv_grouped",{m,h,rank,1,0},
      {branches*row_groups,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,out_grouped[0],true},{4,x[1]},{5,x[2]},
       {6,weight[1]},{7,weight[2]},{8,out_grouped[1],true},{9,out_grouped[2],true}}));
  const uint32_t slm_groups=(rank+INKLING_LOOP_SLM_ROWS-1)/INKLING_LOOP_SLM_ROWS;
  test_ok(slm.add("QKV tiled SLM","loop_down_qkv_slm",{m,h,rank,1,0},{branches*slm_groups,m,1},
      {{0,x[0]},{1,messages},{2,weight[0]},{3,out_slm[0],true},{4,x[1]},{5,x[2]},
       {6,weight[1]},{7,weight[2]},{8,out_slm[1],true},{9,out_slm[2],true}}));
  test_ok(old.prepare());test_ok(grouped.prepare());test_ok(slm.prepare());
  const auto& catalog=ctx.cache_counter_catalog();
  test_require(!catalog.groups.empty(),"Arc cache counters are unavailable");
  std::cout<<"QKV diagnostic counters M=1 H=2304 RANK=64, separate from timing run\n";
  for(uint32_t group=0;group<catalog.groups.size();++group) {
    test_ok(ctx.set_cache_counter_group(group));
    for(auto [name,batch] : std::array<std::pair<std::string_view,KernelBatch*>,3>{
          std::pair{"baseline",&old},std::pair{"grouped-no-SLM",&grouped},std::pair{"grouped-SLM",&slm}}) {
      test_ok(batch->run());
      test_ok(batch->run(true));
      const auto profile=test_value(batch->profile());
      test_require(profile.entries.size()==1,"counter profile lost its dispatch");
      std::cout<<"group="<<group<<" arm="<<name;
      for(const auto& counter:profile.entries.front().cache_counters)
        std::cout<<' '<<counter.counter.name<<'='<<counter.value;
      std::cout<<'\n';
    }
  }
  test_ok(ctx.set_cache_counter_group({}));
  return true;
}
}
