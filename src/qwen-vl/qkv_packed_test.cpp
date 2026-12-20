#include "qwen-vl/qkv_packed.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <cstdlib>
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
void run(ZeContext& ctx,const ZeKernel& pack,const ZeKernel& kernel,VisionGrid grid,const std::vector<float>& input,
         const std::vector<uint16_t>& weight,const std::vector<float>& bias,const std::vector<float>& expected) {
  auto x=test_value(ZeBuffer::create(ctx,input.size()*4,ZeMemory::device_unfilled));
  auto w=test_value(ZeBuffer::create(ctx,weight.size()*2,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto workspace_guard=test_value(ZeBuffer::create(ctx,input.size()*2+128,ZeMemory::device_unfilled));
  auto workspace=test_value(ZeBuffer::view(workspace_guard,64,input.size()*2));
  auto guard=test_value(ZeBuffer::create(ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  test_ok(ctx.copy(x.mapped(),input.data(),x.size()));
  test_ok(ctx.copy(w.mapped(),weight.data(),w.size()));
  test_ok(ctx.copy(b.mapped(),bias.data(),b.size()));
  std::vector<uint32_t> sentinel(guard.size()/4,0xdeadbeef); test_ok(ctx.copy(guard.mapped(),sentinel.data(),guard.size()));
  std::vector<uint32_t> workspace_sentinel(workspace_guard.size()/4,0xdeadbeef);
  test_ok(ctx.copy(workspace_guard.mapped(),workspace_sentinel.data(),workspace_guard.size()));
  std::vector<uint16_t> reference_workspace(input.size());
  const bool compare_workspace=std::getenv("ZERO_VL_QKV_COMPARE_WORKSPACE")!=nullptr;
  if(compare_workspace) {
    const char* dir=std::getenv("ZERO_VL_QKV_REFERENCE_KERNELS");
    if(!dir) dir=std::getenv("ZERO_VL_QKV_KERNELS");
    test_require(dir!=nullptr,"set ZERO_VL_QKV_KERNELS for pack comparison");
    auto baseline=test_value(Qwen4ZeKernel::load(ctx,dir,"vl_qkv_pack"));
    auto reference=test_value(ZeBuffer::create(ctx,input.size()*2,ZeMemory::device_unfilled));
    auto reference_batch=test_value(ZeBatch::create(ctx,1));
    test_ok(reference_batch.add("pack",baseline.kernel,{uint32_t((input.size()/2+127)/128),1,1},{128,1,1},{x,reference,ZeArg::u32(uint32_t(input.size()/2))}));
    test_ok(reference_batch.prepare()); test_ok(reference_batch.run()); test_ok(ctx.copy(reference_workspace.data(),reference.mapped(),reference.size()));
  }
  auto batch=test_value(ZeBatch::create(ctx,2));
  test_require(!record_qkv_packed(ctx,batch,pack,kernel,{0,1},x,w,b,workspace,out),"reject empty grid");
  auto short_weight=test_value(ZeBuffer::view(w,0,w.size()-2));
  test_require(!record_qkv_packed(ctx,batch,pack,kernel,grid,x,short_weight,b,workspace,out),"reject short weight");
  test_ok(record_qkv_packed(ctx,batch,pack,kernel,grid,x,w,b,workspace,out)); test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); std::vector<float> actual(expected.size()); test_ok(ctx.copy(actual.data(),out.mapped(),out.size()));
    if(compare_workspace) {
      std::vector<uint16_t> actual_workspace(input.size()); test_ok(ctx.copy(actual_workspace.data(),workspace.mapped(),workspace.size()));
      test_require(actual_workspace==reference_workspace,"packed activation bits differ");
    }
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
  test_ok(ctx.copy(workspace_sentinel.data(),workspace_guard.mapped(),workspace_guard.size()));
  for(size_t i=0;i<16;++i) test_require(sentinel[i]==0xdeadbeef && sentinel[sentinel.size()-1-i]==0xdeadbeef,"qkv guard");
  for(size_t i=0;i<16;++i) test_require(workspace_sentinel[i]==0xdeadbeef && workspace_sentinel[workspace_sentinel.size()-1-i]==0xdeadbeef,"workspace guard");
}
}
int main(int argc,char** argv) {
  test_require(argc==2 || argc==6,"usage: qkv_test KERNELS [MMPROJ PREFIX GRID_W GRID_H]");
  auto ctx=test_value(ZeContext::create()); const char* name=std::getenv("ZERO_VL_QKV_KERNEL");
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],name?name:"vl_qkv_packed64_slm"));
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_pack"));
  test_require(kernel.kernel.info().spill_bytes==0,"qkv spills");
  std::vector<float> x(4*1152,0),b(3456,0.5f),out(4*3456,1.5f); std::vector<uint16_t>w(3456*1152,0);
  for(size_t row=0;row<4;++row) x[row*1152]=1.0f;
  for(size_t channel=0;channel<3456;++channel) w[channel*1152]=0x3c00;
  run(*ctx,pack.kernel,kernel.kernel,{1,1},x,w,b,out);
  if(std::getenv("ZERO_VL_QKV_BOUNDARY")) {
    for (const VisionGrid grid : {VisionGrid{3,1},VisionGrid{32,32}}) {
      const size_t rows=size_t(grid.width)*grid.height*4;
      std::vector<float> boundary_input(rows*1152,0),boundary_out(rows*3456,1.5f);
      for(size_t row=0;row<rows;++row) boundary_input[row*1152]=1.0f;
      run(*ctx,pack.kernel,kernel.kernel,grid,boundary_input,w,b,boundary_out);
    }
  }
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
    run(*ctx,pack.kernel,kernel.kernel,{gw,gh},read<float>(std::string(argv[3])+".ln1.f32",rows*1152),w,b,read<float>(std::string(argv[3])+".qkv.f32",rows*3456));
  }
}
