// Capture the real mtmd Qwen-VL patch boundary; profiling is intentionally separate.
#include "bench/vision_capture_patch.hpp"
#include <ggml-backend.h>
#include <gguf.h>
#include <llama.h>
#include <mtmd-helper.h>
#include <algorithm>
#include <chrono>
#include <cstring>
#include <fstream>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

namespace {
using namespace zero;
template<class T, void (*Free)(T*)> using Owner=std::unique_ptr<T,decltype(Free)>;
struct Snapshot { const ggml_tensor* tensor{}; std::vector<float> values; };
struct Capture {
  std::vector<Snapshot> contiguous;
  std::vector<float> normalized, patch, bias_weight, bias, position, output;
  std::vector<uint16_t> im2col;
  std::vector<float> temporal0, temporal1;
  uint32_t width=0, height=0;
  std::string error;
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

bool copy_predecessor(const ggml_tensor* tensor, std::vector<float>& out, Capture& capture) {
  const auto found=std::ranges::find(capture.contiguous,tensor,&Snapshot::tensor);
  if (found != capture.contiguous.end()) { out=found->values; return true; }
  return copy_tensor(tensor,out,capture);
}

bool capture_eval(ggml_tensor* tensor, bool ask, void* opaque) {
  auto& capture=*static_cast<Capture*>(opaque);
  if (capture.done || !capture.error.empty()) return ask ? false : true;
  const std::string_view name=ggml_get_name(tensor);
  const bool named=name=="patch_bias" || name=="inp_pos_emb";
  const bool contiguous=tensor->op==GGML_OP_CONT && tensor->type==GGML_TYPE_F32 && tensor->ne[0]==1152;
  const bool temporal=tensor->op==GGML_OP_CONT && tensor->type==GGML_TYPE_F32 && tensor->ne[2]==1152 &&
                      capture.temporal1.empty();
  const bool image_input=capture.normalized.empty() && tensor->op==GGML_OP_IM2COL && tensor->src[1] &&
                         std::string_view(ggml_get_name(tensor->src[1])).find("inp_raw")!=std::string_view::npos;
  if (ask) return named || contiguous || image_input || temporal;
  if (image_input) {
    const auto* raw=tensor->src[1];
    if (raw->ne[0]<=0 || raw->ne[1]<=0 || raw->ne[0]>65536 || raw->ne[1]>65536 || raw->ne[2]!=3 || raw->ne[3]!=1)
      capture.error="unexpected mtmd input shape";
    else {
      capture.width=uint32_t(raw->ne[0]); capture.height=uint32_t(raw->ne[1]);
      copy_tensor(raw,capture.normalized,capture);
      if (tensor->type!=GGML_TYPE_F16 || !ggml_is_contiguous(tensor) || !tensor->buffer ||
          tensor->ne[0]!=768 || tensor->ne[1]!=raw->ne[0]/16 || tensor->ne[2]!=raw->ne[1]/16 || tensor->ne[3]!=1)
        capture.error="unexpected mtmd im2col shape or type";
      else {
        capture.im2col.resize(ggml_nbytes(tensor)/sizeof(uint16_t));
        ggml_backend_tensor_get(tensor,capture.im2col.data(),0,ggml_nbytes(tensor));
      }
    }
  }
  if (contiguous) {
    if (capture.contiguous.size()>=16) capture.error="too many patch-stage candidate tensors";
    else {
      Snapshot value{tensor,{}};
      if (copy_tensor(tensor,value.values,capture)) capture.contiguous.push_back(std::move(value));
    }
  }
  if (temporal) {
    auto& target=capture.temporal0.empty()?capture.temporal0:capture.temporal1;
    copy_tensor(tensor,target,capture);
  }
  if (name=="patch_bias") {
    copy_predecessor(tensor->src[0],capture.patch,capture);
    copy_tensor(tensor->src[1],capture.bias_weight,capture);
    copy_tensor(tensor,capture.bias,capture);
  } else if (name=="inp_pos_emb") {
    copy_predecessor(tensor->src[1],capture.position,capture);
    copy_tensor(tensor,capture.output,capture);
    capture.done=true;
  }
  return true;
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
template<class T> [[nodiscard]] Status save(const std::string& path, std::span<const T> data) {
  std::ofstream out(path,std::ios::binary);
  if (!out || !out.write(reinterpret_cast<const char*>(data.data()),std::streamsize(data.size_bytes())))
    return failure("cannot write "+path,ErrorCode::io);
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  const bool source_rgb = argc==8 && std::string_view(argv[7])=="--source-rgb";
  if (argc!=5 && argc!=7 && !source_rgb)
    return failure("usage: vision_capture_patch MODEL MMPROJ IMAGE PREFIX [RGB_WIDTH RGB_HEIGHT [--source-rgb]]");
  ZERO_ASSIGN(bytes,read_file(argv[3]));
  uint32_t raw_width=0, raw_height=0;
  if (argc>=7) {
    ZERO_ASSIGN(w,parse_number<uint32_t>(argv[5],"RGB width"));
    ZERO_ASSIGN(h,parse_number<uint32_t>(argv[6],"RGB height"));
    if (!w || !h || uint64_t(w)*h>32'000'000 || uint64_t(w)*h*3!=bytes.size())
      return failure("invalid raw RGB8 dimensions");
    raw_width=w; raw_height=h;
  }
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
  Owner<mtmd_bitmap,mtmd_bitmap_free> bitmap(nullptr,mtmd_bitmap_free);
  if (argc>=7) bitmap.reset(mtmd_bitmap_init(raw_width,raw_height,bytes.data()));
  else {
    auto opt=mtmd_helper_init_opt_default();
    const mtmd_helper_video_decoder disabled{};
    opt.video_params.decoder=&disabled;
    bitmap.reset(mtmd_helper_bitmap_init_from_buf(context.get(),bytes.data(),bytes.size(),false,opt).bitmap);
  }
  if (!bitmap) return failure("cannot decode mtmd image");
  Owner<mtmd_input_chunks,mtmd_input_chunks_free> chunks(mtmd_input_chunks_init(),mtmd_input_chunks_free);
  const mtmd_input_part part{nullptr,bitmap.get()};
  const mtmd_input_part* parts[]{&part};
  if (!chunks || mtmd_tokenize_from_parts(context.get(),chunks.get(),parts,1,false) || mtmd_input_chunks_size(chunks.get())!=3)
    return failure("cannot preprocess mtmd image");
  const auto* chunk=mtmd_input_chunks_get(chunks.get(),1);
  const auto begin=std::chrono::steady_clock::now();
  if (mtmd_encode_chunk(context.get(),chunk)) return failure("mtmd image encoding failed");
  const auto end=std::chrono::steady_clock::now();
  if (!capture.error.empty()) return failure("capture failed: "+capture.error);
  if (!capture.done || !capture.width || !capture.height || capture.width%32 || capture.height%32)
    return failure("mtmd patch-stage capture is incomplete");
  const size_t rows=size_t(capture.width/16)*(capture.height/16), elements=rows*1152;
  if (capture.patch.size()!=elements || capture.bias_weight.size()!=1152 || capture.bias.size()!=elements ||
      capture.position.size()!=elements || capture.output.size()!=elements)
    return failure("mtmd patch-stage tensor shapes differ");
  std::vector<uint8_t> rgb(size_t(capture.width)*capture.height*3);
  zero::vl::NormalizationMatches matches;
  ZERO_CHECK(zero::vl::reconstruct_mtmd_rgb(capture.normalized,capture.width,capture.height,rgb,&matches));
  for (size_t i=0;i<elements;++i) {
    if (std::bit_cast<uint32_t>(capture.patch[i]+capture.bias_weight[i%1152])!=std::bit_cast<uint32_t>(capture.bias[i]) ||
        std::bit_cast<uint32_t>(capture.bias[i]+capture.position[i])!=std::bit_cast<uint32_t>(capture.output[i]))
      return failure("captured patch/bias/position sum differs at element "+std::to_string(i),ErrorCode::validation);
  }
  if (capture.im2col.size()!=rows*768) return failure("mtmd im2col tensor size differs");
  size_t f16_mismatches=0, first_mismatch=0;
  const size_t plane=size_t(capture.width)*capture.height, patches_x=capture.width/16;
  for (size_t py=0;py<capture.height/16;++py) for (size_t px=0;px<patches_x;++px)
    for (size_t c=0;c<3;++c) for (size_t dy=0;dy<16;++dy) for (size_t dx=0;dx<16;++dx) {
      const size_t packed=(py*patches_x+px)*768+c*256+dy*16+dx;
      const size_t source=c*plane+(py*16+dy)*capture.width+px*16+dx;
      if (capture.im2col[packed]!=ggml_fp32_to_fp16(capture.normalized[source])) {
        if (!f16_mismatches) first_mismatch=packed;
        ++f16_mismatches;
      }
    }
  if (f16_mismatches) return failure("mtmd im2col differs from normalized FP16 at element "+
                                      std::to_string(first_mismatch)+" ("+std::to_string(f16_mismatches)+" mismatches)");
  size_t byte_f32_differences=0, byte_f16_differences=0;
  for (int i=0;i<256;++i) {
    const float division=(float(i)/255.0f-0.5f)/0.5f;
    const float multiplication=(float(i)*(1.0f/255.0f)-0.5f)/0.5f;
    byte_f32_differences+=std::bit_cast<uint32_t>(division)!=std::bit_cast<uint32_t>(multiplication);
    byte_f16_differences+=ggml_fp32_to_fp16(division)!=ggml_fp32_to_fp16(multiplication);
  }
  if (argc==7 && (capture.width!=raw_width || capture.height!=raw_height || rgb!=bytes))
    return failure("mtmd changed the supplied device-ready RGB8");
  const std::string prefix=argv[4];
  ZERO_CHECK(save(prefix+".rgb8",std::span<const uint8_t>(rgb)));
  ZERO_CHECK(save(prefix+".normalized.f32",std::span<const float>(capture.normalized)));
  if (capture.temporal0.size()!=elements || capture.temporal1.size()!=elements)
    return failure("failed to capture both temporal convolution outputs");
  ZERO_CHECK(save(prefix+".temporal0.f32",std::span<const float>(capture.temporal0)));
  ZERO_CHECK(save(prefix+".temporal1.f32",std::span<const float>(capture.temporal1)));
  ZERO_CHECK(save(prefix+".im2col.f16",std::span<const uint16_t>(capture.im2col)));
  ZERO_CHECK(save(prefix+".patch.f32",std::span<const float>(capture.patch)));
  ZERO_CHECK(save(prefix+".bias_weight.f32",std::span<const float>(capture.bias_weight)));
  ZERO_CHECK(save(prefix+".patch_bias.f32",std::span<const float>(capture.bias)));
  ZERO_CHECK(save(prefix+".position.f32",std::span<const float>(capture.position)));
  ZERO_CHECK(save(prefix+".position_output.f32",std::span<const float>(capture.output)));
  std::cout << "width=" << capture.width << " height=" << capture.height << " grid=" << capture.width/32 << 'x'
            << capture.height/32 << " rows=" << rows << " channels=1152 callback_encode_ms="
            << std::chrono::duration<double,std::milli>(end-begin).count()
            << " norm_div=" << matches.division << " norm_mul=" << matches.multiplication << " norm_both=" << matches.both
            << " byte_f32_differences=" << byte_f32_differences << " byte_f16_differences=" << byte_f16_differences << '\n';
  return {};
}
}
int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
