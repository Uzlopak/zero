#include "core/test_support.hpp"
#include "qwen-asr/resample_poly_blocks.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <bit>
#include <cstdio>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open polyphase fixture");
  auto n=f.tellg();test_require(n>0 && n%4==0,"polyphase fixture size");
  std::vector<uint32_t> v(static_cast<size_t>(n)/4);f.seekg(0);
  f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read polyphase fixture");return v;
}
std::vector<uint32_t> oracle(const std::vector<uint32_t>& in,const std::vector<uint32_t>& coeff,size_t count) {
  std::vector<uint32_t> out(count);
  for(size_t i=0;i<count;++i) {
    const size_t pos=i*441/160, phase=i*441%160;float a=0,b=0,c=0,d=0;
    for(size_t j=0;j<3;++j) {
      a+=std::bit_cast<float>(in[pos+j*4])*std::bit_cast<float>(coeff[phase*12+j*4]);
      b+=std::bit_cast<float>(in[pos+j*4+1])*std::bit_cast<float>(coeff[phase*12+j*4+1]);
      c+=std::bit_cast<float>(in[pos+j*4+2])*std::bit_cast<float>(coeff[phase*12+j*4+2]);
      d+=std::bit_cast<float>(in[pos+j*4+3])*std::bit_cast<float>(coeff[phase*12+j*4+3]);
    }
    out[i]=std::bit_cast<uint32_t>((c+a)+(d+b));
  }
  return out;
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==3,"usage: resample_poly_test KERNEL_BIN FIXTURE_DIR");
  const std::string dir(argv[2]);auto inverse=read(dir+"/fft_inverse.bin"), input=read(dir+"/poly_input.bin"), coeff=read(dir+"/poly_coeff.bin"), expected=read(dir+"/stage1_output.bin");
  test_require(inverse.size()%2048==0,"inverse block shape");
  const uint32_t blocks=static_cast<uint32_t>(inverse.size()/2048);
  auto rebuild=[&] {std::vector<uint32_t> v(input.size(),0);for(size_t i=5;i<v.size();++i) {size_t x=i-5;v[i]=inverse[(x/1488)*2048+x%1488];}return v;};
  test_require(rebuild()==input,"inverse block packing matches CPU polyphase input");
  test_require(coeff.size()==160*12 && expected.size()<UINT32_MAX,"polyphase fixture shapes");
  test_require(oracle(input,coeff,expected.size())==expected,"independent CPU polyphase oracle");
  auto ctx=test_value(ZeContext::create(false));auto mod=test_value(ZeModule::load(*ctx,argv[1]));auto kernel=test_value(mod.kernel("asr_resample_poly_blocks"));
  test_require(kernel.info().spill_bytes==0 && kernel.info().private_bytes==0,"polyphase kernel spills");
  auto in=test_value(ZeBuffer::create(*ctx,inverse.size()*4,ZeMemory::device_unfilled));
  auto cf=test_value(ZeBuffer::create(*ctx,coeff.size()*4,ZeMemory::device_unfilled));
  auto out=test_value(ZeBuffer::create(*ctx,(expected.size()+32)*4,ZeMemory::device_unfilled));
  auto alias=test_value(ZeBuffer::view(in,0,std::min(in.size(),out.size())));
  auto invalid=test_value(ZeBatch::create(*ctx,1));
  test_require(!asr::record_resample_poly_blocks(invalid,kernel,in,cf,alias,blocks,0,static_cast<uint32_t>(expected.size())),"overlapping output rejected");
  test_require(!asr::record_resample_poly_blocks(invalid,kernel,in,cf,out,blocks,0,0),"empty output rejected");
  test_require(!asr::record_resample_poly_blocks(invalid,kernel,in,cf,out,blocks,UINT32_MAX,2),"phase range overflow rejected");
  test_require(!asr::record_resample_poly_blocks(invalid,kernel,in,cf,out,0,0,1),"empty block list rejected");
  test_ok(ctx->copy(cf.mapped(),coeff.data(),cf.size()));
  auto full=test_value(ZeBatch::create(*ctx,1));
  test_ok(asr::record_resample_poly_blocks(full,kernel,in,cf,out,blocks,0,static_cast<uint32_t>(expected.size())));test_ok(full.prepare());
  std::vector<uint32_t> poison(expected.size()+32,0x7fa12345), result(poison.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) {for(auto& x:inverse)x^=0x80000000u;input=rebuild();expected=oracle(input,coeff,expected.size());}
    test_ok(ctx->copy(in.mapped(),inverse.data(),in.size()));test_ok(ctx->copy(out.mapped(),poison.data(),out.size()));
    test_ok(full.run());test_ok(ctx->copy(result.data(),out.mapped(),out.size()));
    size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=result[i]!=expected[i];
    std::fprintf(stderr,"polyphase replay=%d bit_differences=%zu/%zu\n",replay,bad,expected.size());
    test_require(bad==0,"polyphase output exact");
    test_require(std::equal(result.begin()+static_cast<std::ptrdiff_t>(expected.size()),result.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"polyphase guard unchanged");
  }
  for(uint32_t first:{1u,13u,159u,160u,161u}) {
    constexpr uint32_t count=257;auto part=test_value(ZeBatch::create(*ctx,1));
    test_ok(asr::record_resample_poly_blocks(part,kernel,in,cf,out,blocks,first,count));test_ok(part.prepare());test_ok(part.run());
    test_ok(ctx->copy(result.data(),out.mapped(),size_t(count)*4));
    test_require(std::equal(result.begin(),result.begin()+count,expected.begin()+first),"split start preserves phase and output");
  }
}
