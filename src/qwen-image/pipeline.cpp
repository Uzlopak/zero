#include "qwen-image/pipeline.hpp"
#include "cli/media_trace.hpp"
#include "core/memory.hpp"
#include "format/gguf.hpp"
#include "format/safetensors.hpp"
#include "qwen-image/dit_gpu.hpp"
#include "qwen-image/noise.hpp"
#include "qwen-image/prompt.hpp"
#include "qwen-image/schedule.hpp"
#include "qwen-image/text_gpu.hpp"
#include "qwen-image/vae_gpu.hpp"
#include "qwen-image/vision_gpu.hpp"
#include "ze/context.hpp"
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <optional>

namespace zero::qwen_image {
namespace {
// One stage's --trace-graph recorder: from the stage's start, loading included, to finish().
class StageTrace {
 public:
  explicit StageTrace(const GenerateOptions& o):directory_(o.trace_graph) {
    if (!directory_.empty()) trace_.emplace();
  }
  bool on() const { return trace_.has_value(); }
  // Call when the weights are on the device and the kernels are about to run.
  void loaded() { if (trace_) loaded_=std::chrono::duration<double>(MediaTrace::Clock::now()-trace_->start).count(); }
  [[nodiscard]] Status finish(std::string_view phase, size_t count, std::string_view unit) {
    if (!trace_) return {};
    return trace_->finish(phase,count,unit,directory_,std::format("loading took {:.1f} s of the wall time",loaded_));
  }
 private:
  std::string directory_;
  std::optional<MediaTrace> trace_;
  double loaded_=0;
};

// Fails with the shortfall instead of letting a stage swap.
[[nodiscard]] Status fits(const char* stage, uint64_t need) {
  ZERO_ASSIGN(available,available_memory());
  if (need<=available) return {};
  return failure(std::string(stage)+" needs about "+std::to_string(need>>20)+" MiB, "+
                 std::to_string(available>>20)+" MiB are available");
}

constexpr uint32_t picture_cells=1024;  // 1024x1024 pixels in cells of 32x32

// The picture to edit, as the text encoder and as the DiT see it.
struct Reference {
  SeenPicture seen;
  std::vector<float> latent;
};

constexpr uint64_t text_memory=uint64_t(2)<<30, vision_memory=uint64_t(3)<<30;
[[nodiscard]] Result<uint64_t> diffusion_memory(const GenerateOptions& o) {
  std::error_code error;
  const auto bytes=std::filesystem::file_size(o.diffusion_model,error);
  if (error) return failure("cannot read "+o.diffusion_model,ErrorCode::io);
  return bytes+(uint64_t(2)<<30);
}
// Device buffers: 1.4 GB at 512x512, 4.1 GB at 1024x1024, 8.2 GB at 1280x1280.
uint64_t decoder_memory(const GenerateOptions& o) { return (uint64_t(1)<<30)+uint64_t(o.width)*o.height*5200; }

[[nodiscard]] Result<Reference> look(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                     const Progress& progress) {
  if (!progress("looking at the picture",0,0)) return failure("cancelled");
  ZERO_CHECK(fits("the vision tower",vision_memory));
  Reference out;
  {
    ZERO_ASSIGN(file,GgufFile::open(o.mmproj));
    ZERO_ASSIGN(vision,VisionGpu::create(context,kernels,file));
    ZERO_ASSIGN(seen,vision->encode(o.picture,picture_cells));
    out.seen=std::move(seen);
  }
  const uint32_t height=out.seen.grid.height*32, width=out.seen.grid.width*32;
  ZERO_CHECK(fits("the VAE encoder",(uint64_t(1)<<30)+uint64_t(width)*height*1700));
  ZERO_ASSIGN(file,SafeTensorsFile::open(o.vae));
  ZERO_ASSIGN(weights,load_vae_encoder(file.tensors()));
  ZERO_ASSIGN(vae,VaeEncoderGpu::create(context,kernels,weights,height,width));
  ZERO_ASSIGN(latent,vae->encode(out.seen.rgba));
  for (const float x:latent)
    if (!std::isfinite(x)) return failure("the VAE encoder produced a non-finite latent");
  out.latent=std::move(latent);
  return out;
}

// The prompt's rows, and where the pictures lie among them.
struct Conditioning {
  std::vector<float> rows;
  std::vector<DitImage> images;
};

[[nodiscard]] Result<Conditioning> encode(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                          const Reference* reference, const Progress& progress) {
  if (!progress("encoding the prompt",0,0)) return failure("cancelled");
  ZERO_CHECK(fits("the text encoder",text_memory));
  StageTrace trace(o);
  ZERO_ASSIGN(file,GgufFile::open(o.llm));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(weights,load_text(file.tensors(),{file.data(),file.mapped_size()}));
  std::vector<VisionGrid> grids;
  if (reference) grids.push_back(reference->seen.grid);
  ZERO_ASSIGN(prompt,encode_prompt(tokenizer,o.prompt,grids));
  std::vector<TextImage> images;
  Conditioning out;
  if (reference) {
    images.push_back(reference->seen.image);
    images[0].start=prompt.pictures[0];
    // The DiT's rows begin after the dropped ones, and its pictures have 2x2 latent tokens a cell.
    out.images.push_back({prompt.pictures[0]-prompt.drop,images[0].height*2,images[0].width*2});
  }
  ZERO_ASSIGN(encoder,TextGpu::create(context,kernels,weights,static_cast<uint32_t>(prompt.tokens.size())));
  trace.loaded();
  ZERO_ASSIGN(conditioning,encoder->encode(prompt.tokens,prompt.drop,images,trace.on()));
  ZERO_CHECK(trace.finish("text_encoder",prompt.tokens.size(),"token"));
  out.rows=std::move(conditioning);
  return out;
}

[[nodiscard]] Result<std::vector<float>> denoise(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                                 const Conditioning& conditioning, std::span<const float> references,
                                                 const Progress& progress) {
  if (!progress("loading the diffusion model",0,0)) return failure("cancelled");
  ZERO_ASSIGN(need,diffusion_memory(o));
  ZERO_CHECK(fits("the diffusion model",need));
  StageTrace trace(o);
  ZERO_ASSIGN(file,GgufFile::open(o.diffusion_model));
  ZERO_ASSIGN(weights,load_dit(file.tensors(),{file.data(),file.mapped_size()}));
  const uint32_t height=o.height/16, width=o.width/16;
  std::vector<float> noise(size_t(weights.config.latent_channels)*height*width);
  philox_normal(o.seed,noise);
  std::vector<float> sigmas=turbo_sigmas();
  if (o.flux_schedule) {
    ZERO_ASSIGN(shifted,shifted_sigmas(o.steps,height*width));
    sigmas=std::move(shifted);
  }
  ZERO_ASSIGN(dit,DitGpu::create(context,kernels,weights,
      static_cast<uint32_t>(conditioning.rows.size()/weights.config.context),height,width,conditioning.images));
  trace.loaded();
  ZERO_CHECK(dit->prefix(conditioning.rows,references,trace.on()));
  ZERO_CHECK(dit->set_latent(noise));
  for (size_t i=0;i+1<sigmas.size();++i) {
    if (!progress("denoising",static_cast<uint32_t>(i+1),static_cast<uint32_t>(sigmas.size()-1))) return failure("cancelled");
    ZERO_CHECK(dit->step(sigmas[i],sigmas[i+1],trace.on()));
  }
  ZERO_ASSIGN(latent,dit->latent());
  ZERO_CHECK(trace.finish("diffusion",sigmas.size()-1,"step"));
  for (const float x:latent)
    if (!std::isfinite(x)) return failure("the diffusion model produced a non-finite latent");
  return latent;
}

[[nodiscard]] Result<std::vector<uint8_t>> decode(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                                  std::span<const float> latent, const Progress& progress) {
  if (!progress("decoding",0,0)) return failure("cancelled");
  ZERO_CHECK(fits("the VAE decoder",decoder_memory(o)));
  StageTrace trace(o);
  ZERO_ASSIGN(file,SafeTensorsFile::open(o.vae));
  ZERO_ASSIGN(weights,load_vae_decoder(file.tensors()));
  ZERO_ASSIGN(vae,VaeGpu::create(context,kernels,weights,o.height/16,o.width/16));
  trace.loaded();
  ZERO_ASSIGN(rgba,vae->decode(latent,trace.on()));
  ZERO_CHECK(trace.finish("vae_decoder",1,"image"));
  return rgba;
}
}

Result<uint64_t> generation_memory(const GenerateOptions& o) {
  ZERO_ASSIGN(diffusion,diffusion_memory(o));
  return std::max({text_memory,o.picture.empty()?0:vision_memory,diffusion,decoder_memory(o)});
}

Result<std::vector<uint8_t>> generate(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                      const Progress& progress) {
  std::optional<Reference> reference;
  if (!o.picture.empty()) {
    if (o.mmproj.empty()) return failure("editing a picture needs the vision projector (--mmproj)",ErrorCode::validation);
    ZERO_ASSIGN(seen,look(context,kernels,o,progress));
    reference.emplace(std::move(seen));
  }
  ZERO_ASSIGN(conditioning,encode(context,kernels,o,reference?&*reference:nullptr,progress));
  const std::span<const float> references=reference?std::span<const float>(reference->latent):std::span<const float>{};
  ZERO_ASSIGN(latent,denoise(context,kernels,o,conditioning,references,progress));
  return decode(context,kernels,o,latent,progress);
}
}
