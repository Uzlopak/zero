// Generate controlled attention-only captures using the pinned ggml backend.
#include "core/status.hpp"
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <ggml.h>
#include <algorithm>
#include <cmath>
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
template<class T> [[nodiscard]] Status save(const std::string& path,const std::vector<T>& v) {
  std::ofstream out(path,std::ios::binary);
  if(!out || !out.write(reinterpret_cast<const char*>(v.data()),std::streamsize(v.size()*sizeof(T)))) return failure("capture write failed");
  return {};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=6) return failure("usage: vision_attention_probe ROW5_PREFIX OUTPUT_PREFIX GRID_W GRID_H identity|zero-q|constant-v|basis-v|basis-simple|basis-sign|basis-N");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[3],"width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[4],"height"));
  const std::string_view mode(argv[5]);
  uint32_t prefix=72;
  const bool limited=mode.starts_with("basis-") && mode!="basis-v" && mode!="basis-simple" && mode!="basis-sign";
  if(limited) { ZERO_ASSIGN(n,parse_number<uint32_t>(mode.substr(6),"basis prefix")); prefix=n; }
  if(!w || !h || uint64_t(w)*h>1024 || !prefix || prefix>72 ||
     (mode!="identity" && mode!="zero-q" && mode!="constant-v" && mode!="basis-v" && mode!="basis-simple" && mode!="basis-sign" && !limited)) return failure("invalid arguments");
  const size_t rows=size_t(w)*h*4,count=rows*1152; const std::string input(argv[1]),out(argv[2]);
  ZERO_ASSIGN(q,read<float>(input+".rope_q.f32",count)); ZERO_ASSIGN(k,read<float>(input+".rope_k.f32",count));
  ZERO_ASSIGN(qkv,read<float>(input+".qkv.f32",count*3));
  if(mode=="zero-q") std::fill(q.begin(),q.end(),0.0f);
  if(mode=="constant-v") for(size_t row=0;row<rows;++row)
    std::fill_n(qkv.data()+row*3456+2304,1152,1.0f);
  if(mode=="basis-v" || mode=="basis-simple" || mode=="basis-sign" || limited) for(size_t row=0;row<rows;++row) for(size_t channel=0;channel<1152;++channel)
    qkv[row*3456+2304+channel]=row==channel%rows?1.0f:0.0f;
  if(limited) for(size_t row=0;row<rows;++row) for(size_t head=0;head<16;++head) for(size_t c=prefix;c<72;++c) {
    q[row*1152+head*72+c]=0.0f; k[row*1152+head*72+c]=0.0f;
  }
  if(mode=="basis-simple" || mode=="basis-sign") {
    std::fill(q.begin(),q.end(),0.0f); std::fill(k.begin(),k.end(),0.0f);
    for(size_t row=0;row<rows;++row) for(size_t head=0;head<16;++head) {
      q[row*1152+head*72]=1.0f;
      k[row*1152+head*72]=mode=="basis-sign"?float(int(row%3)-1):float(int(row%31)-15)/16.0f;
    }
  }
  ggml_backend_load_all(); auto* device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!device) device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!device) return failure("GPU unavailable");
  std::unique_ptr<ggml_backend,decltype(&ggml_backend_free)> backend(ggml_backend_dev_init(device,nullptr),ggml_backend_free);
  if(!backend) return failure("backend init failed");
  std::unique_ptr<ggml_context,decltype(&ggml_free)> ctx(ggml_init({16u*1024u*1024u,nullptr,true}),ggml_free);
  if(!ctx) return failure("graph context failed");
  auto* qt=ggml_new_tensor_3d(ctx.get(),GGML_TYPE_F32,72,16,rows);
  auto* kt=ggml_new_tensor_3d(ctx.get(),GGML_TYPE_F32,72,16,rows);
  auto* qkvt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,3456,rows);
  auto* vt=ggml_view_3d(ctx.get(),qkvt,72,16,rows,72*sizeof(float),3456*sizeof(float),2304*sizeof(float));
  auto* qp=ggml_permute(ctx.get(),qt,0,2,1,3);
  auto* kp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),kt,GGML_TYPE_F16),0,2,1,3);
  auto* vp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),vt,GGML_TYPE_F16),0,2,1,3);
  auto* attention=ggml_flash_attn_ext(ctx.get(),qp,kp,vp,nullptr,1.0f/std::sqrt(72.0f),0,0);
  ggml_prec_set_acc(attention,GGML_PREC_F32);
  auto* graph=ggml_new_graph(ctx.get()); ggml_build_forward_expand(graph,attention);
  std::unique_ptr<ggml_backend_buffer,decltype(&ggml_backend_buffer_free)> buffer(
      ggml_backend_alloc_ctx_tensors(ctx.get(),backend.get()),ggml_backend_buffer_free);
  if(!buffer) return failure("graph allocation failed");
  ggml_backend_tensor_set(qt,q.data(),0,q.size()*4); ggml_backend_tensor_set(kt,k.data(),0,k.size()*4);
  ggml_backend_tensor_set(qkvt,qkv.data(),0,qkv.size()*4);
  if(ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph execution failed");
  ggml_backend_synchronize(backend.get()); std::vector<float> result(count);
  ggml_backend_tensor_get(attention,result.data(),0,result.size()*4);
  ZERO_CHECK(save(out+".rope_q.f32",q)); ZERO_CHECK(save(out+".rope_k.f32",k));
  ZERO_CHECK(save(out+".qkv.f32",qkv)); ZERO_CHECK(save(out+".kqv_out.f32",result));
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
