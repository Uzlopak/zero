// Standalone mtmd/GGML LayerNorm reference; all data is resident before timing.
#include "core/status.hpp"
#include <ggml.h>
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <memory>
#include <vector>
namespace {
using namespace zero;
template<class T,void (*F)(T*)> using Owner=std::unique_ptr<T,decltype(F)>;
[[nodiscard]] Result<std::vector<float>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(count*4)) return failure("bad capture "+path);
  std::vector<float> data(count);
  if (!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))) return failure("capture read failed");
  return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=4) return failure("usage: vision_layer_norm_reference PREFIX ROWS SAMPLES");
  ZERO_ASSIGN(rows,parse_number<uint32_t>(argv[2],"rows")); ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[3],"samples"));
  if (!rows || rows>4096 || !samples || samples>10000) return failure("invalid arguments");
  const size_t count=size_t(rows)*1152;
  ZERO_ASSIGN(input,read(std::string(argv[1])+".input.f32",count));
  ZERO_ASSIGN(scale,read(std::string(argv[1])+".norm_weight.f32",1152));
  ZERO_ASSIGN(bias,read(std::string(argv[1])+".norm_bias.f32",1152));
  ZERO_ASSIGN(expected,read(std::string(argv[1])+".ln1.f32",count));
  ggml_backend_load_all();
  auto dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if (!dev) dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if (!dev) return failure("GPU backend unavailable");
  Owner<ggml_backend,ggml_backend_free> backend(ggml_backend_dev_init(dev,nullptr),ggml_backend_free);
  if (!backend) return failure("backend init failed");
  Owner<ggml_context,ggml_free> context(ggml_init({16*1024*1024,nullptr,true}),ggml_free);
  if (!context) return failure("graph context failed");
  auto* x=ggml_new_tensor_2d(context.get(),GGML_TYPE_F32,1152,rows);
  auto* s=ggml_new_tensor_1d(context.get(),GGML_TYPE_F32,1152);
  auto* b=ggml_new_tensor_1d(context.get(),GGML_TYPE_F32,1152);
  auto* result=ggml_add(context.get(),ggml_mul(context.get(),ggml_norm(context.get(),x,1e-6f),s),b);
  auto* graph=ggml_new_graph(context.get()); ggml_build_forward_expand(graph,result);
  Owner<ggml_backend_buffer,ggml_backend_buffer_free> buffer(ggml_backend_alloc_ctx_tensors(context.get(),backend.get()),ggml_backend_buffer_free);
  if (!buffer) return failure("GPU allocation failed");
  ggml_backend_tensor_set(x,input.data(),0,input.size()*4); ggml_backend_tensor_set(s,scale.data(),0,scale.size()*4);
  ggml_backend_tensor_set(b,bias.data(),0,bias.size()*4); ggml_backend_synchronize(backend.get());
  std::vector<float> actual(count);
  std::cout << "sample,mode,patches,microseconds\n";
  for (uint32_t i=0;i<samples+2;++i) {
    const auto start=std::chrono::steady_clock::now();
    if (ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph failed");
    ggml_backend_synchronize(backend.get());
    const auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(result,actual.data(),0,actual.size()*4);
    for (size_t j=0;j<count;++j) if (std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j]))
      return failure("reference mismatch at "+std::to_string(j));
    if (i>=2) std::cout << i-2 << ",reference," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
