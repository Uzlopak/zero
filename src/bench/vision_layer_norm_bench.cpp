// Native LayerNorm stage benchmark, with output validation outside the timer.
#include "qwen-vl/layer_norm.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <vector>
namespace {
using namespace zero;
using namespace zero::vl;
[[nodiscard]] Result<std::vector<float>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(count*4)) return failure("bad capture "+path);
  std::vector<float> data(count);
  if (!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))) return failure("capture read failed");
  return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=6) return failure("usage: vision_layer_norm_bench KERNELS PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[3],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[4],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[5],"samples"));
  if (!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const VisionGrid grid{w,h}; const size_t rows=size_t(w)*h*4,count=rows*1152;
  ZERO_ASSIGN(input,read(std::string(argv[2])+".input.f32",count));
  ZERO_ASSIGN(scale,read(std::string(argv[2])+".norm_weight.f32",1152));
  ZERO_ASSIGN(bias,read(std::string(argv[2])+".norm_bias.f32",1152));
  ZERO_ASSIGN(expected,read(std::string(argv[2])+".ln1.f32",count));
  ZERO_ASSIGN(ctx,ZeContext::create()); ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8"));
  ZERO_ASSIGN(x,ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(s,ZeBuffer::create(*ctx,scale.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,count*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(x.mapped(),input.data(),x.size())); ZERO_CHECK(ctx->copy(s.mapped(),scale.data(),s.size()));
  ZERO_CHECK(ctx->copy(b.mapped(),bias.data(),b.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1)); ZERO_CHECK(record_layer_norm(*ctx,batch,kernel.kernel,grid,x,s,b,out)); ZERO_CHECK(batch.prepare());
  std::vector<float> actual(count); std::cout << "sample,mode,patches,microseconds\n";
  for (uint32_t i=0;i<samples+2;++i) {
    const auto start=std::chrono::steady_clock::now(); ZERO_CHECK(batch.run()); const auto end=std::chrono::steady_clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    for (size_t j=0;j<count;++j) if (std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j]))
      return failure("native mismatch at "+std::to_string(j));
    if (i>=2) std::cout << i-2 << ",native," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
