#include "core/status.hpp"
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <ggml.h>
#include <bit>
#include <chrono>
#include <fstream>
#include <iostream>
#include <memory>
#include <vector>
namespace {
using namespace zero;
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path,size_t count) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  if(!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture "+path);
  std::vector<T> v(count);
  if(!in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(v.size()*sizeof(T)))) return failure("capture read failed");
  return v;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=5) return failure("usage: vision_attention_projection_baseline PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[2],"width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[3],"height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[4],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const size_t rows=size_t(w)*h*4,count=rows*1152; const std::string prefix(argv[1]);
  ZERO_ASSIGN(input,read<float>(prefix+".kqv_out.f32",count));
  ZERO_ASSIGN(weight,read<uint16_t>(prefix+".projection_weight.f16",1152*1152));
  ZERO_ASSIGN(bias,read<float>(prefix+".projection_bias.f32",1152));
  ZERO_ASSIGN(residual,read<float>(prefix+".input.f32",count));
  ZERO_ASSIGN(expected,read<float>(prefix+".ffn_inp.f32",count));
  ggml_backend_load_all(); auto* device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!device) device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!device) return failure("GPU unavailable");
  std::unique_ptr<ggml_backend,decltype(&ggml_backend_free)> backend(ggml_backend_dev_init(device,nullptr),ggml_backend_free);
  if(!backend) return failure("backend init failed");
  std::unique_ptr<ggml_context,decltype(&ggml_free)> ctx(ggml_init({16u*1024u*1024u,nullptr,true}),ggml_free);
  if(!ctx) return failure("graph context failed");
  auto* x=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,1152,rows);
  auto* wt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,1152,1152);
  auto* bt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* rt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,1152,rows);
  auto* out=ggml_add(ctx.get(),ggml_add(ctx.get(),ggml_mul_mat(ctx.get(),wt,x),bt),rt);
  auto* graph=ggml_new_graph(ctx.get()); ggml_build_forward_expand(graph,out);
  std::unique_ptr<ggml_backend_buffer,decltype(&ggml_backend_buffer_free)> buffer(
      ggml_backend_alloc_ctx_tensors(ctx.get(),backend.get()),ggml_backend_buffer_free);
  if(!buffer) return failure("graph allocation failed");
  ggml_backend_tensor_set(x,input.data(),0,input.size()*4); ggml_backend_tensor_set(wt,weight.data(),0,weight.size()*2);
  ggml_backend_tensor_set(bt,bias.data(),0,bias.size()*4); ggml_backend_tensor_set(rt,residual.data(),0,residual.size()*4);
  std::vector<float> actual(count); std::cout << "sample,patches,microseconds\n";
  for(uint32_t i=0;i<samples+2;++i) {
    auto start=std::chrono::steady_clock::now();
    if(ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph execution failed");
    ggml_backend_synchronize(backend.get()); auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(out,actual.data(),0,actual.size()*4);
    for(size_t j=0;j<count;++j) if(std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j]))
      return failure("output mismatch at "+std::to_string(j));
    if(i>=2) std::cout << i-2 << ',' << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
