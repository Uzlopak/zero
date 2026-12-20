// Stop the timed region inside the callback, before mtmd resumes post-encode handling.
#include "core/status.hpp"
#include <algorithm>
#include <bit>
#include <ggml-backend.h>
#include <gguf.h>
#include <llama.h>
#include <mtmd.h>
#include <chrono>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

extern "C" int ref_wuffs_image_info_from_memory(const unsigned char*,size_t,int*,int*);
extern "C" unsigned char* ref_wuffs_image_load_rgb_from_memory(const unsigned char*,size_t,int*,int*);
extern "C" void ref_wuffs_image_free(void*);
namespace {
using namespace zero;
template<class T, void (*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
struct Capture {
  std::vector<float> output;
  std::string error;
  std::chrono::steady_clock::time_point end;
  bool done=false;
};

bool copy_tensor(const ggml_tensor* tensor, std::vector<float>& out, Capture& capture) {
  if (!tensor || tensor->type != GGML_TYPE_F32 || !ggml_is_contiguous(tensor) || !tensor->buffer ||
      ggml_nbytes(tensor) == 0 || ggml_nbytes(tensor) > 128u*1024u*1024u) {
    capture.error="unexpected or unavailable mtmd tensor";
    return false;
  }
  out.resize(ggml_nbytes(tensor)/sizeof(float));
  ggml_backend_tensor_get(tensor,out.data(),0,ggml_nbytes(tensor));
  return true;
}

bool capture_eval(ggml_tensor* tensor,bool ask,void* opaque) {
  auto& capture=*static_cast<Capture*>(opaque);
  if (ask) return std::string_view(ggml_get_name(tensor))=="inp_pos_emb";
  capture.done=copy_tensor(tensor,capture.output,capture);
  capture.end=std::chrono::steady_clock::now();
  return false;
}
[[nodiscard]] Result<std::vector<uint8_t>> read_file(const char* path) {
  std::ifstream in(path,std::ios::binary|std::ios::ate);
  const auto size=in.tellg();
  if (!in || size<=0 || size>std::streamoff(96u*1024u*1024u)) return failure("invalid capture input",ErrorCode::io);
  std::vector<uint8_t> bytes(size_t(size),uint8_t{});
  in.seekg(0);
  if (!in.read(reinterpret_cast<char*>(bytes.data()),size)) return failure("cannot read capture input",ErrorCode::io);
  return bytes;
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc!=5 && argc!=7) return failure("usage: mtmd_stage MODEL MMPROJ IMAGE PREFIX [RGB_WIDTH RGB_HEIGHT]");
  ZERO_ASSIGN(bytes,read_file(argv[3]));
  uint32_t raw_width=0, raw_height=0;
  if (argc>=7) {
    ZERO_ASSIGN(w,parse_number<uint32_t>(argv[5],"RGB width"));
    ZERO_ASSIGN(h,parse_number<uint32_t>(argv[6],"RGB height"));
    if (!w || !h || uint64_t(w)*h>32'000'000 || uint64_t(w)*h*3!=bytes.size())
      return failure("invalid raw RGB8 dimensions");
    raw_width=w; raw_height=h;
  }
  if (!raw_width && bytes.size() > (16u<<20)) return failure("compressed input too large");
  llama_backend_init();
  Owner<gguf_context,gguf_free> metadata(gguf_init_from_file(argv[1],{true,nullptr}),gguf_free);
  if (!metadata) return failure("cannot read model vocabulary metadata",ErrorCode::io);
  auto model_options=llama_model_default_params();
  model_options.vocab_only=true;
  Owner<llama_model,llama_model_free> model(llama_model_init_from_user(metadata.get(),nullptr,nullptr,model_options),llama_model_free);
  if (!model) return failure("cannot initialize mtmd vocabulary");
  Capture capture;
  auto options=mtmd_context_params_default();
  options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if (!options.device) options.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if (!options.device) return failure("mtmd GPU backend is unavailable",ErrorCode::unsupported);
  options.use_gpu=true; options.warmup=false; options.image_max_tokens=1024;
  options.cb_eval=capture_eval; options.cb_eval_user_data=&capture;
  Owner<mtmd_context,mtmd_free> context(mtmd_init_from_file(argv[2],model.get(),options),mtmd_free);
  if (!context || !mtmd_support_vision(context.get())) return failure("cannot initialize mtmd projector");
  std::ifstream reference(std::string(argv[4])+".position_output.f32",std::ios::binary|std::ios::ate);
  if (!reference) return failure("cannot open position output");
  const auto bytes_count=reference.tellg();
  if (bytes_count<=0 || bytes_count>4096*1152*4 || bytes_count%(1152*4)) return failure("invalid expected output");
  std::vector<float> expected(size_t(bytes_count)/4);
  if (!reference.seekg(0).read(reinterpret_cast<char*>(expected.data()),bytes_count)) return failure("cannot read expected output");
  std::cout << "sample,mode,patches,microseconds\n";
  for (int i=0;i<9;++i) {
    capture.done=false;
    const auto start=std::chrono::steady_clock::now();
    Owner<mtmd_bitmap,mtmd_bitmap_free> bitmap(nullptr,mtmd_bitmap_free);
    if (raw_width) bitmap.reset(mtmd_bitmap_init(raw_width,raw_height,bytes.data()));
    else {
      int w=0,h=0,decoded_w=0,decoded_h=0;
      if (!ref_wuffs_image_info_from_memory(bytes.data(),bytes.size(),&w,&h) ||
          w<=0 || h<=0 || int64_t(w)*h>32'000'000 ||
          std::max(w,h)>int64_t(200)*std::min(w,h)) return failure("invalid compressed input");
      std::unique_ptr<unsigned char,decltype(&ref_wuffs_image_free)> rgb(
          ref_wuffs_image_load_rgb_from_memory(bytes.data(),bytes.size(),&decoded_w,&decoded_h),
          &ref_wuffs_image_free);
      if (!rgb || w!=decoded_w || h!=decoded_h) return failure("reference Wuffs decode failed");
      bitmap.reset(mtmd_bitmap_init(uint32_t(w),uint32_t(h),rgb.get()));
    }
    if (!bitmap) return failure("cannot create mtmd bitmap");
    Owner<mtmd_input_chunks,mtmd_input_chunks_free> chunks(mtmd_input_chunks_init(),mtmd_input_chunks_free);
    const mtmd_input_part part{nullptr,bitmap.get()};
    const mtmd_input_part* parts[]{&part};
    if (!chunks || mtmd_tokenize_from_parts(context.get(),chunks.get(),parts,1,false) ||
        mtmd_input_chunks_size(chunks.get())!=3) return failure("cannot preprocess mtmd image");
    const auto* chunk=mtmd_input_chunks_get(chunks.get(),1);
    if (!chunk || mtmd_encode_chunk(context.get(),chunk)) return failure("mtmd image encoding failed");
    const auto end=capture.end;
    if (!capture.done || capture.output.size()!=expected.size()) return failure("missing output capture");
    for (size_t j=0;j<expected.size();++j)
      if (std::bit_cast<uint32_t>(capture.output[j])!=std::bit_cast<uint32_t>(expected[j])) return failure("output mismatch at "+std::to_string(j));
    if (i>=2) std::cout << i-2 << ",record," << expected.size()/1152 << ',' << std::chrono::duration<double,std::micro>(end-start).count() << '\n';
  }
  return {};
}
}
int main(int argc,char** argv) { const auto result=run(argc,argv); if(!result) std::cerr << result.error().message << '\n'; return result?0:1; }
