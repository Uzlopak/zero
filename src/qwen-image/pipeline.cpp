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
#include <thread>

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

// A picture to edit, as the text encoder and as the DiT see it.
struct Reference {
  SeenPicture seen;
  std::vector<float> latent;
};

constexpr uint64_t text_memory=uint64_t(2)<<30, vision_memory=uint64_t(3)<<30;
// A reference's latent token keeps 512 bytes of keys and values per head and block, 512 KB over 32 heads and 32
// blocks, and some 90 KB of work rows: about 2.4 GB for a 1024x1024 picture.
constexpr uint64_t reference_token_memory=600<<10;
bool guided(const GenerateOptions& o) { return o.cfg_scale!=1.0f; }
// Reference tokens whose keys are held: each prompt of a guided run keeps its own.
uint64_t key_tokens(const GenerateOptions& o, uint64_t reference_tokens) {
  return reference_tokens*(guided(o)?2:1);
}
[[nodiscard]] Result<uint64_t> diffusion_memory(const GenerateOptions& o, uint64_t reference_tokens) {
  std::error_code error;
  const auto bytes=std::filesystem::file_size(o.diffusion_model,error);
  if (error) return failure("cannot read "+o.diffusion_model,ErrorCode::io);
  return bytes+(uint64_t(2)<<30)+reference_tokens*reference_token_memory;
}
// The output rows a strip of the VAE decoder keeps: 0 (the whole picture) up to 1280x1280, whose memory is measured.
// Larger pictures go in strips of about a megapixel: whole, the decoder's memory grows with the picture, and its largest
// tensor passes the driver's 4 GB at about 3.7 megapixels.
uint32_t decoder_strip_rows(const GenerateOptions& o) {
  if (uint64_t(o.width)*o.height<=uint64_t(1280)*1280) return 0;
  return (1u<<20)/o.width/64*64;
}
// Device buffers: 3.5 GB at 1024x1024 and 6.0 GB at 1280x1280 whole; in strips 5.0 GB at 1920x1088, 7.6 GB at
// 2752x1536 and 8.3 GB at 2048x2048.
uint64_t decoder_memory(const GenerateOptions& o) {
  return (uint64_t(1)<<30)+uint64_t(o.width)*o.height*(decoder_strip_rows(o)?2400u:3700u);
}

// Every picture through the vision tower, then every one through the VAE encoder.
[[nodiscard]] Result<std::vector<Reference>> look(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                                  const Progress& progress) {
  const auto count=static_cast<uint32_t>(o.pictures.size());
  std::vector<Reference> out(count);
  ZERO_CHECK(fits("the vision tower",vision_memory));
  {
    ZERO_ASSIGN(file,GgufFile::open(o.mmproj));
    ZERO_ASSIGN(vision,VisionGpu::create(context,kernels,file));
    for (uint32_t i=0;i<count;++i) {
      if (!progress(count>1?"looking at the pictures":"looking at the picture",count>1?i+1:0,count>1?count:0))
        return failure("cancelled");
      ZERO_ASSIGN(seen,vision->encode(o.pictures[i],picture_cells));
      out[i].seen=std::move(seen);
    }
  }
  ZERO_ASSIGN(file,SafeTensorsFile::open(o.vae));
  ZERO_ASSIGN(reader,TensorReader::open(o.vae,file.mapped()));
  ZERO_ASSIGN(weights,load_vae_encoder(file.tensors(),&reader));
  for (auto& reference:out) {
    const uint32_t height=reference.seen.grid.height*32, width=reference.seen.grid.width*32;
    ZERO_CHECK(fits("the VAE encoder",(uint64_t(1)<<30)+uint64_t(width)*height*1700));
    ZERO_ASSIGN(vae,VaeEncoderGpu::create(context,kernels,weights,height,width));
    ZERO_ASSIGN(latent,vae->encode(reference.seen.rgba));
    for (const float x:latent)
      if (!std::isfinite(x)) return failure("the VAE encoder produced a non-finite latent");
    reference.latent=std::move(latent);
  }
  return out;
}

// The diffusion model on the device.
struct Diffusion {
  DitConfig config;
  std::unique_ptr<DitGpu> gpu;
};

// What the DiT gets of one prompt: the text encoder's rows, and where the pictures lie among them.
struct Conditioning {
  std::vector<float> rows;
  uint32_t count{};  // rows, one a token
  std::vector<DitImage> images;
};
// The prompt's, and with guidance the negative prompt's.
struct Conditionings {
  Conditioning prompt;
  std::optional<Conditioning> negative;
};

