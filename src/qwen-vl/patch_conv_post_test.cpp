#include "qwen-vl/patch_conv_post.hpp"
#include "qwen-vl/patch.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <cstdlib>
#include <vector>
using namespace zero;
using namespace zero::vl;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: patch_conv_post_test KERNELS");
  auto ctx=test_value(ZeContext::create());
  const char* name=std::getenv("ZERO_VL_PATCH_POST_KERNEL");
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name?name:"vl_patch_conv_post"));
  test_require(kernel.kernel.info().spill_bytes==0,"fused patch kernel spills");
  constexpr VisionGrid grid{1,1}; constexpr size_t rows=4,depth=768,width=1152;
  std::vector<uint16_t> x(rows*depth),w0(width*depth),w1(width*depth);
  std::vector<float> bias(width),pos(rows*width),actual(rows*width);
  for (size_t r=0;r<rows;++r) x[r*depth]=0x3c00;
  for (size_t c=0;c<width;++c) { w0[c*depth]=0x4000; w1[c*depth]=0xbc00; bias[c]=0.5f; }
  for (size_t i=0;i<pos.size();++i) pos[i]=float(int(i%5)-2)*0.25f;
  auto input=test_value(ZeBuffer::create(*ctx,x.size()*2,ZeMemory::device_unfilled));
  auto a=test_value(ZeBuffer::create(*ctx,w0.size()*2,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(*ctx,w1.size()*2,ZeMemory::device_unfilled));
  auto biases=test_value(ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto positions=test_value(ZeBuffer::create(*ctx,pos.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,actual.size()*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,actual.size()*4));
  test_ok(ctx->copy(input.mapped(),x.data(),input.size()));
  test_ok(ctx->copy(a.mapped(),w0.data(),a.size())); test_ok(ctx->copy(b.mapped(),w1.data(),b.size()));
  test_ok(ctx->copy(biases.mapped(),bias.data(),biases.size())); test_ok(ctx->copy(positions.mapped(),pos.data(),positions.size()));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guard.mapped(),sentinel.data(),guard.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!record_patch_convolution_post(*ctx,batch,kernel.kernel,{0,1},input,a,b,biases,positions,out),"reject empty grid");
  auto short_pos=test_value(ZeBuffer::view(positions,0,positions.size()-4));
  test_require(!record_patch_convolution_post(*ctx,batch,kernel.kernel,grid,input,a,b,biases,short_pos,out),"reject short positions");
  auto shifted=test_value(ZeBuffer::view(guard,68,actual.size()*4));
  test_require(!record_patch_convolution_post(*ctx,batch,kernel.kernel,grid,input,a,b,biases,shifted,out),"reject shifted positions");
  test_require(!record_patch_convolution_post(*ctx,batch,kernel.kernel,grid,input,a,b,out,positions,out),"reject bias alias");
  auto unaligned=test_value(ZeBuffer::view(a,2,input.size()));
  test_require(!record_patch_convolution_post(*ctx,batch,kernel.kernel,grid,unaligned,a,b,biases,positions,out),"reject unaligned dwords");
  test_ok(record_patch_convolution_post(*ctx,batch,kernel.kernel,grid,input,a,b,biases,out,out));
  test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(ctx->copy(out.mapped(),pos.data(),out.size()));
    if (repeat) { for (size_t r=0;r<rows;++r) x[r*depth]=0x4000; test_ok(ctx->copy(input.mapped(),x.data(),input.size())); }
    test_ok(batch.run()); test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    const float base=repeat?2.5f:1.5f;
    for (size_t i=0;i<actual.size();++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(base+pos[i]),"fused patch result");
  }
  auto interpolate=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_position_ir"));
  std::vector<float> table(48*48*width);
  for (size_t r=0;r<4;++r) {
    const size_t corner=((r/2)*47*48+(r%2)*47)*width;
    for (size_t c=0;c<width;++c) table[corner+c]=pos[r*width+c];
  }
  auto learned=test_value(ZeBuffer::create(*ctx,table.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(learned.mapped(),table.data(),learned.size()));
  auto chain=test_value(ZeBatch::create(*ctx,2));
  const PatchWeights weights{a,b,biases,learned};
  test_require(!record_patch_embedding(*ctx,chain,grid,interpolate.kernel,kernel.kernel,weights,input,a),
               "interpolation must not overwrite temporal weights");
  test_ok(record_patch_embedding(*ctx,chain,grid,interpolate.kernel,kernel.kernel,weights,input,out));
  test_ok(chain.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(chain.run());
    test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    for (size_t i=0;i<actual.size();++i)
      test_require(actual[i]==2.5f+pos[i],"each replay must restore interpolated positions");
  }
  test_ok(ctx->copy(sentinel.data(),guard.mapped(),guard.size()));
  for (size_t i=0;i<16;++i)
    test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"fused patch guard");
}
