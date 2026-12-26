// Same compressed fixture and Wuffs decode; mtmd output is host-resident.
#include "qwen-vl/decode.hpp"
#include "qwen-vl/vision_fixtures.hpp"
#include "core/status.hpp"
#include <ggml-backend.h>
#include <gguf.h>
#include <llama.h>
#include <mtmd.h>
#include <bit>
#include <chrono>
#include <cstdio>
#include <fstream>
#include <memory>
#include <vector>
namespace {
using namespace zero;
template<class T,void (*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
[[nodiscard]] Status run(int argc,char** argv) {
  if(argc!=8) return failure("usage: vision_pipeline_mtmd MODEL MMPROJ IMAGE REFERENCE WIDTH HEIGHT SAMPLES");
  ZERO_ASSIGN(w,parse_number<uint32_t>(argv[5],"grid width")); ZERO_ASSIGN(h,parse_number<uint32_t>(argv[6],"grid height"));
  ZERO_ASSIGN(samples,parse_number<uint32_t>(argv[7],"samples"));
  if(!w || !h || uint64_t(w)*h>1024 || !samples || samples>1000) return failure("invalid arguments");
  const size_t count=size_t(w)*h*2048;
  std::ifstream in(argv[4],std::ios::binary|std::ios::ate); if(!in || in.tellg()!=std::streamoff(count*4)) return failure("reference size");
  std::vector<float> expected(count); if(!in.seekg(0).read(reinterpret_cast<char*>(expected.data()),std::streamsize(count*4))) return failure("reference read");
  ZERO_ASSIGN(bytes,vision_fixture(argv[3]));
  llama_backend_init(); Owner<gguf_context,gguf_free> metadata(gguf_init_from_file(argv[1],{true,nullptr}),gguf_free);
  if(!metadata) return failure("model metadata failed");
  auto mp=llama_model_default_params(); mp.vocab_only=true;
  Owner<llama_model,llama_model_free> model(llama_model_init_from_user(metadata.get(),nullptr,nullptr,mp),llama_model_free);
  if(!model) return failure("vocabulary init failed");
  auto options=mtmd_context_params_default(); options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!options.device) options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!options.device) return failure("mtmd GPU unavailable");
  options.use_gpu=true; options.warmup=false; options.image_max_tokens=1024;
  Owner<mtmd_context,mtmd_free> ctx(mtmd_init_from_file(argv[2],model.get(),options),mtmd_free);
  if(!ctx) return failure("mtmd init failed");
  vl::DecodeWorkspace decode;
  for(uint32_t i=0;i<samples+1;++i) {
    auto start=std::chrono::steady_clock::now();
    ZERO_ASSIGN(image,vl::decode_image(bytes,decode));
    const size_t pixels=size_t(image.header.width)*image.header.height;
    std::vector<uint8_t> rgb(pixels*3);
    for(size_t y=0;y<image.header.height;++y) for(size_t x=0;x<image.header.width;++x) {
      const auto* p=image.pixels.data()+y*image.stride+x*image.channels;
      auto* q=rgb.data()+(y*image.header.width+x)*3; q[0]=p[0]; q[1]=p[1]; q[2]=p[2];
    }
    Owner<mtmd_bitmap,mtmd_bitmap_free> bitmap(mtmd_bitmap_init(image.header.width,image.header.height,rgb.data()),mtmd_bitmap_free);
    Owner<mtmd_input_chunks,mtmd_input_chunks_free> chunks(mtmd_input_chunks_init(),mtmd_input_chunks_free);
    const mtmd_input_part part{nullptr,bitmap.get()}; const mtmd_input_part* parts[]{&part};
    if(!bitmap || !chunks || mtmd_tokenize_from_parts(ctx.get(),chunks.get(),parts,1,false) || mtmd_input_chunks_size(chunks.get())!=3)
      return failure("mtmd preprocessing failed");
    if(mtmd_input_chunk_get_n_tokens(mtmd_input_chunks_get(chunks.get(),1))!=size_t(w)*h) return failure("mtmd grid size mismatch");
    if(mtmd_encode_chunk(ctx.get(),mtmd_input_chunks_get(chunks.get(),1))) return failure("mtmd encode failed");
    auto end=std::chrono::steady_clock::now();
    std::printf("mtmd,%u,%.6f\n",i,std::chrono::duration<double,std::milli>(end-start).count());
  }
  const float* actual=mtmd_get_output_embd(ctx.get()); if(!actual) return failure("mtmd output missing");
  for(size_t i=0;i<count;++i) if(std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i])) return failure("mtmd output mismatch");
  return {};
}
}
int main(int argc,char** argv) { auto s=run(argc,argv); if(!s) std::fprintf(stderr,"%s\n",s.error().message.c_str()); return s?0:1; }
