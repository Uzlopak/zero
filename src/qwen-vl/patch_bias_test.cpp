#include "qwen-vl/patch_bias.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <fstream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> load(const std::string& path, size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*sizeof(float)),"capture size");
  std::vector<float> out(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(out.data()),std::streamsize(count*sizeof(float)))),"capture read");
  return out;
}
void run(ZeContext& ctx,const ZeKernel& kernel,VisionGrid grid,const std::vector<float>& input,
         const std::vector<float>& bias,const std::vector<float>& expected) {
  auto in=test_value(ZeBuffer::create(ctx,input.size()*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(ctx,input.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx.copy(in.mapped(),input.data(),in.size()));
  test_ok(ctx.copy(b.mapped(),bias.data(),b.size()));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!record_patch_bias(ctx,batch,kernel,{0,1},in,b,out),"reject empty grid");
  auto short_bias=test_value(ZeBuffer::view(b,0,b.size()-4));
  test_require(!record_patch_bias(ctx,batch,kernel,grid,in,short_bias,out),"reject short bias");
  test_ok(record_patch_bias(ctx,batch,kernel,grid,in,b,out));
  test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run());
    std::vector<float> actual(input.size());
    test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    for (size_t i=0;i<actual.size();++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"patch bias mismatch");
  }
  auto inplace=test_value(ZeBatch::create(ctx,1));
  test_ok(record_patch_bias(ctx,inplace,kernel,grid,in,b,in));
  test_ok(inplace.prepare());
  test_ok(inplace.run());
  std::vector<float> actual(input.size());
  test_ok(ctx.copy(actual.data(),in.mapped(),in.size()));
  for (size_t i=0;i<actual.size();++i)
    test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"in-place bias mismatch");
}
}
int main(int argc,char** argv) {
  test_require(argc==2 || argc==5,"usage: patch_bias_test KERNELS [PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_bias"));
  test_require(kernel.kernel.info().spill_bytes==0,"bias kernel spills");
  std::vector<float> input(4*1152),bias(1152),expected(input.size());
  for (size_t i=0;i<input.size();++i) input[i]=float(int(i%17)-8)*0.125f;
  for (size_t i=0;i<bias.size();++i) bias[i]=float(int(i%7)-3)*0.25f;
  for (size_t i=0;i<input.size();++i) expected[i]=input[i]+bias[i%1152];
  run(*ctx,kernel.kernel,{1,1},input,bias,expected);
  if (argc==5) {
    auto w=test_value(parse_number<uint32_t>(argv[3],"grid width"));
    auto h=test_value(parse_number<uint32_t>(argv[4],"grid height"));
    const size_t count=size_t(w)*h*4*1152;
    run(*ctx,kernel.kernel,{w,h},load(std::string(argv[2])+".patch.f32",count),
        load(std::string(argv[2])+".bias_weight.f32",1152),load(std::string(argv[2])+".patch_bias.f32",count));
  }
}
