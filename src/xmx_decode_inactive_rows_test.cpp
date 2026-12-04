#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <iostream>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t rows=3,k=32,n=8,guard=16;
  std::vector<float> input(rows*k);
  for (uint32_t row=0;row<rows;++row) for (uint32_t j=0;j<k;++j)
    input[row*k+j]=float(int((row*11+j*5)%23)-11)/16.f;
  const auto x=test_value(kernel_upload<float>(ctx,input));
  for (uint32_t fill=0;fill<5;++fill) {
    const auto y=test_value(kernel_upload<float>(ctx,std::vector<float>(rows*n+guard,1234.f)));
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(batch.add("inactive matrix rows","xmx_decode_inactive_rows",{1,16,n,1,fill,true,8},
        {1,1,1},{{0,x},{1,y,true}}));
    test_ok(batch.prepare());test_ok(batch.run());
    test_require(batch.measurements()[0].diagnostics.subgroup_size==8,
        "inactive-row probe used a different logical subgroup mapping");
    for (uint32_t row=0;row<rows;++row) for (uint32_t col=0;col<n;++col) {
      double expected=0;
      for (uint32_t j=0;j<k;++j) {
        const double weight=double(int((j+3*col)%7)-3)/8;
        expected+=double(input[row*k+j])*weight;
      }
      test_require(std::isfinite(y.data<float>()[row*n+col]) &&
          std::abs(double(y.data<float>()[row*n+col])-expected)<=1e-6,
          "inactive A rows changed a live matrix row for fill="+std::to_string(fill));
    }
    for (uint32_t i=rows*n;i<rows*n+guard;++i)
      test_require(y.data<float>()[i]==1234.f,"inactive-row probe overwrote its guard");
  }
  test_ok(ctx.validation_status());
  std::cout<<"inactive_rows=unspecified,positive,negative,infinity,NaN live_rows=3 K=32 PASS\n";
}
