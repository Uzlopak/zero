// Actual GGML QKV graph; resident inputs and weights, readback outside timing.
#include "core/status.hpp"
#include "format/gguf.hpp"
#include <ggml.h>
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdlib>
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
  ZERO_ASSIGN(input,read<float>(std::string(argv[2])+".input.f32",size_t(rows)*1152));
  ZERO_ASSIGN(norm_scale,read<float>(std::string(argv[2])+".norm_weight.f32",1152));
  ZERO_ASSIGN(norm_bias,read<float>(std::string(argv[2])+".norm_bias.f32",1152));
  ZERO_ASSIGN(expected,read<float>(std::string(argv[2])+".qkv.f32",size_t(rows)*3456));
  const bool rope=std::getenv("ZERO_VL_INCLUDE_ROPE") && *std::getenv("ZERO_VL_INCLUDE_ROPE");
  std::vector<float> expected_q,expected_k;
  if(rope) {
    ZERO_ASSIGN(q,read<float>(std::string(argv[2])+".rope_q.f32",size_t(rows)*1152)); expected_q=std::move(q);
    ZERO_ASSIGN(k,read<float>(std::string(argv[2])+".rope_k.f32",size_t(rows)*1152)); expected_k=std::move(k);
  }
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
  auto* ns=ggml_new_tensor_1d(context.get(),GGML_TYPE_F32,1152);
  auto* nb=ggml_new_tensor_1d(context.get(),GGML_TYPE_F32,1152);
  auto* norm=ggml_add(context.get(),ggml_mul(context.get(),ggml_norm(context.get(),x,1e-6f),ns),nb);
  auto* out=ggml_add(context.get(),ggml_mul_mat(context.get(),w,norm),b);
  ggml_tensor *positions=nullptr,*qo=nullptr,*ko=nullptr;
  std::vector<int32_t> pos;
  if(rope) {
    const char* width_text=std::getenv("ZERO_VL_QKV_GRID_W");
    if(!width_text) return failure("rope needs ZERO_VL_QKV_GRID_W");
    ZERO_ASSIGN(grid_w,parse_number<uint32_t>(width_text,"grid width"));
    if(!grid_w || rows%(grid_w*4)) return failure("invalid rope grid");
    pos.resize(size_t(rows)*4);
    for(size_t row=0;row<rows;++row) { const size_t tile=row/4; int32_t y=int32_t((tile/grid_w)*2+(row%4)/2),xcoord=int32_t((tile%grid_w)*2+row%2);
      pos[row]=pos[size_t(rows)*2+row]=y; pos[size_t(rows)+row]=pos[size_t(rows)*3+row]=xcoord; }
    positions=ggml_new_tensor_1d(context.get(),GGML_TYPE_I32,int64_t(size_t(rows)*4));
    auto* q=ggml_view_3d(context.get(),out,72,16,rows,72*4,3456*4,0);
    auto* k=ggml_view_3d(context.get(),out,72,16,rows,72*4,3456*4,1152*4);
    int sections[4]={18,18,18,18};
    qo=ggml_rope_multi(context.get(),q,positions,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
    ko=ggml_rope_multi(context.get(),k,positions,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
  }
  auto* graph=ggml_new_graph(context.get());
  if(rope) { ggml_build_forward_expand(graph,qo); ggml_build_forward_expand(graph,ko); }
  else ggml_build_forward_expand(graph,out);
  Owner<ggml_backend_buffer,ggml_backend_buffer_free> buffer(ggml_backend_alloc_ctx_tensors(context.get(),backend.get()),ggml_backend_buffer_free);
  if(!buffer) return failure("GPU allocation failed");
  ggml_backend_tensor_set(x,input.data(),0,input.size()*4); ggml_backend_tensor_set(w,weight.data(),0,weight.size()*2);
  ggml_backend_tensor_set(b,bias.data(),0,bias.size()*4); ggml_backend_synchronize(backend.get());
  ggml_backend_tensor_set(ns,norm_scale.data(),0,norm_scale.size()*4); ggml_backend_tensor_set(nb,norm_bias.data(),0,norm_bias.size()*4);
  if(rope) ggml_backend_tensor_set(positions,pos.data(),0,pos.size()*4);
  ggml_backend_synchronize(backend.get());
  std::vector<float> actual(expected.size()); std::cout << "sample,mode,patches,microseconds\n";
  for(uint32_t i=0;i<samples+2;++i) {
    auto start=std::chrono::steady_clock::now();
    if(ggml_backend_graph_compute(backend.get(),graph)!=GGML_STATUS_SUCCESS) return failure("graph failed");
    ggml_backend_synchronize(backend.get()); auto end=std::chrono::steady_clock::now();
    ggml_backend_tensor_get(out,actual.data(),0,actual.size()*4);
    for(size_t j=0;j<actual.size();++j) if(std::bit_cast<uint32_t>(actual[j])!=std::bit_cast<uint32_t>(expected[j])) return failure("reference mismatch at "+std::to_string(j));
    if(rope) {
      std::vector<float> q(expected_q.size()),k(expected_k.size());
      ggml_backend_tensor_get(qo,q.data(),0,q.size()*4); ggml_backend_tensor_get(ko,k.data(),0,k.size()*4);
      for(size_t j=0;j<q.size();++j) if(std::bit_cast<uint32_t>(q[j])!=std::bit_cast<uint32_t>(expected_q[j]) || std::bit_cast<uint32_t>(k[j])!=std::bit_cast<uint32_t>(expected_k[j])) return failure("reference rope mismatch at "+std::to_string(j));
    }
    if(i>=2) std::cout << i-2 << ",reference," << rows << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
