#include "model/projector.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"

#ifdef ZERO_MTMD
#include "model/projection_batch.hpp"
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

class MtmdProjector final:public Projector {
 public:
  Owner<llama_model,llama_model_free> vocab{nullptr,llama_model_free};
  Owner<mtmd_context,mtmd_free> ctx{nullptr,mtmd_free};
  std::mutex encoder;
  ProjectionCache cache;
  MtmdProjector(VisionTokens markers,uint32_t ple,uint32_t hidden,uint32_t context)
      :Projector(markers,ple,hidden,context) {}

  [[nodiscard]] Result<Chunks> preprocess(const ImageBytes& bytes) const {
    if(bytes.empty()) return failure("empty image");
    const std::string_view data(reinterpret_cast<const char*>(bytes.data()),bytes.size());
    if(bytes.size()>max_image_bytes || !(data.starts_with("\x89PNG\r\n\x1a\n") || data.starts_with("\xff\xd8\xff")))
      return failure("expected a PNG or JPEG up to 16 MiB");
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
    Owner<mtmd_bitmap,mtmd_bitmap_free> bitmap(decoded.bitmap,mtmd_bitmap_free);
    if(!bitmap) return failure("could not decode image");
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
      ZERO_ASSIGN(parts,preprocess(images[i]));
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

Result<std::shared_ptr<Projector>> Projector::open(const std::string& path,const std::string& model,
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
      output->shape!=std::vector<uint64_t>{c.hidden} || deep.array_type!=7 ||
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
#else
namespace zero {
Result<std::shared_ptr<Projector>> Projector::open(const std::string&,const std::string&,
    const GgufFile&,const Qwen4Config&,const Tokenizer&,uint32_t) {
  return failure("--mmproj needs a build with -DZERO_LLAMA_CPP_DIR=/path/to/llama.cpp",ErrorCode::unsupported);
}
}
#endif