[[nodiscard]] Result<Diffusion> load_diffusion(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                               const Conditionings& shapes, bool beside_text) {
  ZERO_ASSIGN(file,GgufFile::open(o.diffusion_model));
  ZERO_ASSIGN(weights,load_dit(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(reader,TensorReader::create(file.descriptor(),{file.data(),file.mapped_size()}));
  weights.file=&reader;
  std::optional<DitNegative> negative;
  if (shapes.negative) negative=DitNegative{shapes.negative->count,shapes.negative->images,o.cfg_scale};
  ZERO_ASSIGN(gpu,DitGpu::create(context,kernels,weights,shapes.prompt.count,o.height/16,o.width/16,shapes.prompt.images,
                                 beside_text,negative));
  return Diffusion{weights.config,std::move(gpu)};
}

// The diffusion model loading beside the text encoder.
struct EarlyLoad {
  std::optional<Result<Diffusion>> result;
  std::jthread thread;  // last: it ends before `result` goes away
};

uint64_t latent_tokens(std::span<const DitImage> images) {
  uint64_t tokens=0;
  for (const auto& image:images) tokens+=uint64_t(image.height)*image.width;
  return tokens;
}

// Called with the DiT's row counts and pictures as soon as the prompts are tokenized; no rows yet.
using Tokenized=std::function<Status(const Conditionings&)>;

[[nodiscard]] Result<Conditionings> encode(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                           std::span<const Reference> references, const Progress& progress,
                                           const Tokenized& tokenized) {
  if (!progress("encoding the prompt",0,0)) return failure("cancelled");
  ZERO_CHECK(fits("the text encoder",text_memory));
  StageTrace trace(o);
  ZERO_ASSIGN(file,GgufFile::open(o.llm));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(weights,load_text(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(reader,TensorReader::create(file.descriptor(),{file.data(),file.mapped_size()}));
  weights.file=&reader;
  std::vector<VisionGrid> grids;
  for (const auto& reference:references) grids.push_back(reference.seen.grid);
  // A prompt as the text encoder reads it, and the shape of what the DiT gets of it.
  struct Turn {
    zero::qwen_image::Prompt prompt;
    std::vector<TextImage> images;
    Conditioning out;
  };
  const auto turn=[&](const std::string& text)->Result<Turn> {
    Turn t;
    ZERO_ASSIGN(prompt,encode_prompt(tokenizer,text,grids));
    t.prompt=std::move(prompt);
    for (size_t i=0;i<references.size();++i) {
      t.images.push_back(references[i].seen.image);
      t.images[i].start=t.prompt.pictures[i];
      // The DiT's rows begin after the dropped ones, and its pictures have 2x2 latent tokens a cell.
      t.out.images.push_back({t.prompt.pictures[i]-t.prompt.drop,t.images[i].height*2,t.images[i].width*2});
    }
    t.out.count=static_cast<uint32_t>(t.prompt.tokens.size()-t.prompt.drop);
    return t;
  };
  std::vector<Turn> turns;
  ZERO_ASSIGN(first,turn(o.prompt));
  turns.push_back(std::move(first));
  if (guided(o)) {
    ZERO_ASSIGN(second,turn(o.negative_prompt));
    turns.push_back(std::move(second));
  }
  Conditionings shapes{turns.front().out,{}};
  if (turns.size()>1) shapes.negative=turns.back().out;
  ZERO_CHECK(tokenized(shapes));
  trace.loaded();
  size_t tokens=0;
  for (Turn& t:turns) {
    if (&t!=&turns.front() && !progress("encoding the negative prompt",0,0)) return failure("cancelled");
    ZERO_ASSIGN(encoder,TextGpu::create(context,kernels,weights,static_cast<uint32_t>(t.prompt.tokens.size())));
    ZERO_ASSIGN(rows,encoder->encode(t.prompt.tokens,t.prompt.drop,t.images,trace.on()));
    t.out.rows=std::move(rows);
    tokens+=t.prompt.tokens.size();
  }
  ZERO_CHECK(trace.finish("text_encoder",tokens,"token"));
  Conditionings out{std::move(turns.front().out),{}};
  if (turns.size()>1) out.negative=std::move(turns.back().out);
  return out;
}

[[nodiscard]] Result<std::vector<float>> denoise(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                                 const Conditionings& conditioning, std::span<const float> references,
                                                 EarlyLoad& early, const Progress& progress) {
  if (!progress("loading the diffusion model",0,0)) return failure("cancelled");
  StageTrace trace(o);
  Diffusion model;
  if (early.thread.joinable()) early.thread.join();
  if (early.result) {
    if (!*early.result) return std::unexpected(early.result->error());
    model=std::move(**early.result);
  } else {
    ZERO_ASSIGN(need,diffusion_memory(o,key_tokens(o,latent_tokens(conditioning.prompt.images))));
    ZERO_CHECK(fits("the diffusion model",need));
    ZERO_ASSIGN(loaded,load_diffusion(context,kernels,o,conditioning,false));
    model=std::move(loaded);
  }
  const std::unique_ptr<DitGpu>& dit=model.gpu;
  const uint32_t height=o.height/16, width=o.width/16;
  std::vector<float> noise(size_t(model.config.latent_channels)*height*width);
  philox_normal(o.seed,noise);
  std::vector<float> sigmas=turbo_sigmas();
  if (o.flux_schedule) {
    ZERO_ASSIGN(shifted,shifted_sigmas(o.steps,height*width));
    sigmas=std::move(shifted);
  }
  trace.loaded();
  ZERO_CHECK(dit->prefix(conditioning.prompt.rows,references,trace.on()));
  if (conditioning.negative) ZERO_CHECK(dit->negative_prefix(conditioning.negative->rows,references,trace.on()));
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
  ZERO_ASSIGN(reader,TensorReader::open(o.vae,file.mapped()));
  ZERO_ASSIGN(weights,load_vae_decoder(file.tensors(),&reader));
  ZERO_ASSIGN(vae,VaeGpu::create(context,kernels,weights,o.height/16,o.width/16,decoder_strip_rows(o)));
  trace.loaded();
  ZERO_ASSIGN(rgba,vae->decode(latent,trace.on()));
  ZERO_CHECK(trace.finish("vae_decoder",1,"image"));
  return rgba;
}
}

Result<uint64_t> generation_memory(const GenerateOptions& o) {
  // Before they are read, a picture counts with the most tokens it can have.
  ZERO_ASSIGN(diffusion,diffusion_memory(o,key_tokens(o,o.pictures.size()*uint64_t(picture_cells)*4)));
  return std::max({text_memory,o.pictures.empty()?0:vision_memory,diffusion,decoder_memory(o)});
}

Result<std::vector<uint8_t>> generate(ZeContext& context, const std::string& kernels, const GenerateOptions& o,
                                      const Progress& progress) {
  ZERO_CHECK(check_size(o.width,o.height));
  if (o.pictures.size()>max_pictures) return failure("at most 3 pictures can be edited at once",ErrorCode::validation);
  std::vector<Reference> references;
  if (!o.pictures.empty()) {
    if (o.mmproj.empty()) return failure("editing a picture needs the vision projector (--mmproj)",ErrorCode::validation);
    ZERO_ASSIGN(seen,look(context,kernels,o,progress));
    references=std::move(seen);
  }
  // The diffusion model is the longest load, and the GPU is busy with the text meanwhile: it loads beside the text
  // encoder when both fit, and after it otherwise. Not while tracing, which counts each stage by itself.
  EarlyLoad early;
  const Tokenized tokenized=[&](const Conditionings& shapes) -> Status {
    if (!o.trace_graph.empty()) return {};
    ZERO_ASSIGN(need,diffusion_memory(o,key_tokens(o,latent_tokens(shapes.prompt.images))));
    if (!fits("both models",text_memory+need)) return {};
    early.thread=std::jthread([&early,&context,&kernels,&o,shapes] {
      early.result=load_diffusion(context,kernels,o,shapes,true);
    });
    return {};
  };
  ZERO_ASSIGN(conditioning,encode(context,kernels,o,references,progress,tokenized));
  // The DiT takes their latents one after another, in the pictures' order.
  std::vector<float> latents;
  for (const auto& reference:references) latents.insert(latents.end(),reference.latent.begin(),reference.latent.end());
  ZERO_ASSIGN(latent,denoise(context,kernels,o,conditioning,latents,early,progress));
  return decode(context,kernels,o,latent,progress);
}
}
