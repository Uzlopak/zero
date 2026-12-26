#include "model/projector.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"

#include "bench/vision_mtmd_projector.hpp"
#include "model/projection_batch.hpp"
#include "qwen-vl/count.hpp"
#include <mtmd-helper.h>
#include <gguf.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdio>
#include <mutex>
#include <optional>

namespace zero {
namespace {
template<class T,void (*Free)(T*)>
using Owner=std::unique_ptr<T,decltype(Free)>;
using Chunks=Owner<mtmd_input_chunks,mtmd_input_chunks_free>;
using Bitmap=Owner<mtmd_bitmap,mtmd_bitmap_free>;

[[nodiscard]] Result<Bitmap> native_bitmap(const ImageBytes& bytes) {
  vl::DecodeWorkspace workspace;
  ZERO_ASSIGN(view,vl::decode_image(bytes,workspace));
  auto* pixels=workspace.pixels.data();
  // mtmd copies packed RGB. Compact straight RGBA in place before handing off
  // and release the decode workspace before mtmd allocates its resized image.
  if(view.channels==4) {
    const size_t count=size_t(view.header.width)*view.header.height;
    for(size_t i=0;i<count;++i) {
      pixels[3*i]=pixels[4*i];
      pixels[3*i+1]=pixels[4*i+1];
      pixels[3*i+2]=pixels[4*i+2];
    }
  }
  Bitmap bitmap(mtmd_bitmap_init(view.header.width,view.header.height,pixels),mtmd_bitmap_free);
  if(!bitmap) return failure("could not create RGB bitmap",ErrorCode::internal);
  return bitmap;
}

class MtmdProjector final:public Projector {
 public:
  Owner<llama_model,llama_model_free> vocab{nullptr,llama_model_free};
  Owner<mtmd_context,mtmd_free> ctx{nullptr,mtmd_free};
  std::mutex encoder;
  ProjectionCache cache;
  MtmdProjector(VisionTokens markers,uint32_t ple,uint32_t hidden,uint32_t context)
      :Projector(markers,ple,hidden,context) {}

  [[nodiscard]] Result<Bitmap> original_bitmap(const ImageBytes& bytes) const {
    auto opt=mtmd_helper_init_opt_default();
    // Disable the helper's external video fallback even if the image is corrupt.
    const mtmd_helper_video_decoder disabled{};
    opt.video_params.decoder=&disabled;
    mtmd_helper_media_meta meta{};
    if(mtmd_helper_get_media_meta(bytes.data(),bytes.size(),opt,&meta) || meta.type!=MTMD_HELPER_MEDIA_TYPE_IMAGE ||
       !meta.width || !meta.height || uint64_t(meta.width)*meta.height>32000000 ||
       std::max(meta.width,meta.height)>200*std::min(meta.width,meta.height))
      return failure("invalid image or dimensions exceed 32 megapixels or 200:1 aspect ratio");
    auto decoded=mtmd_helper_bitmap_init_from_buf(ctx.get(),bytes.data(),bytes.size(),false,opt);
    Bitmap bitmap(decoded.bitmap,mtmd_bitmap_free);
    if(!bitmap) return failure("could not decode image");
    return bitmap;
  }

  [[nodiscard]] Result<Chunks> preprocess(const ImageBytes& bytes,bool native) const {
    ZERO_ASSIGN(bitmap,native?native_bitmap(bytes):original_bitmap(bytes));
    Chunks chunks(mtmd_input_chunks_init(),mtmd_input_chunks_free);
    const mtmd_input_part part{nullptr,bitmap.get()};
    const mtmd_input_part* parts[]{&part};
    if(!chunks || mtmd_tokenize_from_parts(ctx.get(),chunks.get(),parts,1,false) ||
        mtmd_input_chunks_size(chunks.get())!=3) return failure("could not preprocess Qwen4 image");
    return chunks;
  }

