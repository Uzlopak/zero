#include "qwen-vl/block.hpp"
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <fstream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
template<class T> std::vector<T> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*sizeof(T)),"capture size");
  std::vector<T> data(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(T)))),"capture read"); return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==6 || argc==7,"usage: block_test KERNELS MMPROJ PREFIX GRID_W GRID_H [CHANGED_PREFIX]");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")),h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const VisionGrid grid{w,h}; const size_t rows=size_t(w)*h*4;
  auto input=read<float>(std::string(argv[3])+".input.f32",rows*1152);
  auto scale=read<float>(std::string(argv[3])+".norm_weight.f32",1152),bias=read<float>(std::string(argv[3])+".norm_bias.f32",1152);
  auto expected=read<float>(std::string(argv[3])+".qkv.f32",rows*3456);
  auto q=read<float>(std::string(argv[3])+".rope_q.f32",rows*1152),k=read<float>(std::string(argv[3])+".rope_k.f32",rows*1152);
  for(size_t row=0;row<rows;++row) for(size_t c=0;c<1152;++c) {expected[row*3456+c]=q[row*1152+c];expected[row*3456+1152+c]=k[row*1152+c];}
  auto file=test_value(GgufFile::open(argv[2],false));
  auto wt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.weight",&GgufTensor::name),bt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.bias",&GgufTensor::name);
  test_require(wt!=file.tensors().end() && bt!=file.tensors().end() && wt->type==GgufType::F16 && bt->type==GgufType::F32 && wt->shape==std::vector<uint64_t>{1152,3456} && bt->shape==std::vector<uint64_t>{3456},"QKV weights");
  std::vector<uint16_t> weight(1152*3456); std::vector<float> qbias(3456);
  test_ok(file.read_into(wt->byte_offset,{reinterpret_cast<uint8_t*>(weight.data()),weight.size()*2})); test_ok(file.read_into(bt->byte_offset,{reinterpret_cast<uint8_t*>(qbias.data()),qbias.size()*4}));
  auto ctx=test_value(ZeContext::create()); auto nk=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  auto qk=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_qkv_packed64_slm")); auto rk=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_vision_rope_joint"));
  auto x=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled)); auto s=test_value(ZeBuffer::create(*ctx,scale.size()*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled)); auto weights=test_value(ZeBuffer::create(*ctx,weight.size()*2,ZeMemory::device_unfilled));
  auto qb=test_value(ZeBuffer::create(*ctx,qbias.size()*4,ZeMemory::device_unfilled)); auto scratch=test_value(ZeBuffer::create(*ctx,input.size()*2,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(ctx->copy(s.mapped(),scale.data(),s.size())); test_ok(ctx->copy(b.mapped(),bias.data(),b.size()));
  test_ok(ctx->copy(weights.mapped(),weight.data(),weights.size())); test_ok(ctx->copy(qb.mapped(),qbias.data(),qb.size()));
  auto batch=test_value(ZeBatch::create(*ctx,3));
  auto residual_alias=test_value(ZeBuffer::view(out,0,input.size()*4));
  test_require(!record_block_input(*ctx,batch,nk.kernel,qk.kernel,rk.kernel,grid,residual_alias,s,b,weights,qb,scratch,out),"reject residual alias");
  test_ok(record_block_input(*ctx,batch,nk.kernel,qk.kernel,rk.kernel,grid,x,s,b,weights,qb,scratch,out)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    if(repeat && argc==7) {
      input=read<float>(std::string(argv[6])+".input.f32",rows*1152);
      expected=read<float>(std::string(argv[6])+".qkv.f32",rows*3456);
      q=read<float>(std::string(argv[6])+".rope_q.f32",rows*1152); k=read<float>(std::string(argv[6])+".rope_k.f32",rows*1152);
      for(size_t row=0;row<rows;++row) for(size_t c=0;c<1152;++c) {expected[row*3456+c]=q[row*1152+c];expected[row*3456+1152+c]=k[row*1152+c];}
      test_ok(ctx->copy(x.mapped(),input.data(),x.size()));
    }
    test_ok(batch.run()); std::vector<float> actual(expected.size()),residual(input.size());
    test_ok(ctx->copy(actual.data(),out.mapped(),out.size())); test_ok(ctx->copy(residual.data(),x.mapped(),x.size()));
    for(size_t i=0;i<actual.size();++i) test_require(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]),"block QKV mismatch");
    for(size_t i=0;i<input.size();++i) test_require(std::bit_cast<uint32_t>(residual[i])==std::bit_cast<uint32_t>(input[i]),"residual changed");
  }
}
