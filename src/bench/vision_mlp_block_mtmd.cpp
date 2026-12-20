// isolated reference graph: the same ggml operations as Qwen-VL.s MLP.
#include "core/status.hpp"
#include "format/gguf.hpp"
#include <ggml.h>
#include <ggml-alloc.h>
#include <ggml-backend.h>
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <fstream>
#include <iostream>
#include <memory>
#include <vector>
namespace {
using namespace zero;
template<class T,void(*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
[[nodiscard]] Result<std::vector<uint8_t>> read(const std::string& path,size_t bytes) {
  std::ifstream in(path,std::ios::binary|std::ios::ate); if(!in || in.tellg()!=std::streamoff(bytes)) return failure("invalid capture "+path);
  std::vector<uint8_t> v(bytes); if(!in.seekg(0).read(reinterpret_cast<char*>(v.data()),std::streamsize(bytes))) return failure("capture read failed"); return v;
}
[[nodiscard]] Result<std::vector<uint8_t>> tensor(const GgufFile& f,std::string_view name,GgufType type,std::vector<uint64_t> shape) {
  auto it=std::ranges::find(f.tensors(),name,&GgufTensor::name);
  if(it==f.tensors().end() || it->type!=type || it->shape!=shape) return failure("invalid tensor "+std::string(name));
  std::vector<uint8_t> v(it->byte_size); ZERO_CHECK(f.read_into(it->byte_offset,v)); return v;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=6) return failure("usage: vision_mlp_block_mtmd MMPROJ MLP_PREFIX GRID_W GRID_H BLOCK_PREFIX");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[3],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[4],"grid height"));
  const uint64_t cells=uint64_t(w)*h;
  if(!cells || cells>1024) return failure("invalid grid");
  const uint64_t rows=cells*4;
  ZERO_ASSIGN(input,read(std::string(argv[5])+".input.f32",rows*1152*4));
  ZERO_ASSIGN(expected,read(std::string(argv[2])+".output.f32",rows*1152*4));
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(n1w,tensor(file,"v.blk.0.ln1.weight",GgufType::F32,{1152})); ZERO_ASSIGN(n1b,tensor(file,"v.blk.0.ln1.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(qw,tensor(file,"v.blk.0.attn_qkv.weight",GgufType::F16,{1152,3456})); ZERO_ASSIGN(qb,tensor(file,"v.blk.0.attn_qkv.bias",GgufType::F32,{3456}));
  ZERO_ASSIGN(aw,tensor(file,"v.blk.0.attn_out.weight",GgufType::F16,{1152,1152})); ZERO_ASSIGN(ab,tensor(file,"v.blk.0.attn_out.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(nw,tensor(file,"v.blk.0.ln2.weight",GgufType::F32,{1152})); ZERO_ASSIGN(nb,tensor(file,"v.blk.0.ln2.bias",GgufType::F32,{1152}));
  ZERO_ASSIGN(uw,tensor(file,"v.blk.0.ffn_up.weight",GgufType::F16,{1152,4304})); ZERO_ASSIGN(ub,tensor(file,"v.blk.0.ffn_up.bias",GgufType::F32,{4304}));
  ZERO_ASSIGN(dw,tensor(file,"v.blk.0.ffn_down.weight",GgufType::F16,{4304,1152})); ZERO_ASSIGN(db,tensor(file,"v.blk.0.ffn_down.bias",GgufType::F32,{1152}));
  ggml_backend_load_all(); Owner<ggml_backend,ggml_backend_free> gpu(ggml_backend_init_by_type(GGML_BACKEND_DEVICE_TYPE_GPU,nullptr),ggml_backend_free);
  if(!gpu) gpu.reset(ggml_backend_init_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU,nullptr));
  if(!gpu) return failure("ggml GPU unavailable");
  Owner<ggml_context,ggml_free> ctx(ggml_init({16u*1024u*1024u,nullptr,true}),ggml_free); if(!ctx) return failure("ggml init failed");
  auto* x=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F32,1152,int64_t(rows));
  auto* nwt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152); auto* nbt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* uwt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,1152,4304); auto* ubt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,4304);
  auto* dwt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,4304,1152); auto* dbt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* n1wt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152); auto* n1bt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* qwt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,1152,3456); auto* qbt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,3456);
  auto* awt=ggml_new_tensor_2d(ctx.get(),GGML_TYPE_F16,1152,1152); auto* abt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_F32,1152);
  auto* pt=ggml_new_tensor_1d(ctx.get(),GGML_TYPE_I32,int64_t(rows*4));
  auto* pre=ggml_add(ctx.get(),ggml_mul(ctx.get(),ggml_norm(ctx.get(),x,1e-6f),n1wt),n1bt);
  auto* qkv=ggml_add(ctx.get(),ggml_mul_mat(ctx.get(),qwt,pre),qbt);
  auto* q=ggml_view_3d(ctx.get(),qkv,72,16,int64_t(rows),72*4,3456*4,0);
  auto* k=ggml_view_3d(ctx.get(),qkv,72,16,int64_t(rows),72*4,3456*4,1152*4);
  auto* v=ggml_view_3d(ctx.get(),qkv,72,16,int64_t(rows),72*4,3456*4,2304*4);
  int sections[4]={18,18,18,18};
  q=ggml_rope_multi(ctx.get(),q,pt,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
  k=ggml_rope_multi(ctx.get(),k,pt,nullptr,36,sections,GGML_ROPE_TYPE_VISION,32768,10000,1,0,1,32,1);
  auto* qp=ggml_permute(ctx.get(),q,0,2,1,3);
  auto* kp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),k,GGML_TYPE_F16),0,2,1,3);
  auto* vp=ggml_permute(ctx.get(),ggml_cast(ctx.get(),v,GGML_TYPE_F16),0,2,1,3);
  auto* att=ggml_flash_attn_ext(ctx.get(),qp,kp,vp,nullptr,1.0f/std::sqrt(72.0f),0,0); ggml_prec_set_acc(att,GGML_PREC_F32);
  auto* mat=ggml_reshape_2d(ctx.get(),att,1152,int64_t(rows));
  auto* post=ggml_add(ctx.get(),ggml_add(ctx.get(),ggml_mul_mat(ctx.get(),awt,mat),abt),x);
  auto* y=ggml_add(ctx.get(),ggml_mul(ctx.get(),ggml_norm(ctx.get(),post,1e-6f),nwt),nbt);
