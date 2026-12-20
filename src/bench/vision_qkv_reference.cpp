// Actual GGML QKV graph; resident inputs and weights, readback outside timing.
#include "core/status.hpp"
#include "format/gguf.hpp"
#include <ggml.h>
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <algorithm>
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <memory>
#include <vector>
namespace {
using namespace zero;
template<class T,void (*F)(T*)> using Owner=std::unique_ptr<T,decltype(F)>;
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if (!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("bad capture "+path);
  std::vector<T> data(count); if (!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*sizeof(T)))) return failure("capture read failed"); return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=5) return failure("usage: vision_qkv_reference MMPROJ PREFIX ROWS SAMPLES");
  ZERO_ASSIGN(rows,parse_number<uint32_t>(argv[3],"rows")); ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[4],"samples"));
  if(!rows || rows>4096 || !samples || samples>10000) return failure("invalid arguments");
  ZERO_ASSIGN(input,read<float>(std::string(argv[2])+".ln1.f32",size_t(rows)*1152));
  ZERO_ASSIGN(expected,read<float>(std::string(argv[2])+".qkv.f32",size_t(rows)*3456));
  ZERO_ASSIGN(file,GgufFile::open(argv[1],false));
  auto wt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.weight",&GgufTensor::name);
  auto bt=std::ranges::find(file.tensors(),"v.blk.0.attn_qkv.bias",&GgufTensor::name);
  if(wt==file.tensors().end() || bt==file.tensors().end() || wt->type!=GgufType::F16 || bt->type!=GgufType::F32 ||
     wt->shape!=std::vector<uint64_t>{1152,3456} || bt->shape!=std::vector<uint64_t>{3456}) return failure("invalid QKV weights");
  std::vector<uint16_t> weight(1152*3456); std::vector<float> bias(3456);
  ZERO_CHECK(file.read_into(wt->byte_offset,{reinterpret_cast<uint8_t*>(weight.data()),weight.size()*2}));
  ZERO_CHECK(file.read_into(bt->byte_offset,{reinterpret_cast<uint8_t*>(bias.data()),bias.size()*4}));
  ggml_backend_load_all(); auto dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!dev) dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!dev) return failure("GPU unavailable");
  Owner<ggml_backend,ggml_backend_free> backend(ggml_backend_dev_init(dev,nullptr),ggml_backend_free); if(!backend) return failure("backend failed");
  Owner<ggml_context,ggml_free> context(ggml_init({16*1024*1024,nullptr,true}),ggml_free); if(!context) return failure("context failed");
  auto* x=ggml_new_tensor_2d(context.get(),GGML_TYPE_F32,1152,rows);
  auto* w=ggml_new_tensor_2d(context.get(),GGML_TYPE_F16,1152,3456);
  auto* b=ggml_new_tensor_1d(context.get(),GGML_TYPE_F32,3456);
  auto* out=ggml_add(context.get(),ggml_mul_mat(context.get(),w,x),b);
  auto* graph=ggml_new_graph(context.get()); ggml_build_forward_expand(graph,out);
  Owner<ggml_backend_buffer,ggml_backend_buffer_free> buffer(ggml_backend_alloc_ctx_tensors(context.get(),backend.get()),ggml_backend_buffer_free);
  if(!buffer) return failure("GPU allocation failed");
  ggml_backend_tensor_set(x,input.data(),0,input.size()*4); ggml_backend_tensor_set(w,weight.data(),0,weight.size()*2);
  ggml_backend_tensor_set(b,bias.data(),0,bias.size()*4); ggml_backend_synchronize(backend.get());
  std::vector<float> actual(expected.size()); std::cout << "sample,mode,patches,microseconds\n";
  for(uint32_t i=0;i<samples+2;++i) {
    auto start=std::chrono::steady_clock::now();
    if(ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph failed");
    ggml_backend_synchronize(backend.get()); auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(out,actual.data(),0,actual.size()*4);
    for(size_t j=0;j<actual.size();++j) if(std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j])) return failure("reference mismatch at "+std::to_string(j));
    if(i>=2) std::cout << i-2 << ",reference," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
