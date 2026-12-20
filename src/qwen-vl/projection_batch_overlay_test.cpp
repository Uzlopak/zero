#include "qwen-vl/projection_batch_overlay.hpp"
#include "qwen-vl/merger_finite.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace { ProjectionKey key(uint8_t v){return std::make_shared<const ImageBytes>(ImageBytes{v});} }
int main(int argc,char** argv) {
  test_require(argc==2,"usage: projection_batch_overlay_test KERNELS");
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_embed"));
  auto finite=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_finite"));
  auto cache=test_value(ProjectionCache::create(ctx.get(),128*1024,256*1024,4));
  auto flag=test_value(ZeBuffer::create(*ctx,4,ZeMemory::shared));
  std::vector<ProjectionKey> images{key(1),key(2),key(1)};
  const std::vector<int32_t> tokens{5,90,91,92,6,90,91,92,7,90,91,92,8};
  auto decode=[](size_t i)->Result<VisionGrid>{return i==1?VisionGrid{1,2}:VisionGrid{2,1};};
  auto project=[&](size_t i,VisionGrid grid)->Result<ProjectionLease> {
    ZERO_ASSIGN(write,cache.make_device(images[i],grid)); std::vector<float> rows(4096);
    for(size_t row=0;row<2;++row) for(size_t col=0;col<2048;++col) rows[row*2048+col]=float(images[i]->front()*10+row);
    ZERO_CHECK(ctx->copy(write.buffer()->mapped(),rows.data(),rows.size()*4));
    ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1)); ZERO_CHECK(write.retain(*ctx,batch));
    ZERO_CHECK(record_merger_finite(*ctx,batch,finite.kernel,grid,*write.buffer(),flag)); ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
    return std::move(write).seal(*flag.data<uint32_t>());
  };
  auto plan=test_value(project_image_ranges(cache,tokens,{90,91,92},images,32,true,decode,project));
  auto pos=test_value(ZeBuffer::create(*ctx,plan.overlay_positions.size()*sizeof(VisionPosition),ZeMemory::device_unfilled));
  auto step=test_value(ZeBuffer::create(*ctx,4,ZeMemory::shared)); *step.data<uint32_t>()=0;
  auto residual=test_value(ZeBuffer::create(*ctx,plan.prompt.tokens.size()*2048*2*4,ZeMemory::device_unfilled));
  std::vector<float> initial(plan.prompt.tokens.size()*2048*2,-9.0f);
  test_ok(ctx->copy(pos.mapped(),plan.overlay_positions.data(),pos.size())); test_ok(ctx->copy(residual.mapped(),initial.data(),residual.size()));
  auto batch=test_value(ZeBatch::create(*ctx,3));
  auto short_pos=test_value(ZeBuffer::view(pos,0,pos.size()-4));
  test_require(!record_projection_overlay(*ctx,batch,kernel.kernel,plan,short_pos,step,residual,2),"short position buffer");
  test_require(batch.size()==0,"invalid overlay records nothing");
  test_ok(record_projection_overlay(*ctx,batch,kernel.kernel,plan,pos,step,residual,2));
  test_ok(batch.prepare()); cache.clear(); plan.ranges.clear();
  test_ok(batch.run()); std::vector<float> actual(initial.size()); test_ok(ctx->copy(actual.data(),residual.mapped(),residual.size()));
  for(size_t token=0;token<plan.prompt.tokens.size();++token) for(size_t s=0;s<2;++s) for(size_t c=0;c<2048;++c) {
    float expected=token==2 || token==12?10.0f:token==3 || token==13?11.0f:token==7?20.0f:token==8?21.0f:-9.0f;
    test_require(std::bit_cast<uint32_t>(actual[(token*2+s)*2048+c])==std::bit_cast<uint32_t>(expected),"range overlay and text preservation");
  }
  test_ok(ctx->copy(residual.mapped(),initial.data(),residual.size())); test_ok(batch.run());
  test_ok(ctx->copy(actual.data(),residual.mapped(),residual.size())); test_require(actual[2*2*2048]==10.0f,"overlay replay pins rows");
}
