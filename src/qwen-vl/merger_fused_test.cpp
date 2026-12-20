#include "qwen-vl/merger_fused.hpp"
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
  test_require(argc==6,"usage: merger_test KERNELS MMPROJ PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")),h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const size_t rows=size_t(w)*h;
  auto input=read(std::string(argv[3])+".residual.f32",rows*4608),expected=read(std::string(argv[3])+".output.f32",rows*2048);
  auto file=test_value(GgufFile::open(argv[2])); auto ctx=test_value(ZeContext::create());
  auto nw=upload(*ctx,tensor(file,"v.post_ln.weight",GgufType::F32,{1152}));
  auto nb=upload(*ctx,tensor(file,"v.post_ln.bias",GgufType::F32,{1152}));
  auto upw=upload(*ctx,tensor(file,"mm.0.weight",GgufType::F16,{4608,4608}));
  auto upb=upload(*ctx,tensor(file,"mm.0.bias",GgufType::F32,{4608}));
  auto downw=upload(*ctx,tensor(file,"mm.2.weight",GgufType::F16,{4608,2048}));
  auto downb=upload(*ctx,tensor(file,"mm.2.bias",GgufType::F32,{2048}));
  auto norm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8"));
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_pack"));
  auto final_bias=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_bias_finite"));
  auto prepack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_input_pack_init"));
  auto packed_mm=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul_packed"));
  auto x=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto scratch0=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto scratch1=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  auto flag=test_value(ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); auto batch=test_value(ZeBatch::create(*ctx,7));
  MergerWeights weights{nw,nb,upw,upb,downw,downb};
  test_require(!record_merger_fused(*ctx,batch,{w,h},{norm.kernel,pack.kernel,packed_mm.kernel,prepack.kernel,final_bias.kernel},weights,x,scratch0,scratch1,scratch0,flag),"reject alias with later output");
  test_require(batch.size()==0,"invalid graph records nothing");
  test_ok(record_merger_fused(*ctx,batch,{w,h},{norm.kernel,pack.kernel,packed_mm.kernel,prepack.kernel,final_bias.kernel},weights,x,scratch0,scratch1,output,flag)); test_ok(batch.prepare());
  std::vector<uint32_t> poison(input.size(),0x7fc00000);
  for(int repeat=0;repeat<2;++repeat) {
    test_ok(ctx->copy(scratch0.mapped(),poison.data(),scratch0.size()));
    test_ok(ctx->copy(scratch1.mapped(),poison.data(),scratch1.size()));
    test_ok(batch.run()); std::vector<float> actual(expected.size()); uint32_t ok=0;
    test_ok(ctx->copy(actual.data(),output.mapped(),output.size())); test_ok(ctx->copy(&ok,flag.mapped(),4));
    size_t errors=0,first=0; for(size_t i=0;i<actual.size();++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i; ++errors;}
    if(errors) std::cerr << "merger mismatches=" << errors << " first=" << first << " actual=" << actual[first] << " expected=" << expected[first] << '\n';
    test_require(errors==0 && ok==1,"exact complete merger and finite flag");
  }
  const float first=input[0];
  input[0]=std::numeric_limits<float>::infinity();
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(batch.run());
  uint32_t bad=1; test_ok(ctx->copy(&bad,flag.mapped(),4)); test_require(bad==0,"nonfinite output detected");
  input[0]=first;
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(batch.run());
  test_ok(ctx->copy(&bad,flag.mapped(),4)); test_require(bad==1,"finite flag resets on replay");
  if(rows<2) return 0;
  auto group=test_value(ZeBatch::create(*ctx,8));
  const MergerFusedKernels kernels{norm.kernel,pack.kernel,packed_mm.kernel,prepack.kernel,final_bias.kernel};
  MergerDestination segments[]={{{1,1},&output},{{uint32_t(rows-1),1},&output}};
  test_require(!record_merger_group(*ctx,group,segments,kernels,weights,x,scratch0,scratch1,flag) &&
               !group.size(),"overlapping final rows must fail before recording");
  auto rest=test_value(ZeBuffer::view(output,2048*4,(rows-1)*2048*4));
  segments[1].output=&rest;
  test_ok(record_merger_group(*ctx,group,segments,kernels,weights,x,scratch0,scratch1,flag));
  test_ok(group.prepare());
  test_ok(ctx->copy(x.mapped(),poison.data(),4)); test_ok(group.run());
  test_ok(ctx->copy(&bad,flag.mapped(),4)); test_require(!bad,"later images cannot clear an earlier failure");
  test_ok(ctx->copy(x.mapped(),input.data(),4)); test_ok(group.run());
  test_ok(ctx->copy(&bad,flag.mapped(),4)); test_require(bad==1,"group finite flag resets on replay");
  std::vector<uint32_t> bits(expected.size());
  test_ok(ctx->copy(bits.data(),output.mapped(),output.size()));
  for(size_t i=0;i<bits.size();++i) test_require(bits[i]==std::bit_cast<uint32_t>(expected[i]),"split merger output");
}
