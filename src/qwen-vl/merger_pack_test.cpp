#include "qwen-vl/merger_pack.hpp"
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
std::vector<float> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); test_require(in && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> v(count); test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))),"capture read"); return v;
}
}
int main(int argc,char** argv) {
  test_require(argc==6,"usage: merger_pack_test KERNELS MMPROJ PREFIX GRID_W GRID_H");
  auto w=test_value(parse_number<uint32_t>(argv[4],"grid width")),h=test_value(parse_number<uint32_t>(argv[5],"grid height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid"); const size_t count=size_t(w)*h*4608;
  auto input=read(std::string(argv[3])+".up.f32",count),expected=read(std::string(argv[3])+".gelu.f32",count);
  auto file=test_value(GgufFile::open(argv[2])); auto it=std::ranges::find(file.tensors(),"mm.0.bias",&GgufTensor::name);
  test_require(it!=file.tensors().end() && it->type==GgufType::F32 && it->shape==std::vector<uint64_t>{4608},"bias");
  std::vector<float> bias(4608); test_ok(file.read_into(it->byte_offset,{reinterpret_cast<uint8_t*>(bias.data()),bias.size()*4}));
  auto ctx=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_pack"));
  test_require(kernel.kernel.info().spill_bytes==0,"pack spills");
  auto x=test_value(ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled)); auto b=test_value(ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,count*2+128,ZeMemory::device_unfilled)); auto out=test_value(ZeBuffer::view(guard,64,count*2));
  test_ok(ctx->copy(x.mapped(),input.data(),x.size())); test_ok(ctx->copy(b.mapped(),bias.data(),b.size()));
  std::vector<uint32_t> result(guard.size()/4,0xdeadbeef); test_ok(ctx->copy(guard.mapped(),result.data(),guard.size()));
  auto batch=test_value(ZeBatch::create(*ctx,1)); test_ok(record_merger_pack(*ctx,batch,kernel.kernel,{w,h},x,b,out)); test_ok(batch.prepare());
  for(int repeat=0;repeat<2;++repeat) {
    test_ok(batch.run()); test_ok(ctx->copy(result.data(),guard.mapped(),guard.size()));
    const auto* half=reinterpret_cast<const uint16_t*>(result.data()+16);
    for(size_t i=0;i<count;++i) test_require(half[i]==std::bit_cast<uint16_t>(static_cast<_Float16>(expected[i])),"packed GELU mismatch");
    for(size_t i=0;i<16;++i) test_require(result[i]==0xdeadbeef && result[result.size()-1-i]==0xdeadbeef,"packed guards");
  }
}
