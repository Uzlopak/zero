#include "qwen-vl/layer_norm.hpp"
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
std::vector<float> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))),"capture read");
  return data;
}
std::vector<float> weight(const GgufFile& file,std::string_view name) {
  auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
  test_require(it!=file.tensors().end() && it->type==GgufType::F32 && it->shape==std::vector<uint64_t>{1152},"post-norm weight");
  std::vector<float> data(1152);
  test_ok(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(data.data()),data.size()*4}));
  return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==6,"usage: merger_post_norm_test KERNELS MMPROJ PREFIX WIDTH HEIGHT");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width"));
  auto h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid");
  const size_t count=size_t(w)*h*4*1152;
  auto input=read(std::string(argv[3])+".residual.f32",count);
  auto expected=read(std::string(argv[3])+".post_norm.f32",count);
  auto file=test_value(GgufFile::open(argv[2]));
  auto scale=weight(file,"v.post_ln.weight"), bias=weight(file,"v.post_ln.bias");
  auto ctx=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8"));
  auto x=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  auto s=test_value(ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size()));
  test_ok(ctx->copy(s.mapped(),scale.data(),s.size()));
  test_ok(ctx->copy(b.mapped(),bias.data(),b.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(record_layer_norm(*ctx,batch,kernel.kernel,{w,h},x,s,b,out));
  test_ok(batch.prepare());
  for (int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run());
    std::vector<float> actual(count);
    test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0;
    for(size_t i=0;i<count;++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i; ++errors;}
    if(errors) std::cerr << "post-norm mismatches=" << errors << " first=" << first << " actual=" << actual[first] << " expected=" << expected[first] << '\n';
    test_require(errors==0,"captured post-norm exact");
  }
  auto view=test_value(ZeBuffer::view(out,0,out.size()));
  test_require(view.mapped()==out.mapped() && view.size()==size_t(w)*h*4608*4,"four patches are a zero-copy merger view");
}
