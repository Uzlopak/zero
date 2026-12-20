#include "qwen-vl/merger_fused.hpp"
#include "qwen-vl/merger_prepacked.hpp"
#include "core/status.hpp"
#include "format/gguf.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <chrono>
#include <bit>
#include <fstream>
#include <iostream>
#include <vector>
using namespace zero;
using namespace zero::vl;
namespace {
Result<std::vector<uint8_t>> tensor(const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  auto it=std::ranges::find(f.tensors(),name,&GgufTensor::name);
  if(!(it!=f.tensors().end() && it->type==type && it->shape==shape)) return failure("merger weight");
  std::vector<uint8_t> v(it->byte_size); ZERO_CHECK(f.read_into(it->byte_offset,v)); return v;
}
Result<std::vector<float>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!(in && in.tellg()==std::streamoff(count*4))) return failure("capture size");
  std::vector<float> v(count); if(!(bool(in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(count*4))))) return failure("capture read"); return v;
}
Result<ZeBuffer> upload(ZeContext& ctx,const std::vector<uint8_t>& v) {
  ZERO_ASSIGN(b,ZeBuffer::create(ctx,v.size(),ZeMemory::device_unfilled)); ZERO_CHECK(ctx.copy(b.mapped(),v.data(),v.size())); return b;
}
Result<ZeBuffer> upload_tensor(ZeContext& ctx,const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  ZERO_ASSIGN(data,tensor(f,name,type,std::move(shape))); return upload(ctx,data);
}
}
[[nodiscard]] Status run_bench(int argc,char** argv) {
  if(!(argc==6)) return failure("usage: merger_test KERNELS MMPROJ PREFIX GRID_W GRID_H");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"grid height"));
  if(!(w && h && uint64_t(w)*h<=1024)) return failure("grid"); const size_t rows=size_t(w)*h;
  ZERO_ASSIGN(input,read(std::string(argv[3])+".residual.f32",rows*4608)); ZERO_ASSIGN(expected,read(std::string(argv[3])+".output.f32",rows*2048));
  ZERO_ASSIGN(file,GgufFile::open(argv[2])); ZERO_ASSIGN(ctx,ZeContext::create());
  ZERO_ASSIGN(nw,upload_tensor(*ctx,file,"v.post_ln.weight",GgufType::F32,{1152}));
  ZERO_ASSIGN(nb,upload_tensor(*ctx,file,"v.post_ln.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(upw,upload_tensor(*ctx,file,"mm.0.weight",GgufType::F16,{4608,4608}));
  ZERO_ASSIGN(upb,upload_tensor(*ctx,file,"mm.0.bias",GgufType::F32,{4608}));
  ZERO_ASSIGN(downw,upload_tensor(*ctx,file,"mm.2.weight",GgufType::F16,{4608,2048}));
  ZERO_ASSIGN(downb,upload_tensor(*ctx,file,"mm.2.bias",GgufType::F32,{2048}));
  ZERO_ASSIGN(norm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_layer_norm_simd8"));
  ZERO_ASSIGN(mm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul"));
  ZERO_ASSIGN(bias,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_bias"));
  ZERO_ASSIGN(gelu,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_gelu_mad"));
  ZERO_ASSIGN(pack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_pack"));
  ZERO_ASSIGN(prepack,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_input_pack"));
  ZERO_ASSIGN(slm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul_slm"));
  if(!(slm.kernel.info().spill_bytes==0)) return failure("slm spills");
  ZERO_ASSIGN(init,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_input_pack_init"));
  ZERO_ASSIGN(bias_finite,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_bias_finite"));
  if(!(init.kernel.info().spill_bytes==0 && bias_finite.kernel.info().spill_bytes==0)) return failure("fused kernels spill");
  ZERO_ASSIGN(packed_mm,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_matmul_packed"));
  ZERO_ASSIGN(finite,Qwen4ZeKernel::load(*ctx,argv[1],"vl_merger_finite"));
  ZERO_ASSIGN(x,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(scratch0,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(scratch1,ZeBuffer::create(*ctx,input.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(output,ZeBuffer::create(*ctx,expected.size()*4,ZeMemory::device_unfilled));
  ZERO_ASSIGN(flag,ZeBuffer::create(*ctx,4,ZeMemory::device_unfilled));
  ZERO_CHECK(ctx->copy(x.mapped(),input.data(),x.size()));
  MergerKernels kernels{norm.kernel,mm.kernel,bias.kernel,gelu.kernel,finite.kernel};
  MergerWeights weights{nw,nb,upw,upb,downw,downb};
  ZERO_ASSIGN(standard,ZeBatch::create(*ctx,7));
  ZERO_ASSIGN(packed,ZeBatch::create(*ctx,7));
  ZERO_CHECK(record_merger_prepacked(*ctx,standard,{w,h},{kernels,pack.kernel,slm.kernel,prepack.kernel},weights,x,scratch0,scratch1,output,flag));
  ZERO_CHECK(record_merger_fused(*ctx,packed,{w,h},{norm.kernel,pack.kernel,slm.kernel,init.kernel,bias_finite.kernel},weights,x,scratch0,scratch1,output,flag));
  ZERO_CHECK(standard.prepare()); ZERO_CHECK(packed.prepare());
  for(auto* batch : {&standard,&packed}) {
    ZERO_CHECK(batch->run()); std::vector<float> actual(expected.size()); uint32_t ok=0;
    ZERO_CHECK(ctx->copy(actual.data(),output.mapped(),output.size())); ZERO_CHECK(ctx->copy(&ok,flag.mapped(),4));
    for(size_t i=0;i<actual.size();++i) if(!(std::bit_cast<uint32_t>(actual[i])==std::bit_cast<uint32_t>(expected[i]))) return failure("merger correctness");
    if(!(ok==1)) return failure("finite flag");
  }
  bool reverse=std::getenv("ZERO_MERGER_REVERSE")!=nullptr;
  std::cout << "sample,mode,microseconds\n";
  for(int sample=0;sample<21;++sample) for(int turn=0;turn<2;++turn) {
    bool trial=(sample+turn+(reverse?1:0))%2; auto* batch=trial?&packed:&standard;
    auto begin=std::chrono::steady_clock::now(); ZERO_CHECK(batch->run()); auto end=std::chrono::steady_clock::now();
    std::cout << sample << "," << (trial?"fused":"separate") << "," << std::chrono::duration<double,std::micro>(end-begin).count() << "\n";
  }
  return {};
}
int main(int argc,char** argv) { auto s=run_bench(argc,argv); if(!s) std::cerr << s.error().message << "\n"; return s?0:1; }
