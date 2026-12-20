// Isolated mtmd-equivalent graph replay for the first vision attention block.
#include "core/status.hpp"
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <ggml.h>
#include <algorithm>
#include <bit>
#include <chrono>
#include <cmath>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

namespace {
using namespace zero;
template<class T> [[nodiscard]] Result<std::vector<T>> read(const std::string& path, size_t count) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(count*sizeof(T))) return failure("invalid capture " + path);
  std::vector<T> values(count);
  if (!in.seekg(0).read(reinterpret_cast<char*>(values.data()),std::streamsize(values.size()*sizeof(T))))
    return failure("capture read failed " + path);
  return values;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=6) return failure("usage: vision_attention_baseline ROW5_PREFIX ROW6_PREFIX GRID_W GRID_H SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[3],"grid width"));
  ZERO_ASSIGN(h,parse_number<uint32_t>(argv[4],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[5],"samples"));
  if (!w || !h || uint64_t(w)*h>1024 || !samples || samples>10000) return failure("invalid arguments");
  const size_t rows=size_t(w)*h*4, elements=rows*1152;
  const std::string row5(argv[1]), row6(argv[2]);
  ZERO_ASSIGN(q,read<float>(row5+".rope_q.f32",elements));
  ZERO_ASSIGN(k,read<float>(row5+".rope_k.f32",elements));
  ZERO_ASSIGN(qkv,read<float>(row5+".qkv.f32",elements*3));
  ZERO_ASSIGN(residual,read<float>(row6+".input.f32",elements));
  ZERO_ASSIGN(expected,read<float>(row6+".ffn_inp.f32",elements));
  ZERO_ASSIGN(weights,read<uint16_t>(row6+".projection_weight.f16",1152*1152));
  ZERO_ASSIGN(bias,read<float>(row6+".projection_bias.f32",1152));
  ggml_backend_load_all();
  auto* device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if (!device) device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if (!device) return failure("GPU backend unavailable");
  std::unique_ptr<ggml_backend,decltype(&ggml_backend_free)> backend(ggml_backend_dev_init(device,nullptr),ggml_backend_free);
  if (!backend) return failure("backend init failed");
  std::unique_ptr<ggml_context,decltype(&ggml_free)> ctx(ggml_init({16u*1024u*1024u,nullptr,true}),ggml_free);
  if (!ctx) return failure("graph context init failed");
  auto* qt=ggml_new_tensor_3d(ctx.get(),GGML_TYPE_F32,72,16,rows);
  auto* kt=ggml_new_tensor_3d(ctx.get(),GGML_TYPE_F32,72,16,rows);
  auto* qkvt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,3456,rows);
  auto* vt=ggml_view_3d(ctx.get(),qkvt,72,16,rows,72*sizeof(float),3456*sizeof(float),2304*sizeof(float));
  auto* wt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,1152,1152);
  auto* bt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* rt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,1152,rows);
  auto* qp=ggml_permute(ctx.get(),qt,0,2,1,3);
  auto* kp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),kt,GGML_TYPE_F16),0,2,1,3);
  auto* vp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),vt,GGML_TYPE_F16),0,2,1,3);
  auto* attention=ggml_flash_attn_ext(ctx.get(),qp,kp,vp,nullptr,1.0f/std::sqrt(72.0f),0,0);
  ggml_prec_set_acc(attention,GGML_PREC_F32);
  auto* matrix=ggml_reshape_2d(ctx.get(),attention,1152,rows);
  auto* output=ggml_add(ctx.get(),ggml_add(ctx.get(),ggml_mul_mat(ctx.get(),wt,matrix),bt),rt);
  auto* graph=ggml_new_graph(ctx.get()); ggml_build_forward_expand(graph,output);
  std::unique_ptr<ggml_backend_buffer,decltype(&ggml_backend_buffer_free)> buffer(
      ggml_backend_alloc_ctx_tensors(ctx.get(),backend.get()),ggml_backend_buffer_free);
  if (!buffer) return failure("graph allocation failed");
  ggml_backend_tensor_set(qt,q.data(),0,q.size()*4); ggml_backend_tensor_set(kt,k.data(),0,k.size()*4);
  ggml_backend_tensor_set(qkvt,qkv.data(),0,qkv.size()*4); ggml_backend_tensor_set(wt,weights.data(),0,weights.size()*2);
  ggml_backend_tensor_set(bt,bias.data(),0,bias.size()*4); ggml_backend_tensor_set(rt,residual.data(),0,residual.size()*4);
  std::vector<float> actual(elements);
  std::cout << "sample,patches,microseconds\n";
  for (uint32_t i=0;i<samples+2;++i) {
    const auto start=std::chrono::steady_clock::now();
    if (ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph execution failed");
    ggml_backend_synchronize(backend.get());
    const auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(output,actual.data(),0,actual.size()*4);
    for (size_t j=0;j<elements;++j)
      if (std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j]))
        return failure("output mismatch at " + std::to_string(j));
    if (i>=2) std::cout << i-2 << ',' << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if (!s) std::cerr << s.error().message << '\n'; return s?0:1; }
