#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include "vk_subgroup.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <numeric>
#include <stdfloat>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_moe_supported() || !require_kernel_subgroup(ctx.subgroup_support(),16,true)) return 77;
  std::vector<uint16_t> inputs(256);
  for (uint32_t i=0;i<256;++i)
    inputs[i]=std::bit_cast<uint16_t>(static_cast<std::float16_t>(float(i%128+1)));
  std::vector<float> initial(64);
  std::iota(initial.begin(),initial.end(),1.f);
  auto x=test_value(kernel_upload<uint16_t>(ctx,inputs));
  auto c=test_value(kernel_upload<float>(ctx,initial));
  constexpr uint32_t values=64+16*64,guard=16;
  auto y=test_value(kernel_upload<float>(ctx,std::vector<float>(values+guard,1234.f)));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("SG16 matrix fragment map","xmx_decode_fragment_map16",{1,16,8,1,0,true,8},
      {1,1,1},{{0,x},{1,c},{2,y,true}}));
  test_ok(batch.prepare());test_ok(batch.run());
  const auto& d=batch.measurements()[0].diagnostics;
  test_require(d.subgroup_size==16 && !d.spills && !d.fills,"SG16 probe compiled with wrong subgroup or spilled");
  const float* output=y.data<float>();
  for (uint32_t row=0;row<8;++row) for (uint32_t col=0;col<8;++col) {
    double expected=initial[row*8+col];
    for (uint32_t k=0;k<16;++k) expected+=double(row*16+k+1)*double(k*8+col+1);
    test_require(std::isfinite(output[row*8+col]) && output[row*8+col]==expected,
        "SG16 cooperative product disagrees with independent CPU matrix multiplication");
  }
  std::array<std::array<uint32_t,128>,3> coverage{};
  for (uint32_t lane=0;lane<16;++lane) {
    const uint32_t at=64+lane*64;
    test_require(output[at]==8 && output[at+1]==8 && output[at+2]==4,"unexpected SG16 fragment lengths");
    const std::array offsets{4u,20u,36u},lengths{8u,8u,4u};
    for (uint32_t matrix=0;matrix<3;++matrix) {
      std::cout<<"lane="<<lane<<" matrix="<<"ABC"[matrix]<<" indices=";
      for (uint32_t i=0;i<lengths[matrix];++i) {
        const float index=output[at+offsets[matrix]+i];
        const uint32_t maximum=matrix==2?64:128;
        test_require(std::isfinite(index) && index>=1 && index<=float(maximum) && std::floor(index)==index,
            "matrix fragment index out of bounds");
        ++coverage[matrix][uint32_t(index)-1];
        std::cout<<uint32_t(index)-1<<',';
      }
      std::cout<<'\n';
    }
  }
  for (uint32_t matrix=0;matrix<3;++matrix)
    for (uint32_t i=0;i<(matrix==2?64u:128u);++i)
      test_require(coverage[matrix][i]==1,"fragment mapping omitted or repeated a matrix element");
  for (uint32_t i=values;i<values+guard;++i) test_require(output[i]==1234.f,"fragment probe overwrote guard");
  test_ok(ctx.validation_status());
  std::cout<<"SG16 FP16 8x8x16 product_and_bijection=PASS grf="<<d.registers<<'\n';
}
