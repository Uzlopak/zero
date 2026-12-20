// Capture first-block MLP tensors at their producing mtmd callbacks.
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
  std::array<std::vector<float>,10> data;
  std::string error;
  bool done=false;
};
bool copy(const ggml_tensor* t,std::vector<float>& out,Capture& c) {
  if (!t || !t->buffer || t->type!=GGML_TYPE_F32 || !ggml_is_contiguous(t) || !ggml_nbytes(t) || ggml_nbytes(t)>128u*1024u*1024u) {
    c.error="unexpected tensor shape or storage"; return false;
  }
  out.resize(ggml_nbytes(t)/4); ggml_backend_tensor_get(t,out.data(),0,ggml_nbytes(t)); return true;
}
bool capture_eval(ggml_tensor* t,bool ask,void* opaque) {
  auto& c=*static_cast<Capture*>(opaque);
  const std::string_view n=ggml_get_name(t);
  const bool norm=t->op==GGML_OP_NORM && t->src[0] && std::string_view(ggml_get_name(t->src[0]))=="ffn_inp-0";
  const bool affine=n=="norm_w-0" && t->src[0] && t->src[0]->op==GGML_OP_NORM && t->src[0]->src[0] && std::string_view(ggml_get_name(t->src[0]->src[0]))=="ffn_inp-0";
  if(ask) return n=="ffn_inp-0" || norm || affine || n=="ffn_inp_normed-0" || n=="ffn_up-0" || n=="ffn_up_b-0" || n=="ffn_gelu-0" || n=="ffn_down-0" || n=="ffn_out-0" || n=="layer_out-0";
  if(n=="ffn_inp-0") copy(t,c.data[0],c);
  else if(norm) copy(t,c.data[1],c);
  else if(affine) copy(t,c.data[2],c);
  else if(n=="ffn_inp_normed-0") copy(t,c.data[3],c);
  else if(n=="ffn_up-0") copy(t,c.data[4],c);
  else if(n=="ffn_up_b-0") copy(t,c.data[5],c);
  else if(n=="ffn_gelu-0") copy(t,c.data[6],c);
  else if(n=="ffn_down-0") copy(t,c.data[7],c);
  else if(n=="ffn_out-0") copy(t,c.data[8],c);
  else if(n=="layer_out-0") { copy(t,c.data[9],c); c.done=true; }
  return true;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=7) return failure("usage: vision_capture_mlp MODEL MMPROJ RGB8 PREFIX WIDTH HEIGHT");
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
  const size_t patches=capture.data[0].size()/1152;
  if (!patches || patches%4 || capture.data[0].size()!=patches*1152) return failure("invalid residual shape");
  for (size_t i=1;i<4;++i) if (capture.data[i].size()!=patches*1152) return failure("invalid norm shape");
  for (size_t i=4;i<7;++i) if (capture.data[i].size()!=patches*4304) return failure("invalid up projection shape");
  for (size_t i=7;i<10;++i) if (capture.data[i].size()!=patches*1152) return failure("invalid output shape");
  constexpr std::array<const char*,10> names={"residual","norm","affine_mul","normed","up","up_bias","gelu","down","down_bias","output"};
  for (size_t i=0;i<names.size();++i) {
    if (capture.data[i].empty()) return failure("missing "+std::string(names[i]));
    std::ofstream out(std::string(argv[4])+"."+names[i]+".f32",std::ios::binary);
    if (!out.write(reinterpret_cast<const char*>(capture.data[i].data()),std::streamsize(capture.data[i].size()*4))) return failure("capture write failed");
    std::cout << names[i] << ',' << capture.data[i].size() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
