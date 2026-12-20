#include "qwen-vl/qkv.hpp"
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
template<class T> std::vector<T> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*sizeof(T)),"capture size");
  std::vector<T> data(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(T)))),"capture read"); return data;
}
void run(ZeContext& ctx,const ZeKernel& kernel,VisionGrid grid,const std::vector<float>& input,
         const std::vector<uint16_t>& weight,const std::vector<float>& bias,const std::vector<float>& expected) {
  auto x=test_value(ZeBuffer::create(ctx,input.size()*4,ZeMemory::device_unfilled));
  auto w=test_value(ZeBuffer::create(ctx,weight.size()*2,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  test_ok(ctx.copy(x.mapped(),input.data(),x.size())); test_ok(ctx.copy(w.mapped(),weight.data(),w.size())); test_ok(ctx.copy(b.mapped(),bias.data(),b.size()));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef); test_ok(ctx.copy(guard.mapped(),sentinel.data(),guard.size()));
  auto batch=test_value(ZeBatch::create(ctx,1));
  test_require(!record_qkv(ctx,batch,kernel,{0,1},x,w,b,out),"reject empty grid");
  auto short_weight=test_value(ZeBuffer::view(w,0,w.size()-2));
  test_require(!record_qkv(ctx,batch,kernel,grid,x,short_weight,b,out),"reject short weight");
  test_ok(record_qkv(ctx,batch,kernel,grid,x,w,b,out)); test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); std::vector<float> actual(expected.size()); test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0; for(size_t i=0;i<actual.size();++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])){if(!errors)first=i;++errors;}
    if(errors) std::cerr << "qkv mismatches=" << errors << " first=" << first << " actual=0x" << std::hex << std::bit_cast<uint32_t>(actual[first]) << " expected=0x" << std::bit_cast<uint32_t>(expected[first]) << '\n';
    test_require(errors==0,"qkv mismatch");
  }
  if(grid.width==1 && grid.height==1) {
    std::vector<float> changed=input,actual(expected.size());
    for(size_t row=0;row<4;++row) changed[row*1152]=2.0f;
    test_ok(ctx.copy(x.mapped(),changed.data(),x.size())); test_ok(batch.run()); test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    for(float value:actual) test_require(value==2.5f,"changed-input QKV replay mismatch");
  }
  test_ok(ctx.copy(sentinel.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"qkv guard");
}
}
int main(int argc,char** argv) {
  test_require(argc==2 || argc==6,"usage: qkv_test KERNELS [MMPROJ PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv"));
  test_require(kernel.kernel.info().spill_bytes==0,"qkv spills");
  std::vector<float> x(4*1152,0),b(3456,0.5f),out(4*3456,1.5f); std::vector<uint16_t>w(3456*1152,0);
  for(size_t row=0;row<4;++row) x[row*1152]=1.0f;
  for(size_t channel=0;channel<3456;++channel) w[channel*1152]=0x3c00;
  run(*ctx,kernel.kernel,{1,1},x,w,b,out);
  if(argc==6) {
    auto gw=test_value(parse_number<uint32_t>(argv[4],"grid width")); auto gh=test_value(parse_number<uint32_t>(argv[5],"grid height"));
    auto file=test_value(GgufFile::open(argv[2],false));
    const auto find=[&](std::string_view name,auto& target,GgufType type,std::vector<uint64_t> shape) {
      auto t=std::ranges::find(file.tensors(),name,&GgufTensor::name);
      test_require(t!=file.tensors().end() && t->type==type && t->shape==shape,"QKV tensor");
      test_ok(file.read_into(t->byte_offset,{reinterpret_cast<uint8_t*>(target.data()),target.size()*sizeof(target[0])}));
    };
    find("v.blk.0.attn_qkv.weight",w,GgufType::F16,{1152,3456}); find("v.blk.0.attn_qkv.bias",b,GgufType::F32,{3456});
    const size_t rows=size_t(gw)*gh*4;
    run(*ctx,kernel.kernel,{gw,gh},read<float>(std::string(argv[3])+".ln1.f32",rows*1152),w,b,read<float>(std::string(argv[3])+".qkv.f32",rows*3456));
  }
}
