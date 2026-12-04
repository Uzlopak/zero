#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <numeric>

namespace zero {
namespace {
void check(VkDeviceContext& ctx,uint32_t rows) {
  constexpr uint32_t h=2304,e=128,top=8,guard=11;
  constexpr uint32_t groups=e/(INKLING_ROUTER_FUSED_LOCAL_SIZE/8);
  std::vector<float> raw(e*h),x(rows*h),bias(e);
  std::vector<uint16_t> packed(e*h);
  auto input=test_value(kernel_buffer(ctx,x.size()*4));
  auto router=test_value(kernel_buffer(ctx,packed.size()*2));
  auto bb=test_value(kernel_buffer(ctx,e*4));
  auto old_logits=test_value(kernel_buffer(ctx,rows*e*4));
  auto logits=test_value(kernel_buffer(ctx,rows*e*4));
  auto old_routes=test_value(kernel_buffer(ctx,(rows*top+guard)*sizeof(ModelMoeRoute)));
  auto routes=test_value(kernel_buffer(ctx,(rows*top+guard)*sizeof(ModelMoeRoute)));
  auto params=test_value(kernel_upload<float>(ctx,std::array{1.f,1.f,8.f}));
  auto active=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
  auto error=test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  auto old_error=test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  std::vector<uint32_t> initial(rows,UINT32_MAX-(groups-1u));
  auto arrivals=test_value(kernel_upload<uint32_t>(ctx,initial));
  const PipelineSpec spec{rows,h,64,e,1};
  auto split=test_value(KernelBatch::create(ctx));
  test_ok(split.add("projection","inkling_router_bf16",spec,{8,rows,1},
      {{0,input},{2,router},{7,old_logits,true},{10,active}}));
  test_ok(split.add("selection","inkling_route_top8",spec,{rows,1,1},
      {{0,old_error,true},{1,bb},{7,old_logits},{8,params},{9,old_routes,true},{10,active}}));
  auto fused=test_value(KernelBatch::create(ctx));
  test_ok(fused.add("fused BF16 router","inkling_router_top8_bf16",spec,{groups,rows,1},
      {{0,input},{1,bb},{2,router},{3,error,true},{7,logits,true},{8,params},
       {9,routes,true},{10,active},{11,arrivals,true}}));
  for(uint32_t mode=0;mode<4;++mode) {
    for(uint32_t expert=0;expert<e;++expert) {
      bias[expert]=mode==0?float(expert)*0.01f:0.f;
      for(uint32_t k=0;k<h;++k) {
        const float value=mode==0?float(int((expert+3*k)%9)-4)*0x1p-10f:
            (mode==1 && k==0?-20.f:0.f);
        raw[expert*h+k]=value;
        packed[expert*h+k]=uint16_t(std::bit_cast<uint32_t>(value)>>16);
      }
    }
    for(uint32_t token=0;token<rows;++token) for(uint32_t k=0;k<h;++k)
      x[token*h+k]=mode==0?float(int((k+token)%7)-3)*0.125f:(k==0?1.f:0.f);
    if(mode==3) for(uint32_t token=0;token<rows;++token)x[token*h]=NAN;
    std::memcpy(input.mapped(),x.data(),x.size()*4);
    std::memcpy(router.mapped(),packed.data(),packed.size()*2);
    std::memcpy(bb.mapped(),bias.data(),bias.size()*4);
    for(uint32_t live=0;live<=rows;++live) {
      active.data<uint32_t>()[1]=live;
      const std::vector<uint32_t> previous(arrivals.data<uint32_t>(),arrivals.data<uint32_t>()+rows);
      std::fill_n(logits.data<float>(),rows*e,1234.f);
      std::fill_n(old_logits.data<float>(),rows*e,1234.f);
      std::fill_n(routes.data<ModelMoeRoute>(),rows*top+guard,ModelMoeRoute{42,1234.f});
      std::fill_n(old_routes.data<ModelMoeRoute>(),rows*top+guard,ModelMoeRoute{42,1234.f});
      error.data<uint32_t>()[0]=old_error.data<uint32_t>()[0]=0;
      test_ok(split.run());test_ok(fused.run());
      test_require(error.data<uint32_t>()[0]==uint32_t(mode==3 && live>0),"fused nonfinite error flag");
      test_require(error.data<uint32_t>()[0]==old_error.data<uint32_t>()[0],"split error flag parity");
      for(uint32_t token=0;token<rows;++token) {
        test_require(arrivals.data<uint32_t>()[token]==previous[token]+(token<live && groups>1?groups:0u),"arrival wrap/replay/inactive epoch");
        std::array<double,e> probability{};
        std::array<uint32_t,e> order{};std::iota(order.begin(),order.end(),0u);
        for(uint32_t expert=0;expert<e;++expert) {
          double dot=0;
          for(uint32_t k=0;k<h;++k)dot+=double(x[token*h+k])*raw[expert*h+k];
          probability[expert]=1./(1.+std::exp(-dot));
          const float a=logits.data<float>()[token*e+expert],b=old_logits.data<float>()[token*e+expert];
          test_require((std::isnan(a)&&std::isnan(b)) || a==b,"fused dot/reduction differs from split");
          if(token>=live)test_require(a==1234.f,"inactive logit overwritten");
        }
        if(mode!=3)std::stable_sort(order.begin(),order.end(),[&](uint32_t a,uint32_t b){return probability[a]+bias[a]>probability[b]+bias[b];});
        double sum=0;for(uint32_t slot=0;slot<top;++slot)sum+=probability[order[slot]];
        for(uint32_t slot=0;slot<top;++slot) {
          const auto a=routes.data<ModelMoeRoute>()[token*top+slot],b=old_routes.data<ModelMoeRoute>()[token*top+slot];
          test_require(a.expert==b.expert && ((std::isnan(a.weight)&&std::isnan(b.weight)) || a.weight==b.weight),"split selection/weight parity");
          if(token>=live)test_require(a.expert==UINT32_MAX && a.weight==0,"inactive routes not cleared");
          else {
            test_require(a.expert==order[slot],"independent stable top8 reference");
            if(mode!=3)test_require(test_fp32_close(a.weight,float(probability[order[slot]]/(sum+1e-20)*8)),"independent additive-epsilon reference");
          }
        }
      }
      for(uint32_t j=rows*top;j<rows*top+guard;++j)
        test_require(routes.data<ModelMoeRoute>()[j].expert==42 && routes.data<ModelMoeRoute>()[j].weight==1234.f,"route guard overwritten");
    }
  }
  for(const auto& d:test_value(fused.recorded_graph())->dispatches)
    test_require(d.subgroup==8 && d.grfs && *d.grfs<=64 && d.spills==0 && d.fills==0,"fused router resource budget");
}
}
}
int main() {
  auto ctx=zero::test_value(zero::VkDeviceContext::create(false));
  zero::check(ctx,4);zero::check(ctx,8);
  std::cout<<"PASS BF16 fused router, independent oracle, split parity, wrap, replay, tails and guards\n";
}