  [[nodiscard]] Result<VisionPrompt> prepare(std::span<const int32_t> tokens,
      std::span<const ImageBytes> images,bool encode) override {
    // mtmd owns one mutable graph and output arena. Text requests need neither.
    const std::lock_guard lock(encoder);
    const auto context=scope_->context,hidden=scope_->hidden_size;
    std::array<std::optional<Chunks>,max_images> chunks;
    auto decode=[&](size_t i)->Result<VisionGrid> {
      ZERO_ASSIGN(info,vl::identify_image(images[i]));
      const bool native=info->format!=vl::ImageFormat::png && info->format!=vl::ImageFormat::jpeg;
      if(native && !encode) {
        vl::DecodeWorkspace workspace;
        return vl::count_image(images[i],context,workspace);
      }
      ZERO_ASSIGN(parts,preprocess(images[i],native));
      const auto* chunk=mtmd_input_chunks_get(parts.get(),1);
      const auto* grid=mtmd_input_chunk_get_tokens_image(chunk);
      const size_t count=mtmd_input_chunk_get_n_tokens(chunk);
      if(!grid || !count || count>context) return failure("image does not fit the context");
      const auto last=mtmd_image_tokens_get_decoder_pos(grid,0,count-1);
      if((uint64_t(last.x)+1)*(uint64_t(last.y)+1)!=count) return failure("unexpected projector grid");
      chunks[i]=std::move(parts);
      return VisionGrid{last.x+1,last.y+1};
    };
    auto project=[&](size_t i)->Result<std::span<const float>> {
      const auto* chunk=mtmd_input_chunks_get(chunks[i]->get(),1);
      if(mtmd_encode_chunk(ctx.get(),chunk)) return failure("image projection failed",ErrorCode::internal);
      const auto* src=mtmd_get_output_embd(ctx.get());
      if(!src) return failure("projector returned no embeddings",ErrorCode::internal);
      const std::span rows(src,mtmd_input_chunk_get_n_tokens(chunk)*hidden);
      if(!std::ranges::all_of(rows,[](float x){ return std::isfinite(x); }))
        return failure("non-finite image embeddings",ErrorCode::internal);
      return rows;
    };
    return project_images(cache,tokens,scope_->markers,images,context,hidden,encode,decode,project);
  }
};
}

Result<std::shared_ptr<Projector>> open_mtmd_projector(const std::string& path,const std::string& model,
    const GgufFile& file,const Qwen4Config& c,const Tokenizer& tokenizer,uint32_t context) {
  ZERO_ASSIGN(proj,GgufFile::open(path));
  const auto meta=[&](const char* key)->GgufMetadata {
    const auto it=proj.metadata().find(key);
    return it==proj.metadata().end()?GgufMetadata{}:it->second;
  };
  const auto deep=meta("clip.vision.is_deepstack_layers");
  const auto output=std::ranges::find(proj.tensors(),"mm.2.bias",&GgufTensor::name);
  if(meta("general.architecture").text!="clip" || meta("general.type").text!="mmproj" ||
      meta("clip.projector_type").text!="qwen3vl_merger" || !meta("clip.has_vision_encoder").boolean ||
      meta("clip.vision.projection_dim").integer!=c.hidden || output==proj.tensors().end() ||
      output->shape!=std::vector<uint64_t>{c.hidden} || deep.array_type!=GgufMetadata::Bool ||
      deep.array_size!=meta("clip.vision.block_count").integer ||
      std::ranges::any_of(deep.array_bytes,[](auto x){return x!=0;}))
    return failure("expected a matching Qwen3-VL merger without DeepStack",ErrorCode::unsupported);
  const auto start=tokenizer.special_id("<|vision_start|>"),pad=tokenizer.special_id("<|image_pad|>"),
             end=tokenizer.special_id("<|vision_end|>");
  const auto sections=file.metadata().find("qwen4exp.rope.dimension_sections");
  if(!start || !pad || !end || uint32_t(*pad)!=c.ple.image || c.rope_dims!=64 ||
      sections==file.metadata().end() || sections->second.array_size!=4)
    return failure("incompatible Qwen4 vision tokens or rotary dimensions");
  for(size_t i=0;i<4;++i) {
    ZERO_ASSIGN(n,sections->second.int32_at(i));
    if(n!=(i<2?11:i==2?10:0)) return failure("expected Qwen4 rotary sections [11,11,10,0]");
  }
  auto p=std::make_shared<MtmdProjector>(VisionTokens{*start,*pad,*end},c.ple.image,c.hidden,context);
  const auto log=[](ggml_log_level level,const char* text,void*) {
    if(level==GGML_LOG_LEVEL_WARN || level==GGML_LOG_LEVEL_ERROR) std::fputs(text,stderr);
  };
  llama_log_set(log,nullptr);
  mtmd_helper_log_set(log,nullptr);
  ggml_log_set(log,nullptr);
  llama_backend_init();
  auto params=mtmd_context_params_default();
  params.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_GPU);
  if(!params.device) params.device=ggml_backend_dev_by_type(GGML_BACKEND_DEVICE_TYPE_IGPU);
  if(!params.device) return failure("mmproj needs a GPU-enabled llama.cpp build",ErrorCode::unsupported);
  params.use_gpu=true;
  params.warmup=false;
  params.image_max_tokens=int(std::min(context,1024u));
  // mtmd needs a vocabulary for its image delimiters. Read only the first shard's metadata.
  Owner<gguf_context,gguf_free> metadata(gguf_init_from_file(model.c_str(),{true,nullptr}),gguf_free);
  if(!metadata) return failure("cannot read mmproj vocabulary metadata");
  auto options=llama_model_default_params();
  options.vocab_only=true;
  p->vocab.reset(llama_model_init_from_user(metadata.get(),nullptr,nullptr,options));
  if(!p->vocab) return failure("cannot initialize mmproj vocabulary");
  p->ctx.reset(mtmd_init_from_file(path.c_str(),p->vocab.get(),params));
  if(!p->ctx || !mtmd_support_vision(p->ctx.get()) || !mtmd_decode_use_mrope(p->ctx.get()))
    return failure("failed to initialize Qwen4 image projector");
  return p;
}
}
