#include "qwen-vl/mlp.hpp"
#include "qwen-vl/layer_norm_pack.hpp"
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
  auto up=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_up"));
  auto gelu=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_gelu_pack"));
  auto down=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_mlp_down"));
  for(const ZeKernel* kernel : {&norm.kernel,&up.kernel,&gelu.kernel,&down.kernel})
    test_require(kernel->info().spill_bytes==0,"MLP kernel spills");
  auto x=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto scratch0=test_value(ZeBuffer::create(*ctx,rows*4304*4,ZeMemory::device_unfilled));
  auto scratch1=test_value(ZeBuffer::create(*ctx,rows*4304*2,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size()));
  auto norm_expected=read(std::string(argv[3])+".normed.f32",rows*1152);
  auto up_expected=read(std::string(argv[3])+".up_bias.f32",rows*4304);
  auto gelu_expected=read(std::string(argv[3])+".gelu.f32",rows*4304);
  auto norm_batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(record_layer_norm_pack(*ctx,norm_batch,norm.kernel,{w,h},x,nw,nb,scratch1));
  test_ok(norm_batch.prepare()); test_ok(norm_batch.run());
  std::vector<uint16_t> half(rows*4304); test_ok(ctx->copy(half.data(),scratch1.mapped(),rows*1152*2));
  for(size_t i=0;i<norm_expected.size();++i)
    test_require(half[i]==std::bit_cast<uint16_t>(static_cast<_Float16>(norm_expected[i])),"norm pack exact");
  auto up_batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(up_batch.add("up",up.kernel,{34,uint32_t((rows+63)/64),1},{128,1,1},{scratch1,upw,upb,scratch0,ZeArg::u32(uint32_t(rows))}));
  test_ok(up_batch.prepare()); test_ok(up_batch.run());
  std::vector<float> up_actual(up_expected.size()); test_ok(ctx->copy(up_actual.data(),scratch0.mapped(),scratch0.size()));
  size_t errors=0,first=0;
  for(size_t i=0;i<up_actual.size();++i) if(std::bit_cast<uint32_t>(up_actual[i])!=std::bit_cast<uint32_t>(up_expected[i])) {if(!errors) first=i; ++errors;}
  if(errors) std::cerr << "up mismatches=" << errors << " first=" << first << " actual=" << up_actual[first] << " expected=" << up_expected[first] << '\n';
  test_require(errors==0,"up projection with bias exact");
  auto gelu_batch=test_value(ZeBatch::create(*ctx,1)); const uint32_t words=uint32_t(rows*2152);
  test_ok(gelu_batch.add("gelu",gelu.kernel,{(words+255)/256,1,1},{256,1,1},{scratch0,scratch1,ZeArg::u32(words)}));
  test_ok(gelu_batch.prepare()); test_ok(gelu_batch.run()); test_ok(ctx->copy(half.data(),scratch1.mapped(),scratch1.size()));
  for(size_t i=0;i<gelu_expected.size();++i)
    test_require(half[i]==std::bit_cast<uint16_t>(static_cast<_Float16>(gelu_expected[i])),"GELU pack exact");
  auto down_batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(down_batch.add("down",down.kernel,{9,uint32_t((rows+63)/64),1},{128,1,1},{scratch1,downw,downb,x,output,ZeArg::u32(uint32_t(rows))}));
  test_ok(down_batch.prepare()); test_ok(down_batch.run());
  std::vector<float> actual(expected.size()); test_ok(ctx->copy(actual.data(),output.mapped(),output.size()));
  for(size_t i=0;i<actual.size();++i)
    test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"down projection with bias and residual exact");
}
