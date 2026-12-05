#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include "dispatch_analytics.hpp"
#include "source_identity.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <chrono>
#include <filesystem>
#include <fstream>

namespace zero {
namespace {
double median(std::vector<double> v) {std::ranges::sort(v);return (v[11]+v[12])*0.5;}
[[nodiscard]] Status export_profiles(std::span<KernelBatch> batches,VkDeviceContext& ctx,uint32_t rows,
                       uint32_t active,std::string_view directory) {
  std::array<std::vector<GraphTimingSample>,2> samples;
  CaptureMetadata metadata;
  metadata.revision=ZERO_SOURCE_REVISION;metadata.working_tree=ZERO_SOURCE_TREE;
  metadata.device=ctx.properties().deviceName;metadata.mode="decode";
  metadata.workload_id="bf16-router-h2304-e128-m"+std::to_string(rows)+"-active"+std::to_string(active);
  metadata.timing_scope="Synthetic router only; timestamp profiles separate from throughput; 8 balanced pairs; no cache/OA counters; no emitted-token throughput";
  metadata.hardware_reference="Arc 140T; runtime occupancy and DRAM bandwidth not measured";
  metadata.warmup_samples=2;metadata.active_batches={active};
  for(uint32_t round=0;round<8;++round) for(uint32_t index=0;index<2;++index) {
    const uint32_t mode=round%2?1-index:index;
    const auto started=std::chrono::steady_clock::now();
    ZERO_CHECK(batches[mode].run(true));
    const double wall=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-started).count();
    ZERO_ASSIGN(profile,batches[mode].profile());ZERO_ASSIGN(identity,graph_identity(*profile.graph));
    GraphTimingSample sample;
    sample.graph_id=identity;sample.workload_id=metadata.workload_id;sample.wall_ms=wall;
    sample.gpu_pass_us={profile.total_ms*1000};sample.timestamp_resolution_us=profile.timestamp_resolution_us;
    for(const auto& entry:profile.entries)
      sample.entries.push_back({entry.dispatch,0,entry.start_ms*1000,entry.gpu_ms*1000,entry.runtime_grid,{},entry.cache_counters});
    samples[mode].push_back(std::move(sample));
  }
  for(uint32_t mode=0;mode<2;++mode) {
    ZERO_ASSIGN(graph,batches[mode].recorded_graph());
    AnalyticsOptions options;options.threshold_provenance="Display thresholds; experimental register budget 64 GRFs";
    ZERO_ASSIGN(analytics,analyze_dispatches(*graph,metadata,samples[mode],options));
    ZERO_ASSIGN(text,graph->mermaid(std::array{0u},&analytics));
    const auto path=std::filesystem::path(directory)/("router_m"+std::to_string(rows)+"_active"+
        std::to_string(active)+(mode?"_fused.mmd":"_control.mmd"));
    std::ofstream output(path);if(!output)return failure("cannot open router diagram",ErrorCode::io);
    output<<text;output.close();if(!output)return failure("cannot write router diagram",ErrorCode::io);
    std::cout<<"profile file="<<path<<" gpu_us="<<analytics.gpu_pass_us.mean
        <<" dispatch_us="<<analytics.dispatch_sum_us.mean<<" positive_gaps_us="<<analytics.positive_gaps_us.mean
        <<" barriers="<<batches[mode].compute_barriers()<<'\n';
  }
  return {};
}
[[nodiscard]] Status run(std::string_view diagrams) {
  if(!diagrams.empty()) {
    std::error_code error;std::filesystem::create_directories(diagrams,error);
    if(error)return failure("cannot create router diagram directory",ErrorCode::io);
  }
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  constexpr uint32_t h=2304,e=128;
  std::vector<uint16_t> w(e*h);
  for(uint32_t i=0;i<w.size();++i)w[i]=uint16_t(std::bit_cast<uint32_t>(float(int((i*17)%61)-30)*0x1p-10f)>>16);
  ZERO_ASSIGN(router,kernel_upload<uint16_t>(ctx,w));
  ZERO_ASSIGN(bias,kernel_upload<float>(ctx,std::vector<float>(e,0)));
  ZERO_ASSIGN(params,kernel_upload<float>(ctx,std::array{1.f,1.f,8.f}));
  ZERO_ASSIGN(error,kernel_upload<uint32_t>(ctx,std::array{0u}));
  std::cout<<"scope=warm BF16 router+Top8 H2304 E128; alternating paired order; 2 warmups; 24 rounds; no cache eviction\n";
  for(uint32_t rows:{4u,8u}) {
    std::vector<float> x(rows*h);for(uint32_t i=0;i<x.size();++i)x[i]=float(int((i*13)%31)-15)*0.125f;
    ZERO_ASSIGN(input,kernel_upload<float>(ctx,x));
    ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
    ZERO_ASSIGN(arrivals,kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(rows,0)));
    std::vector<Buffer> logits,routes;std::vector<KernelBatch> batches;
    for(uint32_t mode=0;mode<2;++mode) {
      ZERO_ASSIGN(l,kernel_buffer(ctx,rows*e*4));logits.push_back(std::move(l));
      ZERO_ASSIGN(r,kernel_buffer(ctx,rows*8*sizeof(ModelMoeRoute)));routes.push_back(std::move(r));
      ZERO_ASSIGN(batch,KernelBatch::create(ctx));
      ZERO_CHECK(batch.set_scope({"BF16 router + Top8"}));
      const PipelineSpec spec{rows,h,64,e,1};
      if(mode==0) {
        ZERO_CHECK(batch.add("projection","inkling_router_bf16",spec,{8,rows,1},
            {{0,input},{2,router},{7,logits.back(),true},{10,step}}));
        ZERO_CHECK(batch.add("selection","inkling_route_top8",spec,{rows,1,1},
            {{0,error,true},{1,bias},{7,logits.back()},{8,params},{9,routes.back(),true},{10,step}}));
      } else ZERO_CHECK(batch.add("fused","inkling_router_top8_bf16",spec,{e/(INKLING_ROUTER_FUSED_LOCAL_SIZE/8),rows,1},
          {{0,input},{1,bias},{2,router},{3,error,true},{7,logits.back(),true},{8,params},
           {9,routes.back(),true},{10,step},{11,arrivals,true}}));
      ZERO_CHECK(batch.prepare());ZERO_ASSIGN(graph,batch.recorded_graph());
      for(const auto& d:graph->dispatches)std::cout<<"resource rows="<<rows<<" shader="<<d.shader<<" GRF="<<d.grfs.value_or(0)<<" spills="<<d.spills.value_or(UINT32_MAX)<<" fills="<<d.fills.value_or(UINT32_MAX)<<'\n';
      batches.push_back(std::move(batch));
    }
    for(uint32_t active:{1u,2u,3u,4u,8u}) {
      if(active>rows)continue;
      if(!diagrams.empty() && !((rows==4 && active==3) || (rows==8 && active==8)))continue;
      step.data<uint32_t>()[1]=active;
      for(uint32_t mode=0;mode<2;++mode) {ZERO_CHECK(batches[mode].run());ZERO_CHECK(batches[mode].run());}
      for(uint32_t j=0;j<rows*8;++j) {
        if(routes[0].data<ModelMoeRoute>()[j].expert!=routes[1].data<ModelMoeRoute>()[j].expert ||
            routes[0].data<ModelMoeRoute>()[j].weight!=routes[1].data<ModelMoeRoute>()[j].weight)
          return failure("benchmark split/fused route mismatch");
      }
      if(!diagrams.empty()) {ZERO_CHECK(export_profiles(batches,ctx,rows,active,diagrams));continue;}
      std::array<std::vector<double>,2> times;std::vector<double> ratios;
      for(uint32_t round=0;round<24;++round) {
        std::array<double,2> sample{};
        for(uint32_t index=0;index<2;++index) {
          uint32_t mode=round%2?1-index:index;
          ZERO_CHECK(batches[mode].run());ZERO_ASSIGN(t,batches[mode].timings());
          if(!(t.total_ms>0) || !std::isfinite(t.total_ms))return failure("invalid router duration");
          sample[mode]=t.total_ms;times[mode].push_back(t.total_ms);
          std::cout<<"sample rows="<<rows<<" active="<<active<<" round="<<round<<" mode="<<mode<<" gpu_ms="<<t.total_ms<<'\n';
        }
        ratios.push_back(sample[1]/sample[0]);
      }
      std::cout<<"result rows="<<rows<<" active="<<active<<" split_ms="<<median(times[0])<<" fused_ms="<<median(times[1])<<" paired_ratio="<<median(ratios)<<'\n';
    }
  }
  return {};
}
}
}
int main(int argc,char** argv) {
  if(argc>2) {std::cerr<<"usage: router_bf16_fused_bench [MERMAID_DIRECTORY]\n";return 2;}
  const auto status=zero::run(argc==2?argv[1]:"");
  if(status)return 0;
  std::cerr<<status.error().message<<'\n';
  return 1;
}
