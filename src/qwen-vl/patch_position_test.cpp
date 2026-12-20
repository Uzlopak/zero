#include "qwen-vl/patch_position.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<float> load(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> v(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))),"capture read");
  return v;
}
void run(ZeContext& ctx,const ZeKernel& kernel,VisionGrid grid,const std::vector<float>& weights,const std::vector<float>& expected) {
  auto w=test_value(ZeBuffer::create(ctx,weights.size()*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(ctx,expected.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx.copy(w.mapped(),weights.data(),w.size()));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!record_patch_position(ctx,batch,kernel,{0,1},w,out),"reject empty grid");
  auto short_weight=test_value(ZeBuffer::view(w,0,w.size()-4));
  test_require(!record_patch_position(ctx,batch,kernel,grid,short_weight,out),"reject short weight");
  test_ok(record_patch_position(ctx,batch,kernel,grid,w,out));
  test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run());
    std::vector<float> actual(expected.size());
    test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0;
    for (size_t i=0;i<actual.size();++i) if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) { if (!errors) first=i; ++errors; }
    if (errors) { std::cerr << "position mismatches=" << errors << " first=" << first << " actual=0x" << std::hex << std::bit_cast<uint32_t>(actual[first]) << " expected=0x" << std::bit_cast<uint32_t>(expected[first]) << '\n'; }
    test_require(errors==0,"position capture mismatch");
  }
  if (grid.width==1 && grid.height==1) {
    std::vector<float> changed(weights.size(),2.0f);
    test_ok(ctx.copy(w.mapped(),changed.data(),w.size()));
    test_ok(batch.run());
    std::vector<float> actual(expected.size());
    test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    for (float value : actual) test_require(value==2.0f,"changed-input position replay mismatch");
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==2 || argc==6,"usage: patch_position_test KERNELS [MMPROJ PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_patch_position_ir"));
  test_require(kernel.kernel.info().spill_bytes==0,"position kernel spills");
  run(*ctx,kernel.kernel,{1,1},std::vector<float>(48*48*1152,1.0f),std::vector<float>(4*1152,1.0f));
  std::vector<float> identity(48*48*1152), reordered(identity.size());
  for (size_t i=0;i<identity.size();++i) identity[i]=float(int(i%257)-128)*0.125f;
  for (size_t ty=0;ty<24;++ty) for (size_t tx=0;tx<24;++tx)
    for (size_t dy=0;dy<2;++dy) for (size_t dx=0;dx<2;++dx) for (size_t c=0;c<1152;++c)
      reordered[((ty*24+tx)*4+dy*2+dx)*1152+c]=identity[((ty*2+dy)*48+tx*2+dx)*1152+c];
  run(*ctx,kernel.kernel,{24,24},identity,reordered);
  if (argc==6) {
    auto w=test_value(parse_number<uint32_t>(argv[4],"grid width"));
    auto h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
    auto file=test_value(GgufFile::open(argv[2],false));
    auto it=std::ranges::find(file.tensors(),"v.position_embd.weight",&GgufTensor::name);
    test_require(it!=file.tensors().end() && it->type==GgufType::F32 && it->shape==std::vector<uint64_t>{1152,2304},"position tensor");
    std::vector<float> weights(48*48*1152);
    test_ok(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(weights.data()),weights.size()*4}));
    run(*ctx,kernel.kernel,{w,h},weights,load(std::string(argv[3])+".position.f32",size_t(w)*h*4*1152));
    const size_t count=size_t(w)*h*4*1152;
    auto bias=load(std::string(argv[3])+".patch_bias.f32",count);
    auto position=load(std::string(argv[3])+".position.f32",count);
    auto expected=load(std::string(argv[3])+".position_output.f32",count);
    auto add=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"add"));
    auto a=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
    auto b=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
    auto out=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
    test_ok(ctx->copy(a.mapped(),bias.data(),a.size()));
    test_ok(ctx->copy(b.mapped(),position.data(),b.size()));
    auto batch=test_value(ZeBatch::create(*ctx,1));
    test_ok(batch.add("add",add.kernel,{uint32_t(count/128),1,1},{128,1,1},{a,b,out}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    std::vector<float> actual(count);
    test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    for (size_t i=0;i<count;++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"position output mismatch");
  }
}