y=ggml_mul_mat(ctx.get(),uwt,y); y=ggml_add(ctx.get(),y,ubt); y=ggml_gelu(ctx.get(),y);
  y=ggml_mul_mat(ctx.get(),dwt,y); y=ggml_add(ctx.get(),y,dbt); y=ggml_add(ctx.get(),post,y);
  auto* graph=ggml_new_graph(ctx.get()); ggml_build_forward_expand(graph,y);
  Owner<ggml_backend_buffer,ggml_backend_buffer_free> buffer(ggml_backend_alloc_ctx_tensors(ctx.get(),gpu.get()),ggml_backend_buffer_free);
  if(!buffer) return failure("ggml device allocation failed");
  std::vector<int32_t> pos(rows*4);
  for(size_t row=0;row<rows;++row) { const size_t tile=row/4; int32_t yy=int32_t((tile/w)*2+(row%4)/2),xx=int32_t((tile%w)*2+row%2); pos[row]=pos[rows*2+row]=yy; pos[rows+row]=pos[rows*3+row]=xx; }
  ggml_backend_tensor_set(pt,pos.data(),0,pos.size()*4);
  for(const auto& item : {std::pair{n1wt,&n1w},std::pair{n1bt,&n1b},std::pair{qwt,&qw},std::pair{qbt,&qb},std::pair{awt,&aw},std::pair{abt,&ab},std::pair{x,&input},std::pair{nwt,&nw},std::pair{nbt,&nb},std::pair{uwt,&uw},std::pair{ubt,&ub},std::pair{dwt,&dw},std::pair{dbt,&db}})
    ggml_backend_tensor_set(item.first,item.second->data(),0,item.second->size());
  if(ggml_backend_graph_compute(gpu.get(),graph)!=GGML_STATUS_SUCCESS) return failure("ggml MLP execution failed");
  std::vector<uint8_t> actual(expected.size()); ggml_backend_tensor_get(y,actual.data(),0,actual.size());
  if(std::memcmp(actual.data(),expected.data(),actual.size())) return failure("ggml MLP differs from capture");
  std::cout << "sample,microseconds\n";
  for(int sample=0;sample<21;++sample) {
    auto begin=std::chrono::steady_clock::now();
    if(ggml_backend_graph_compute(gpu.get(),graph)!=GGML_STATUS_SUCCESS) return failure("ggml MLP execution failed");
    auto end=std::chrono::steady_clock::now();
    std::cout << sample << ',' << std::chrono::duration<double,std::micro>(end-begin).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
