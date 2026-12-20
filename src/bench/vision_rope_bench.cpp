// In-place strided Q/K RoPE; input reset and complete validation are outside timing.
#include "qwen-vl/vision_rope.hpp"
#include "runner/kernel.hpp"
#include <bit>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <vector>
namespace {
using namespace zero;
using namespace zero::vl;
[[nodiscard]] Result<std::vector<float>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!in || in.tellg()!=std::streamoff(count*4)) return failure("invalid capture "+path);
  std::vector<float> data(count); if(!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))) return failure("capture read failed"); return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=6) return failure("usage: vision_rope_bench KERNELS PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[3],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[4],"grid height")); ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[5],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const VisionGrid grid{w,h}; const size_t rows=size_t(w)*h*4;
  ZERO_ASSIGN(input,read(std::string(argv[2])+".qkv.f32",rows*3456)); ZERO_ASSIGN(q,read(std::string(argv[2])+".rope_q.f32",rows*1152)); ZERO_ASSIGN(k,read(std::string(argv[2])+".rope_k.f32",rows*1152));
  const char* name=std::getenv("ZERO_VL_ROPE_KERNEL");
  ZERO_ASSIGN(ctx,ZeContext::create()); ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ctx,argv[1],name?name:"vl_vision_rope_joint"));
  ZERO_ASSIGN(data,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1));
  ZERO_CHECK(record_vision_rope(*ctx,batch,kernel.kernel,grid,data));
  ZERO_CHECK(batch.prepare());
  std::vector<float> actual(input.size()); std::cout << "sample,mode,patches,microseconds\n";
  for(uint32_t n=0;n<samples+2;++n) {
    ZERO_CHECK(ctx->copy(data.mapped(),input.data(),data.size()));
    auto start=std::chrono::steady_clock::now(); ZERO_CHECK(batch.run()); auto end=std::chrono::steady_clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),data.mapped(),data.size()));
    for(size_t row=0;row<rows;++row) for(size_t c=0;c<3456;++c) {
      float e=c<1152?q[row*1152+c]:c<2304?k[row*1152+c-1152]:input[row*3456+c]; size_t i=row*3456+c;
      if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(e)) return failure("rope mismatch at "+std::to_string(i));
    }
    if(n>=2) std::cout << n-2 << ",native," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
