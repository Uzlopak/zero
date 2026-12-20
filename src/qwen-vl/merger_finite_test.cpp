#include "qwen-vl/merger_finite.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <cstdint>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::vl;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: merger_finite_test KERNELS");
  auto ctx=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_finite"));
  test_require(kernel.kernel.info().spill_bytes==0,"finite kernel spills");
  constexpr VisionGrid grid{2,3};
  std::vector<float> rows(2*3*2048,0.0f);
  auto input=test_value(ZeBuffer::create(*ctx,rows.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,132,ZeMemory::device_unfilled));
  auto flag=test_value(ZeBuffer::view(guard,64,4));
  auto short_input=test_value(ZeBuffer::view(input,0,input.size()-4));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!record_merger_finite(*ctx,batch,kernel.kernel,{0,1},input,flag),"reject empty grid");
  test_require(!record_merger_finite(*ctx,batch,kernel.kernel,grid,short_input,flag),"reject short rows");
  test_require(!record_merger_finite(*ctx,batch,kernel.kernel,grid,input,input),"reject overlap");
  test_ok(record_merger_finite(*ctx,batch,kernel.kernel,grid,input,flag));
  test_ok(batch.prepare());
  std::vector<uint32_t> sentinels(33,0xdeadbeef);
  test_ok(ctx->copy(guard.mapped(),sentinels.data(),guard.size()));
  for (int pass=0;pass<4;++pass) {
    rows[rows.size()-1]=pass==1?std::numeric_limits<float>::infinity():pass==2?std::numeric_limits<float>::quiet_NaN():1.0f;
    test_ok(ctx->copy(input.mapped(),rows.data(),input.size()));
    test_ok(batch.run());
    test_ok(ctx->copy(sentinels.data(),guard.mapped(),guard.size()));
    test_require(sentinels[16]==uint32_t(pass==0 || pass==3),"finite replay flag");
    for (size_t i=0;i<16;++i) test_require(sentinels[i]==0xdeadbeef && sentinels[17+i]==0xdeadbeef,"flag guards");
  }
}
