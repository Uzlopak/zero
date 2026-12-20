// Measure mtmd from the patch output through the final tower block.
#include "core/status.hpp"
#include <ggml-backend.h>
#include <gguf.h>
#include <llama.h>
#include <mtmd.h>
#include <array>
#include <charconv>
#include <chrono>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>
namespace {
using namespace zero;
template<class T,void (*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
struct Capture {
  std::chrono::steady_clock::time_point start;
  double ms=0;
  bool started=false;
  bool done=false;
};
bool capture_eval(ggml_tensor* t,bool ask,void* opaque) {
  auto& c=*static_cast<Capture*>(opaque);
  const std::string_view n=ggml_get_name(t);
  if (ask) return n=="inp_pos_emb" || n=="layer_out-26";
  if (n=="inp_pos_emb") { c.started=true; c.start=std::chrono::steady_clock::now(); }
  else if(n=="layer_out-26" && c.started) {
    c.ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-c.start).count();
    c.done=true; return false;
  }
  return true;
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=7) return failure("usage: vision_tower_reference_bench MODEL MMPROJ RGB8 WIDTH HEIGHT SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[4],"width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[5],"height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[6],"samples"));
  if (!samples || samples>100) return failure("invalid sample count");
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
  for(uint32_t i=0;i<=samples;++i) {
    capture={};
    if (mtmd_encode_chunk(ctx.get(),mtmd_input_chunks_get(chunks.get(),1))) return failure("mtmd encode failed");
    if (!capture.done) return failure("tower boundary callback missing");
    std::cout << "mtmd," << i << ',' << capture.ms << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::cerr << s.error().message << '\n'; return s?0:1; }
