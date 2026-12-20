// Actual GGML Q/K vision RoPE graph over strided QKV rows.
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
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!in || in.tellg()!=std::streamoff(count*4)) return failure("bad capture "+path);
  std::vector<float> data(count); if(!in.seekg(0).read(reinterpret_cast<char*>(data.data()),std::streamsize(count*4))) return failure("capture read failed"); return data;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=5) return failure("usage: vision_rope_reference PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[2],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[3],"grid height")); ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[4],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const size_t rows=size_t(w)*h*4;
  ZERO_ASSIGN(input,read(std::string(argv[1])+".qkv.f32",rows*3456)); ZERO_ASSIGN(expected_q,read(std::string(argv[1])+".rope_q.f32",rows*1152)); ZERO_ASSIGN(expected_k,read(std::string(argv[1])+".rope_k.f32",rows*1152));
  std::vector<int32_t> pos(rows*4);
  for(size_t row=0;row<rows;++row) { const size_t tile=row/4; int32_t y=int32_t((tile/w)*2+(row%4)/2),x=int32_t((tile%w)*2+row%2);
    pos[row]=pos[rows*2+row]=y; pos[rows+row]=pos[rows*3+row]=x; }
  ggml_backend_load_all(); auto dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!dev) dev=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!dev) return failure("GPU unavailable");
  Owner<ggml_backend,ggml_backend_free> backend(ggml_backend_dev_init(dev,nullptr),ggml_backend_free); if(!backend) return failure("backend failed");
  Owner<ggml_context,ggml_free> context(ggml_init({16*1024*1024,nullptr,true}),ggml_free); if(!context) return failure("context failed");
  auto* x=ggml_new_tensor_2d(context.get(),GGML_TYPE_F32,3456,int64_t(rows)); auto* p=ggml_new_tensor_1d(context.get(),GGML_TYPE_I32,int64_t(rows*4));
  auto* q=ggml_view_3d(context.get(),x,72,16,int64_t(rows),72*4,3456*4,0);
  auto* k=ggml_view_3d(context.get(),x,72,16,int64_t(rows),72*4,3456*4,1152*4);
  int sections[4]={18,18,18,18};
  auto* qo=ggml_rope_multi(context.get(),q,p,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
  auto* ko=ggml_rope_multi(context.get(),k,p,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
  auto* graph=ggml_new_graph(context.get()); ggml_build_forward_expand(graph,qo); ggml_build_forward_expand(graph,ko);
  Owner<ggml_backend_buffer,ggml_backend_buffer_free> buffer(ggml_backend_alloc_ctx_tensors(context.get(),backend.get()),ggml_backend_buffer_free); if(!buffer) return failure("GPU allocation failed");
  ggml_backend_tensor_set(x,input.data(),0,input.size()*4); ggml_backend_tensor_set(p,pos.data(),0,pos.size()*4); ggml_backend_synchronize(backend.get());
  std::vector<float> actual_q(rows*1152),actual_k(rows*1152); std::cout << "sample,mode,patches,microseconds\n";
  for(uint32_t n=0;n<samples+2;++n) {
    auto start=std::chrono::steady_clock::now(); if(ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph failed");
    ggml_backend_synchronize(backend.get()); auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(qo,actual_q.data(),0,actual_q.size()*4); ggml_backend_tensor_get(ko,actual_k.data(),0,actual_k.size()*4);
    for(size_t i=0;i<actual_q.size();++i) if(std::bit_cast<uint32_t>(actual_q[i])!=std::bit_cast<uint32_t>(expected_q[i]) || std::bit_cast<uint32_t>(actual_k[i])!=std::bit_cast<uint32_t>(expected_k[i])) return failure("reference rope mismatch at "+std::to_string(i));
    if(n>=2) std::cout << n-2 << ",reference," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
