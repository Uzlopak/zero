#include "qwen-vl/mlp.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <fstream>
#include <iostream>
#include <limits>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
std::vector<uint8_t> tensor(const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  auto it=std::ranges::find(f.tensors(),name,&GgufTensor::name);
  test_require(it!=f.tensors().end() && it->type==type && it->shape==shape,"merger weight");
  std::vector<uint8_t> v(it->byte_size); test_ok(f.read_into(it->byte_offset,v)); return v;
}
std::vector<float> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> v(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))),"capture read"); return v;
}
ZeBuffer upload(ZeContext& ctx,const std::vector<uint8_t>& v) {
  auto b=test_value(ZeBuffer::create(ctx,v.size(),ZeMemory::device_unfilled)); test_ok(ctx.copy(b.mapped(),v.data(),v.size())); return b;
}
}
int main(int argc,char** argv) {
  test_require(argc==6 || argc==7,"usage: mlp_test KERNELS MMPROJ PREFIX GRID_W GRID_H [SECOND_PREFIX]");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")),h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const size_t rows=size_t(w)*h*4;
  auto input=read(std::string(argv[3])+".residual.f32",rows*1152),expected=read(std::string(argv[3])+".output.f32",rows*1152);
  auto file=test_value(GgufFile::open(argv[2])); auto ctx=test_value(ZeContext::create());
  auto nw=upload(*ctx,tensor(file,"v.blk.0.ln2.weight",GgufType::F32,{1152}));
  auto nb=upload(*ctx,tensor(file,"v.blk.0.ln2.bias",GgufType::F32,{1152}));
  auto upw=upload(*ctx,tensor(file,"v.blk.0.ffn_up.weight",GgufType::F16,{1152,4304}));
  auto upb=upload(*ctx,tensor(file,"v.blk.0.ffn_up.bias",GgufType::F32,{4304}));
  auto downw=upload(*ctx,tensor(file,"v.blk.0.ffn_down.weight",GgufType::F16,{4304,1152}));
  auto downb=upload(*ctx,tensor(file,"v.blk.0.ffn_down.bias",GgufType::F32,{1152}));
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  auto up=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up_fused"));
  auto down=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  for(const ZeKernel* kernel : {&norm.kernel,&up.kernel,&down.kernel})
    test_require(kernel->info().spill_bytes==0,"MLP kernel spills");
  auto x=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto guard0=test_value(ZeBuffer::create(*ctx,rows*4304*2+128,ZeMemory::device_unfilled));
  auto guard1=test_value(ZeBuffer::create(*ctx,rows*1152*2+128,ZeMemory::device_unfilled));
  auto scratch0=test_value(ZeBuffer::view(guard0,64,rows*4304*2));
  auto scratch1=test_value(ZeBuffer::view(guard1,64,rows*1152*2));
  std::vector<uint32_t> g0(guard0.size()/4,0xdeadbeef),g1(guard1.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guard0.mapped(),g0.data(),guard0.size())); test_ok(ctx->copy(guard1.mapped(),g1.data(),guard1.size()));
  auto guard=test_value(ZeBuffer::create(*ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); auto batch=test_value(ZeBatch::create(*ctx,7));
  MlpWeights weights{nw,nb,upw,upb,downw,downb};
  auto short_scratch=test_value(ZeBuffer::view(scratch1,0,scratch1.size()-4));
  test_require(!record_mlp(*ctx,batch,{0,1},{norm.kernel,up.kernel,{},down.kernel},weights,x,scratch0,scratch1,output),"reject empty grid");
  test_require(!record_mlp(*ctx,batch,{w,h},{norm.kernel,up.kernel,{},down.kernel},weights,x,scratch0,short_scratch,output),"reject short scratch");
  test_require(!record_mlp(*ctx,batch,{w,h},{norm.kernel,up.kernel,{},down.kernel},weights,x,scratch0,scratch1,scratch0),"reject alias with later output");
  test_require(batch.size()==0,"invalid graph records nothing");
  test_ok(record_mlp(*ctx,batch,{w,h},{norm.kernel,up.kernel,{},down.kernel},weights,x,scratch0,scratch1,output)); test_ok(batch.prepare());
  std::vector<uint32_t> poison(scratch0.size()/4,0x7fc00000);
  std::vector<uint32_t> guarded(guard.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guard.mapped(),guarded.data(),guard.size()));
  for(int repeat=0;repeat<2;++repeat) {
    test_ok(ctx->copy(scratch0.mapped(),poison.data(),scratch0.size()));
    test_ok(ctx->copy(scratch1.mapped(),poison.data(),scratch1.size()));
    test_ok(batch.run()); std::vector<float> actual(expected.size());
    test_ok(ctx->copy(actual.data(),output.mapped(),output.size()));
    size_t errors=0,first=0; for(size_t i=0;i<actual.size();++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i; ++errors;}
    if(errors) std::cerr << "MLP mismatches=" << errors << " first=" << first << " actual=" << actual[first] << " expected=" << expected[first] << '\n';
    test_require(errors==0,"exact complete MLP");
  }
  test_ok(ctx->copy(guarded.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(guarded[i]==0xdeadbeef && guarded[guarded.size()-1-i]==0xdeadbeef,"MLP output guards");
  test_ok(ctx->copy(g0.data(),guard0.mapped(),guard0.size())); test_ok(ctx->copy(g1.data(),guard1.mapped(),guard1.size()));
  for(size_t i=0;i<16;++i) test_require(g0[i]==0xdeadbeef && g0[g0.size()-1-i]==0xdeadbeef && g1[i]==0xdeadbeef && g1[g1.size()-1-i]==0xdeadbeef,"scratch guards");
  if(argc==7) {
    auto other=read(std::string(argv[6])+".residual.f32",rows*1152);
    auto other_expected=read(std::string(argv[6])+".output.f32",rows*1152);
    test_ok(ctx->copy(x.mapped(),other.data(),x.size())); test_ok(batch.run());
    std::vector<float> actual(other_expected.size()); test_ok(ctx->copy(actual.data(),output.mapped(),output.size()));
    for(size_t i=0;i<actual.size();++i)
      test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(other_expected[i]),"changed-input replay");
  }
}
