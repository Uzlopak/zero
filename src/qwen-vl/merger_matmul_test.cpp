#include "qwen-vl/merger_matmul.hpp"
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
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> data(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))),"capture read"); return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==7,"usage: merger_matmul_test KERNELS MMPROJ PREFIX GRID_W GRID_H up|down");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")); auto h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid");
  bool up=std::string_view(argv[6])=="up"; test_require(up || std::string_view(argv[6])=="down","stage");
  const size_t rows=size_t(w)*h, width=up?4608:2048;
  auto input=read(std::string(argv[3])+(up?".post_norm.f32":".gelu.f32"),rows*4608);
  auto expected=read(std::string(argv[3])+(up?".up.f32":".down.f32"),rows*width);
  auto file=test_value(GgufFile::open(argv[2])); auto name=up?"mm.0.weight":"mm.2.weight";
  auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
  test_require(it!=file.tensors().end() && it->type==GgufType::F16 && it->shape==std::vector<uint64_t>{4608,width},"merger weight");
  std::vector<uint16_t> weight(4608*width);
  test_ok(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(weight.data()),weight.size()*2}));
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul"));
  test_require(kernel.kernel.info().spill_bytes==0,"merger matmul spills");
  auto x=test_value(ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  auto weight_buffer=test_value(ZeBuffer::create(*ctx,weight.size()*2,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(ctx->copy(weight_buffer.mapped(),weight.data(),weight_buffer.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_require(!record_merger_matmul(*ctx,batch,kernel.kernel,{0,1},uint32_t(width),x,weight_buffer,out),"reject invalid grid");
  test_require(!record_merger_matmul(*ctx,batch,kernel.kernel,{w,h},17,x,weight_buffer,out),"reject invalid width");
  auto short_weight=test_value(ZeBuffer::view(weight_buffer,0,weight_buffer.size()-2));
  test_require(!record_merger_matmul(*ctx,batch,kernel.kernel,{w,h},uint32_t(width),x,short_weight,out),"reject short weight");
  test_ok(record_merger_matmul(*ctx,batch,kernel.kernel,{w,h},uint32_t(width),x,weight_buffer,out)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); std::vector<float> actual(expected.size()); test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
    size_t errors=0,first=0; for(size_t i=0;i<actual.size();++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) {if(!errors) first=i; ++errors;}
    if(errors) std::cerr << "matmul mismatches=" << errors << " first=" << first << " actual=" << actual[first] << " expected=" << expected[first] << '\n';
    test_require(errors==0,"exact captured merger matmul");
  }
  std::fill(input.begin(),input.end(),0.0f);
  test_ok(ctx->copy(x.mapped(),input.data(),x.size()));
  test_ok(batch.run());
  std::vector<float> zero(expected.size());
  test_ok(ctx->copy(zero.data(),out.mapped(),out.size()));
  for(float value : zero) test_require(value==0.0f,"matmul replay reads changed input");
}
