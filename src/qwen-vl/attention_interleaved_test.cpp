#include "qwen-vl/attention_interleaved.hpp"
#include "core/test_support.hpp"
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
  test_require(bool(in) && in.tellg()==std::streamoff(count*4),"capture size");
  std::vector<float> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))),"capture read");
  return data;
}
}
int main(int argc,char** argv) {
  test_require(argc==6 || argc==7,"usage: attention_test KERNELS ROW5_PREFIX ROW6_PREFIX GRID_W GRID_H [ZERO_Q_PREFIX]");
  const auto w=test_value(parse_number<uint32_t>(argv[4],"width"));
  const auto h=test_value(parse_number<uint32_t>(argv[5],"height"));
  test_require(w && h && uint64_t(w)*h<=1024,"grid");
  const size_t rows=size_t(w)*h*4,count=rows*1152;
  auto qkv=read(std::string(argv[2])+".qkv.f32",count*3);
  const auto q=read(std::string(argv[2])+".rope_q.f32",count);
  const auto k=read(std::string(argv[2])+".rope_k.f32",count);
  const auto expected=read(std::string(argv[3])+".kqv_out.f32",count);
  for (size_t r=0;r<rows;++r) {
    std::copy_n(q.data()+r*1152,1152,qkv.data()+r*3456);
    std::copy_n(k.data()+r*1152,1152,qkv.data()+r*3456+1152);
  }
  auto ctx=test_value(ZeContext::create());
  auto pack=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleave_nr"));
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vl_attention_interleaved_nr128"));
  test_require(pack.kernel.info().spill_bytes==0,"attention pack spills");
  test_require(kernel.kernel.info().spill_bytes==0,"attention spills");
  auto input=test_value(ZeBuffer::create(*ctx,qkv.size()*4,ZeMemory::device_unfilled));
  auto guard=test_value(ZeBuffer::create(*ctx,expected.size()*4+128,ZeMemory::device_unfilled));
  auto output=test_value(ZeBuffer::view(guard,64,expected.size()*4));
  const size_t scratch_words=16*((rows+127)/128)*16*320+16*((rows+127)/128)*8*576;
  auto scratch=test_value(ZeBuffer::create(*ctx,scratch_words*4,ZeMemory::device_unfilled));
  std::vector<uint32_t> scratch_poison(scratch_words,0xdeadbeef);
  std::vector<uint32_t> poison(guard.size()/4,0xdeadbeef);
  test_ok(ctx->copy(guard.mapped(),poison.data(),guard.size()));
  test_ok(ctx->copy(input.mapped(),qkv.data(),input.size()));
  auto batch=test_value(ZeBatch::create(*ctx,2));
  test_require(!record_attention_interleaved(*ctx,batch,pack.kernel,kernel.kernel,{0,1},input,scratch,output),"reject empty grid");
  test_require(!record_attention_interleaved(*ctx,batch,pack.kernel,kernel.kernel,{w,h},input,scratch,input),"reject alias");
  auto short_input=test_value(ZeBuffer::view(input,0,input.size()-4));
  test_require(!record_attention_interleaved(*ctx,batch,pack.kernel,kernel.kernel,{w,h},short_input,scratch,output),"reject short input");
  auto short_scratch=test_value(ZeBuffer::view(scratch,0,scratch.size()-4));
  test_require(!record_attention_interleaved(*ctx,batch,pack.kernel,kernel.kernel,{w,h},input,short_scratch,output),"reject short workspace");
  test_ok(record_attention_interleaved(*ctx,batch,pack.kernel,kernel.kernel,{w,h},input,scratch,output));
  test_ok(batch.prepare());
  const auto check=[&](const std::vector<float>& want) {
    test_ok(ctx->copy(scratch.mapped(),scratch_poison.data(),scratch.size()));
    test_ok(batch.run()); std::vector<float> actual(count);
    test_ok(ctx->copy(actual.data(),output.mapped(),output.size()));
    size_t errors=0,first=0;
    for (size_t i=0;i<count;++i) if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(want[i])) {
      if (!errors) first=i;
      ++errors;
    }
    if (errors) std::cerr << "attention mismatches=" << errors << " first=" << first << " actual=0x"
                          << std::hex << std::bit_cast<uint32_t>(actual[first]) << " expected=0x"
                          << std::bit_cast<uint32_t>(want[first]) << '\n';
    test_require(errors==0,"attention mismatch");
  };
  check(expected); check(expected);
  if(argc==7) {
    for(size_t row=0;row<rows;++row) std::fill_n(qkv.data()+row*3456,1152,0.0f);
    test_ok(ctx->copy(input.mapped(),qkv.data(),input.size()));
    check(read(std::string(argv[6])+".kqv_out.f32",count));
  }
  test_ok(ctx->copy(poison.data(),guard.mapped(),guard.size()));
  for(size_t i=0;i<16;++i) test_require(poison[i]==0xdeadbeef && poison[poison.size()-1-i]==0xdeadbeef,"attention guard");
}
