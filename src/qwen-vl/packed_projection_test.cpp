#include "core/test_support.hpp"
#include "qwen-vl/mlp.hpp"
#include "qwen-vl/qkv_packed.hpp"
#include "runner/kernel.hpp"
#include <vector>

using namespace zero;
using namespace zero::vl;

namespace {
constexpr uint32_t width=1152, hidden=4304, channels=3*width;
constexpr VisionGrid grid{29,1};
constexpr uint32_t rows=4*grid.width;

ZeBuffer buffer(ZeContext& ctx,size_t bytes) {
  return test_value(ZeBuffer::create(ctx,bytes,ZeMemory::device_unfilled));
}

ZeBuffer constant(ZeContext& ctx,size_t count,float value) {
  auto b=buffer(ctx,count*sizeof(float));
  test_ok(ctx.copy(b.mapped(),std::vector<float>(count,value).data(),b.size()));
  return b;
}

uint32_t column(uint32_t out,uint32_t columns) {
  return columns-1-(out*37)%columns;
}

ZeBuffer selector(ZeContext& ctx,uint32_t in,uint32_t out) {
  std::vector<uint16_t> matrix(size_t(in)*out);
  for(uint32_t i=0;i<out;++i) matrix[i*in+column(i,in)]=0x3c00; // FP16 one
  auto b=buffer(ctx,matrix.size()*sizeof(uint16_t));
  test_ok(ctx.copy(b.mapped(),matrix.data(),b.size()));
  return b;
}
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: packed_projection_test KERNELS");
  auto ctx=test_value(ZeContext::create());
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  auto up=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up_fused"));
  auto down=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  auto qkv=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_packed64_slm"));
  for(const auto* kernel:{&up.kernel,&down.kernel,&qkv.kernel})
    test_require(kernel->info().spill_bytes==0,"packed projection spills");

  auto scale=constant(*ctx,width,16),zero=constant(*ctx,hidden,0),bias=constant(*ctx,channels,1);
  auto up_w=selector(*ctx,width,hidden),down_w=selector(*ctx,hidden,width),qkv_w=selector(*ctx,width,channels);
  auto input=buffer(*ctx,rows*width*4),packed=buffer(*ctx,rows*width*2),intermediate=buffer(*ctx,rows*hidden*2);
  auto output=buffer(*ctx,rows*width*4),projected=buffer(*ctx,rows*channels*4);
  auto batch=test_value(ZeBatch::create(*ctx,4));
  test_ok(record_mlp(*ctx,batch,grid,{norm.kernel,up.kernel,{},down.kernel},
    {scale,zero,up_w,zero,down_w,bias},input,intermediate,packed,output));
  test_ok(record_qkv_from_packed(*ctx,batch,qkv.kernel,grid,packed,qkv_w,bias,projected));
  test_ok(batch.prepare());

  std::vector<float> x(rows*width),y(rows*width),z(rows*channels);
  std::vector<uint16_t> activated(rows*hidden);
  for(uint32_t replay=0;replay<2;++replay) {
    // Opposite signs in each pair give exact zero mean and unit variance.
    // Normalization rounds to +/-16 in FP16, where GELU yields 16 or zero.
    for(uint32_t row=0;row<rows;++row) for(uint32_t c=0;c<width;c+=2) {
      const auto i=row*width+c;
      x[i]=((row*43+c*13+replay*71)%127<63)?1.f:-1.f;
      x[i+1]=-x[i];
    }
    test_ok(ctx->copy(input.mapped(),x.data(),input.size()));
    test_ok(batch.run());
    test_ok(ctx->copy(y.data(),output.mapped(),output.size()));
    test_ok(ctx->copy(z.data(),projected.mapped(),projected.size()));
    test_ok(ctx->copy(activated.data(),intermediate.mapped(),intermediate.size()));
    for(uint32_t row=0;row<rows;++row) {
      const auto* source=x.data()+row*width;
      for(uint32_t c=0;c<hidden;++c) {
        const auto half=activated[row*hidden+c];
        test_require(source[column(c,width)]>0 ? half==0x4c00 : (half&0x7fff)==0,"fused up projection");
      }
      for(uint32_t c=0;c<width;++c) {
        const float v=source[column(column(c,hidden),width)]>0?16.f:0.f;
        test_require(y[row*width+c]==source[c]+1+v,"down projection and residual");
      }
      for(uint32_t c=0;c<channels;++c)
        test_require(z[row*channels+c]==16*source[column(c,width)]+1,"QKV projection");
    }
  }
}
