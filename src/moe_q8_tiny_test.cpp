#include "model_moe_pack.hpp"
#include "model_moe.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  constexpr uint32_t width=64,capacity=4,packed_rows=8;
  std::array<uint8_t,width*68> raw{};
  for (uint32_t row=0;row<width;++row) {
    const int coefficient=(row&1u)?-int(row%7+1):int(row%7+1);
    for (uint32_t block=0;block<2;++block) {
      const uint16_t scale=block?0x6800u:0x6400u; // Original K32 scales 2048 and 1024.
      const uint32_t offset=row*68+block*34;
      raw[offset]=uint8_t(scale);raw[offset+1]=uint8_t(scale>>8);
      std::fill_n(raw.data()+offset+2,32,uint8_t(coefficient));
    }
  }
  auto weights=test_value(kernel_buffer(ctx,raw.size()));
  pack_xmx_q8(raw,weights.data<uint8_t>(),width,1,1,false);
  std::array<uint16_t,3*packed_rows*width> planes{};
  for (uint32_t token=0;token<2;++token) for (uint32_t i=0;i<width;++i) {
    // High and middle cancel within each K16. Only the low plane remains:
    // mixing matrix rows, losing a plane or merging K32 scales is observable.
    const uint16_t sign=(i&1u)?0x8000u:0u;
    planes[token*width+i]=uint16_t((token?0x4000u:0x3c00u)|sign);
    planes[packed_rows*width+token*width+i]=uint16_t((token?0x3c00u:0x3800u)|sign);
    planes[2*packed_rows*width+token*width+i]=token?0xb800u:0x3c00u;
  }
  auto input=test_value(kernel_upload<uint16_t>(ctx,planes));
  auto flags=test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,3*capacity>{}));
  auto routes=test_value(kernel_upload<ModelMoeRoute>(ctx,std::array<ModelMoeRoute,capacity>{{{0,1},{0,2},{UINT32_MAX,0},{UINT32_MAX,0}}}));
  auto scales=test_value(kernel_upload<float>(ctx,std::array{1.f}));
  std::array<uint32_t,14> jobs{};jobs[0]=1;jobs[2]=2;jobs[3]=0;jobs[4]=(1u<<16u)|1u;
  auto compact=test_value(kernel_upload<uint32_t>(ctx,jobs));
  auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(capacity*width+17,1234.f)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("Q8 tiny low-plane oracle","inkling_moe_prefill2_down_q8_pack",
      {8,width,width,1,(capacity<<INKLING_MOE_PREFILL_ROWS_SHIFT)|1u},{1,1,1},
      {{1,weights},{5,output,true},{6,input},{7,compact},{9,routes},{10,flags},{11,scales}}));
  for (uint32_t count:{1u,2u,1u}) {
    compact.data<uint32_t>()[2]=count;
    std::fill_n(output.data<float>(),capacity*width+17,1234.f);
    test_ok(batch.run());
    for (uint32_t token=0;token<count;++token) for (uint32_t row=0;row<width;++row) {
      const int coefficient=(row&1u)?-int(row%7+1):int(row%7+1);
      // Independent raw-format arithmetic: 32 coefficients at each original
      // K32 scale, low-plane factor 2^-24 and this route's final weight.
      const float expected=float(coefficient)*32.f*(1024.f+2048.f)*0x1p-24f*(token?-1.f:1.f);
      test_require(output.data<float>()[token*width+row]==expected,"tiny Q8 matrix lost a plane or K32 scale");
    }
    for (size_t i=count*width;i<capacity*width+17;++i)
      test_require(output.data<float>()[i]==1234.f,"tiny Q8 wrote a padded row/guard");
  }
  const auto* graph=test_value(batch.recorded_graph());
  for (const auto& d:graph->dispatches)
    test_require(d.grfs && *d.grfs<=64 && d.spills==0 && d.fills==0 && d.subgroup==8,"tiny Q8 resource gate");
  std::cout<<"PASS independent Q8 tiny cancellation, K32 scales, low plane and inactive guards\n";
}
