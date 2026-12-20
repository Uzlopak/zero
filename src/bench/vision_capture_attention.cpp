// Capture first-block intermediates from the actual mtmd graph and projector.
#include "core/status.hpp"
#include <ggml-backend.h>
#include <gguf.h>
#include <llama.h>
#include <mtmd.h>
#include <array>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
namespace {
using namespace zero;
template<class T,void (*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
struct Capture {
  std::array<std::vector<float>,6> data;
  std::vector<uint16_t> weight;
  std::string error;
  bool done=false;
};
bool copy(const ggml_tensor* t,std::vector<float>& out,Capture& c) {
  if (!t || !t->buffer || t->type!=GGML_TYPE_F32 || !ggml_is_contiguous(t) || !ggml_nbytes(t) || ggml_nbytes(t)>128u*1024u*1024u) {
    c.error="unexpected tensor shape or storage"; return false;
  }
  out.resize(ggml_nbytes(t)/4); ggml_backend_tensor_get(t,out.data(),0,ggml_nbytes(t)); return true;
}
bool copy_weight(const ggml_tensor* t,Capture& c) {
  if (!t || !t->buffer || t->type!=GGML_TYPE_F16 || !ggml_is_contiguous(t) ||
      t->ne[0]!=1152 || t->ne[1]!=1152 || ggml_nbytes(t)!=1152u*1152u*2u) {
    c.error="unexpected projection weight"; return false;
  }
  c.weight.resize(1152u*1152u);
  ggml_backend_tensor_get(t,c.weight.data(),0,ggml_nbytes(t)); return true;
}
bool capture_eval(ggml_tensor* t,bool ask,void* opaque) {
  auto& c=*static_cast<Capture*>(opaque);
  const std::string_view n=ggml_get_name(t);
  const bool projection = t->op==GGML_OP_MUL_MAT && t->src[1] &&
                          std::string_view(ggml_get_name(t->src[1]))=="kqv_out-0";
  if (ask) return projection || n=="inp_pos_emb" || n=="kqv_out-0" || n=="attn_out-0" || n=="ffn_inp-0";
  if (n=="inp_pos_emb") copy(t,c.data[0],c);
  else if (n=="kqv_out-0") copy(t,c.data[1],c);
  else if (projection) { copy(t,c.data[4],c); copy_weight(t->src[0],c); }
  else if (n=="attn_out-0") { copy(t,c.data[2],c); copy(t->src[1],c.data[5],c); }
  else if (n=="ffn_inp-0") {
    copy(t,c.data[3],c);
    c.done=true; return false;
  }
  return true;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=7) return failure("usage: vision_capture_attention MODEL MMPROJ RGB8 PREFIX WIDTH HEIGHT");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[5],"width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[6],"height"));
  if (!w || !h || uint64_t(w)*h>32'000'000) return failure("invalid dimensions");
  std::ifstream in(argv[3],std::ios::binary|std::ios::ate);
  if (!in || in.tellg()!=std::streamoff(uint64_t(w)*h*3)) return failure("invalid RGB input");
  std::vector<uint8_t> rgb(size_t(w)*h*3);
  if (!in.seekg(0).read(reinterpret_cast<char*>(rgb.data()),std::streamsize(rgb.size()))) return failure("RGB read failed");
  llama_backend_init();
  Owner<gguf_context,gguf_free> metadata(gguf_init_from_file(argv[1],{true,nullptr}),gguf_free);
  if (!metadata) return failure("model metadata failed");
  auto mp=llama_model_default_params(); mp.vocab_only=true;
  Owner<llama_model,llama_model_free> model(llama_model_init_from_user(metadata.get(),nullptr,nullptr,mp),llama_model_free);
  if (!model) return failure("vocabulary init failed");
  Capture capture;
  auto options=mtmd_context_params_default();
  options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if (!options.device) options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if (!options.device) return failure("mtmd GPU unavailable");
  options.use_gpu=true; options.warmup=false; options.image_max_tokens=1024;
  options.cb_eval=capture_eval; options.cb_eval_user_data=&capture;
  Owner<mtmd_context,mtmd_free> ctx(mtmd_init_from_file(argv[2],model.get(),options),mtmd_free);
  if (!ctx) return failure("mtmd init failed");
  Owner<mtmd_bitmap,mtmd_bitmap_free> bitmap(mtmd_bitmap_init(w,h,rgb.data()),mtmd_bitmap_free);
  Owner<mtmd_input_chunks,mtmd_input_chunks_free> chunks(mtmd_input_chunks_init(),mtmd_input_chunks_free);
  const mtmd_input_part part{nullptr,bitmap.get()}; const mtmd_input_part* parts[]{&part};
  if (!bitmap || !chunks || mtmd_tokenize_from_parts(ctx.get(),chunks.get(),parts,1,false) || mtmd_input_chunks_size(chunks.get())!=3)
    return failure("mtmd preprocessing failed");
  if (mtmd_encode_chunk(ctx.get(),mtmd_input_chunks_get(chunks.get(),1))) return failure("mtmd encode failed");
  if (!capture.done || !capture.error.empty()) return failure("capture failed: "+capture.error);
  constexpr std::array<const char*,6> names={"input","kqv_out","attn_out","ffn_inp","projection","projection_bias"};
  for (size_t i=0;i<names.size();++i) {
    if (capture.data[i].empty()) return failure("missing "+std::string(names[i]));
    std::ofstream out(std::string(argv[4])+"."+names[i]+".f32",std::ios::binary);
    if (!out.write(reinterpret_cast<const char*>(capture.data[i].data()),std::streamsize(capture.data[i].size()*4))) return failure("capture write failed");
    std::cout << names[i] << ',' << capture.data[i].size() << '\n';
  }
  if (capture.weight.empty()) return failure("missing projection weight");
  std::ofstream weight(std::string(argv[4])+".projection_weight.f16",std::ios::binary);
  if (!weight.write(reinterpret_cast<const char*>(capture.weight.data()),std::streamsize(capture.weight.size()*2)))
    return failure("capture weight write failed");
  std::cout << "projection_weight," << capture.weight.size() << '\n';
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
