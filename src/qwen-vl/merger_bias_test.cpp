#include "qwen-vl/merger_bias.hpp"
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
  std::vector<float> v(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))),"capture read"); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==7,"usage: merger_bias_test KERNELS MMPROJ PREFIX GRID_W GRID_H up|down");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")),h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); bool up=std::string_view(argv[6])=="up";
  test_require(up || std::string_view(argv[6])=="down","stage"); const size_t width=up?4608:2048, count=size_t(w)*h*width;
  auto input=read(std::string(argv[3])+(up?".up.f32":".down.f32"),count);
  auto expected=read(std::string(argv[3])+(up?".up_bias.f32":".output.f32"),count);
  auto file=test_value(GgufFile::open(argv[2])); auto name=up?"mm.0.bias":"mm.2.bias";
  auto it=std::ranges::find(file.tensors(),name,&GgufTensor::name);
  test_require(it!=file.tensors().end() && it->type==GgufType::F32 && it->shape==std::vector<uint64_t>{width},"bias");
  std::vector<float> bias(width); test_ok(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(bias.data()),bias.size()*4}));
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_bias"));
  test_require(kernel.kernel.info().spill_bytes==0,"activation spills");
  auto x=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled)); auto b=test_value(ZeBuffer::create(*ctx,width*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(ctx->copy(b.mapped(),bias.data(),b.size()));
  for(int mode=0;mode<1;++mode) {
    auto batch=test_value(ZeBatch::create(*ctx,1));
    test_ok(record_merger_bias(*ctx,batch,kernel.kernel,{w,h},uint32_t(width),x,b,out)); test_ok(batch.prepare());
    for(int repeat=0;repeat<2;++repeat) {
      test_ok(batch.run()); std::vector<float> actual(count); test_ok(ctx->copy(actual.data(),out.mapped(),out.size()));
      const auto& want=expected; size_t errors=0,first=0;
      for(size_t i=0;i<count;++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(want[i])) {if(!errors) first=i; ++errors;}
      if(errors) std::cerr << "activation mode=" << mode << " mismatches=" << errors << " first=" << first << " actual=" << actual[first] << " expected=" << want[first] << '\n';
      test_require(errors==0,"exact captured merger activation");
    }
  }
}
