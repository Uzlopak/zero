#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <iostream>
#include <numeric>

namespace zero {
namespace {
constexpr uint32_t h=2304,k=1152,e=16,top=8,guard=17;
constexpr float canary=-713.25f;
std::vector<uint8_t> matrix(uint32_t rows,uint32_t columns,uint32_t seed) {
  std::vector<uint8_t> raw(size_t(e)*rows*(columns/32)*34);
  constexpr std::array<uint16_t,4> scales{0x1400,0x1800,0x9400,0x1a00};
  for (size_t block=0;block<raw.size()/34;++block) {
    const auto scale=scales[(block+seed)%scales.size()];
    raw[block*34]=uint8_t(scale);raw[block*34+1]=uint8_t(scale>>8);
    for (uint32_t j=0;j<32;++j) raw[block*34+2+j]=uint8_t(block*53+j*37+seed);
  }
  return raw;
}
[[nodiscard]] Result<float> dot(std::span<const uint8_t> raw,size_t row,std::span<const float> x) {
  return q8_dot_row(raw.subspan(row*(x.size()/32)*34,(x.size()/32)*34),x);
}
[[nodiscard]] Status cpu_spot(std::span<const uint8_t> gate,std::span<const uint8_t> down,
    std::span<const float> x,std::span<const float> actual) {
  std::vector<float> activation(k);
  float denominator=0;for (uint32_t rank=0;rank<top;++rank) denominator+=float(1./(1.+std::exp(-double(top-rank))));
  std::array<float,3> expected{};
  constexpr std::array<uint32_t,3> channels{0,17,h-1};
  for (uint32_t expert=0;expert<top;++expert) {
    const float weight=float(1./(1.+std::exp(-double(top-expert))))/(denominator+1e-20f);
    for (uint32_t i=0;i<k;++i) {
      ZERO_ASSIGN(g,dot(gate,size_t(expert)*2*k+i,x));
      ZERO_ASSIGN(u,dot(gate,size_t(expert)*2*k+k+i,x));
      activation[i]=(0.7f*std::tanh(g/0.7f)*float(1./(1.+std::exp(-double(g)))))*(1.25f*std::tanh(u/1.25f));
    }
    for (uint32_t i=0;i<channels.size();++i) {
      ZERO_ASSIGN(value,dot(down,size_t(expert)*h+channels[i],activation));expected[i]+=value*weight;
    }
  }
  for (uint32_t i=0;i<channels.size();++i)
    if (!std::isfinite(actual[channels[i]]) || std::abs(actual[channels[i]]-expected[i])>2e-4f*(1+std::abs(expected[i])))
      return failure("Q8 operator differs from independent raw CPU sample",ErrorCode::validation);
  return {};
}
double median(std::vector<double> values) {
  std::ranges::sort(values);const auto n=values.size();return (values[(n-1)/2]+values[n/2])*0.5;
}
[[nodiscard]] Status run() {
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return failure("Q8 window benchmark requires supported XMX");
  std::cout<<"benchmark=q8_window scope=warm_synthetic_operator H="<<h<<" I="<<k<<" experts="<<e
      <<" top="<<top<<" warmup=2 balanced_rounds=24 timing=whole_batch_gpu no_per_dispatch_profiling=1\n";
  const ModelMoeSpec spec{h,k,e,top,0.7f,1.25f,1.f};
  const auto gate=matrix(2*k,h,3),down=matrix(h,k,7);
  std::vector<float> router(size_t(e)*h),bias(e),scales(e,1.f);
  for (uint32_t t=0;t<8;++t) for (uint32_t rank=0;rank<top;++rank) router[((t%2)*8+rank)*h+t]=float(top-rank);
  ZERO_ASSIGN(weights,ModelMoeWeights::create(ctx,spec,{gate,down,router,bias,scales,scales,true}));
  constexpr std::array<const char*,3> names{"vector","canonical","tokens"};
  for (uint32_t rows:{4u,8u}) {
    std::vector<float> input(size_t(rows)*h);
    ZERO_ASSIGN(x,kernel_upload<float>(ctx,input));
    ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array<uint32_t,20>{}));
    std::vector<ModelMoeScratch> scratch;std::vector<Buffer> output;std::vector<KernelBatch> batches;
    scratch.reserve(3);output.reserve(3);batches.reserve(3);
    for (uint32_t mode=0;mode<3;++mode) {
      const auto packing=mode==2?ModelMoeScratch::InputPacking::tokens:ModelMoeScratch::InputPacking::automatic;
      ZERO_ASSIGN(s,ModelMoeScratch::create(ctx,spec,rows,nullptr,mode!=0,packing));scratch.push_back(std::move(s));
      ZERO_ASSIGN(out,kernel_upload<float>(ctx,std::vector<float>(rows*h+guard,canary)));output.push_back(std::move(out));
      ZERO_ASSIGN(batch,KernelBatch::create(ctx));batches.push_back(std::move(batch));
      ZERO_CHECK(weights.record(batches.back(),x,output.back(),scratch.back(),&step));ZERO_CHECK(batches.back().prepare());
      ZERO_ASSIGN(graph,batches.back().recorded_graph());
      for (const auto& d:graph->dispatches) if (d.shader.ends_with("_q8_pack")) {
        if (!d.grfs || *d.grfs>64 || d.spills!=0 || d.fills!=0) return failure("Q8 benchmark resource gate failed");
        std::cout<<"resource rows="<<rows<<" mode="<<names[mode]<<" shader="<<d.shader<<" GRF="<<*d.grfs<<" spills=0 fills=0\n";
      }
    }
    for (uint32_t active:{1u,2u,3u,4u,8u}) for (bool shared:{false,true}) {
      if (active>rows) continue;
      step.data<uint32_t>()[1]=active;
      for (uint32_t t=0;t<rows;++t) {
        for (uint32_t i=0;i<h;++i) input[t*h+i]=i<8?0.f:float(int((i*19+t*7)%61)-30)/127.f;
        input[t*h+(shared?0:t)]=1.f;
      }
      std::ranges::copy(input,x.data<float>());
      for (uint32_t mode=0;mode<3;++mode) {
        std::fill_n(output[mode].data<float>(),rows*h+guard,canary);
        ZERO_CHECK(batches[mode].run());ZERO_CHECK(batches[mode].run());
        ZERO_CHECK(cpu_spot(gate,down,std::span(input).first(h),{output[mode].data<float>(),h}));
        for (size_t i=0;i<size_t(active)*h;++i) {
          const float reference=output[0].data<float>()[i],value=output[mode].data<float>()[i];
          if (!std::isfinite(value) || std::abs(value-reference)>2e-4f*(1+std::abs(reference))) return failure("Q8 variant changed output");
        }
        for (size_t i=size_t(active)*h;i<size_t(rows)*h+guard;++i)
          if (output[mode].data<float>()[i]!=canary) return failure("Q8 variant wrote inactive output/guard");
      }
      std::array<std::vector<double>,3> times,ratios;
      for (uint32_t round=0;round<24;++round) {
        std::array<double,3> sample{};
        for (uint32_t index=0;index<3;++index) {
          const uint32_t mode=round%2?2-index:index;
          ZERO_CHECK(batches[mode].run());ZERO_ASSIGN(time,batches[mode].timings());
          if (!(time.total_ms>0) || !std::isfinite(time.total_ms)) return failure("invalid Q8 operator GPU duration");
          sample[mode]=time.total_ms;
          times[mode].push_back(sample[mode]);
          std::cout<<"sample rows="<<rows<<" active="<<active<<" shared="<<shared<<" round="<<round<<" mode="<<names[mode]<<" gpu_ms="<<sample[mode]<<'\n';
        }
        for (uint32_t mode=0;mode<3;++mode) ratios[mode].push_back(sample[mode]/sample[0]);
      }
      for (uint32_t mode=0;mode<3;++mode) std::cout<<"result rows="<<rows<<" active="<<active<<" shared="<<shared<<" mode="<<names[mode]
          <<" median_gpu_ms="<<median(times[mode])<<" median_paired_ratio="<<median(ratios[mode])<<" samples=24\n";
    }
  }
  return {};
}
}
}
int main() {const auto status=zero::run();if(status)return 0;std::cerr<<status.error().message<<'\n';return 1;}
