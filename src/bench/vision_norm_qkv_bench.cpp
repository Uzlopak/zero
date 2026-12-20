// Native QKV projection; resident inputs and weights, readback outside timing.
#include "qwen-vl/qkv.hpp"
#include "qwen-vl/qkv_packed.hpp"
#include "qwen-vl/layer_norm.hpp"
#include "qwen-vl/layer_norm_pack.hpp"
#include "qwen-vl/vision_rope.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <vector>
namespace {
using namespace zero;
using namespace zero::vl;
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if (!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("bad capture "+path);
  std::vector<T> data(count); if(!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(T)))) return failure("capture read failed"); return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=7) return failure("usage: vision_qkv_bench KERNELS MMPROJ PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[6],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const VisionGrid grid{w,h}; const size_t rows=size_t(w)*h*4;
  ZERO_ASSIGN(input,read<float>(std::string(argv[3])+".input.f32",rows*1152));
  ZERO_ASSIGN(norm_scale,read<float>(std::string(argv[3])+".norm_weight.f32",1152));
  ZERO_ASSIGN(norm_bias,read<float>(std::string(argv[3])+".norm_bias.f32",1152));
  ZERO_ASSIGN(expected,read<float>(std::string(argv[3])+".qkv.f32",rows*3456));
  const bool rope=std::getenv("ZERO_VL_INCLUDE_ROPE") && *std::getenv("ZERO_VL_INCLUDE_ROPE");
  if(rope) {
    ZERO_ASSIGN(q,read<float>(std::string(argv[3])+".rope_q.f32",rows*1152));
    ZERO_ASSIGN(k,read<float>(std::string(argv[3])+".rope_k.f32",rows*1152));
    for(size_t row=0;row<rows;++row) for(size_t c=0;c<1152;++c) {
      expected[row*3456+c]=q[row*1152+c]; expected[row*3456+1152+c]=k[row*1152+c];
    }
  }
  ZERO_ASSIGN(file,GgufFile::open(argv[2],false));
  auto wt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.weight",&GgufTensor::name);
  auto bt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.bias",&GgufTensor::name);
  if(wt==file.tensors().end() || bt==file.tensors().end() || wt->type!=GgufType::F16 || bt->type!=GgufType::F32 ||
     wt->shape!=std::vector<uint64_t>{1152,3456} || bt->shape!=std::vector<uint64_t>{3456}) return failure("invalid QKV weights");
  std::vector<uint16_t> weight(1152*3456); std::vector<float> bias(3456);
  ZERO_CHECK(file.read_into(wt->byte_offset,{reinterpret_cast<uint8_t*>(weight.data()),weight.size()*2}));
  ZERO_CHECK(file.read_into(bt->byte_offset,{reinterpret_cast<uint8_t*>(bias.data()),bias.size()*4}));
  const bool packed=std::getenv("ZERO_VL_QKV_PACKED") && *std::getenv("ZERO_VL_QKV_PACKED");
  const bool fused=std::getenv("ZERO_VL_NORM_FUSED") && *std::getenv("ZERO_VL_NORM_FUSED");
  if(!packed) return failure("combined benchmark requires packed QKV");
  const char* kernel_name=std::getenv("ZERO_VL_QKV_KERNEL");
  const char* pack_name=std::getenv("ZERO_VL_QKV_PACK_KERNEL");
  ZERO_ASSIGN(ctx,ZeContext::create()); ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ctx,argv[1],packed?(kernel_name?kernel_name:"vl_qkv_packed64_slm"):"vl_qkv"));
  ZERO_ASSIGN(pack,Qwen4ZeKernel::load(*ctx,argv[1],pack_name?pack_name:"vl_qkv_pack"));
  ZERO_ASSIGN(norm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8"));
  ZERO_ASSIGN(norm_pack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_pack"));
  ZERO_ASSIGN(rope_kernel,Qwen4ZeKernel::load(*ctx,argv[1],"vl_vision_rope_joint"));
  ZERO_ASSIGN(x,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(weights,ZeBuffer::create(*ctx,weight.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(b,ZeBuffer::create(*ctx,bias.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(out,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(workspace,ZeBuffer::create(*ctx,input.size()*2,ZeMemory::device_unfilled));
  ZERO_ASSIGN(norm_output,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(ns,ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(nb,ZeBuffer::create(*ctx,1152*4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(x.mapped(),input.data(),x.size()));
  ZERO_CHECK(ctx->copy(weights.mapped(),weight.data(),weights.size()));
  ZERO_CHECK(ctx->copy(b.mapped(),bias.data(),b.size()));
  ZERO_CHECK(ctx->copy(ns.mapped(),norm_scale.data(),ns.size())); ZERO_CHECK(ctx->copy(nb.mapped(),norm_bias.data(),nb.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,4));
  if(fused) {
    ZERO_CHECK(record_layer_norm_pack(*ctx,batch,norm_pack.kernel,grid,x,ns,nb,workspace));
    ZERO_CHECK(record_qkv_from_packed(*ctx,batch,kernel.kernel,grid,workspace,weights,b,out));
  } else {
    ZERO_CHECK(record_layer_norm(*ctx,batch,norm.kernel,grid,x,ns,nb,norm_output));
    ZERO_CHECK(record_qkv_packed(*ctx,batch,pack.kernel,kernel.kernel,grid,norm_output,weights,b,workspace,out));
  }
  if(rope) ZERO_CHECK(record_vision_rope(*ctx,batch,rope_kernel.kernel,grid,out));
  ZERO_CHECK(batch.prepare());
  std::vector<float> actual(expected.size()); std::cout << "sample,mode,patches,microseconds\n";
  for(uint32_t i=0;i<samples+2;++i) {
    auto start=std::chrono::steady_clock::now(); ZERO_CHECK(batch.run()); auto end=std::chrono::steady_clock::now();
    ZERO_CHECK(ctx->copy(actual.data(),out.mapped(),out.size()));
    for(size_t j=0;j<actual.size();++j) if(std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j])) return failure("native mismatch at "+std::to_string(j));
    if(i>=2) std::cout << i-2 << ",native," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
