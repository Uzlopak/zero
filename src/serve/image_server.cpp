#include "serve/image_server.hpp"
#include "qwen-image/pipeline.hpp"
#include "qwen-image/png.hpp"
#include "serve/http.hpp"
#include "serve/image_api.hpp"
#include "serve/stop_signals.hpp"
#include "ze/context.hpp"
#include "ze/kernels.hpp"
#include "image_page.inc"

#include <chrono>
#include <filesystem>
#include <format>
#include <iostream>
#include <thread>

namespace zero::serve {
namespace {
bool exists(const std::string& file) {
  std::error_code error;
  return std::filesystem::is_regular_file(file,error);
}
// The weights do not say which schedule they were made for, so the file's name decides.
std::vector<ImageModel> describe(const ImageFiles& files) {
  std::vector<ImageModel> models;
  for (const auto& file:files.diffusion) {
    const std::string name=std::filesystem::path(file).stem().string();
    std::string lower=name;
    for (char& c:lower) if (c>='A' && c<='Z') c=static_cast<char>(c-'A'+'a');
    const bool turbo=lower.contains("turbo");
    models.push_back({name,turbo?8u:40u,turbo});
  }
  return models;
}
}

bool ImageFiles::set(std::string_view flag, std::string_view value) {
  if (flag=="--diffusion-model") diffusion.emplace_back(value);
  else if (flag=="--llm") llm=value;
  else if (flag=="--vae") vae=value;
  else if (flag=="--image-mmproj") mmproj=value;
  else return false;
  return true;
}

Status ImageFiles::check() {
  // The starter passes every model it knows; one that is not there is left out.
  std::erase_if(diffusion,[&](const std::string& file) {
    if (exists(file)) return false;
    std::cerr<<"skipping '"<<file<<"': not found\n";
    return true;
  });
  if (diffusion.empty()) return failure("no diffusion model file found",ErrorCode::io);
  for (const auto& file:{llm,vae})
    if (!exists(file)) return failure("cannot find the model file '"+file+"'",ErrorCode::io);
  // Without the projector the server still makes pictures, it only cannot change them.
  if (!mmproj.empty() && !exists(mmproj)) {
    std::cerr<<"skipping '"<<mmproj<<"': not found, so pictures cannot be edited\n";
    mmproj.clear();
  }
  return {};
}

ImageService::ImageService(ImageFiles files, ImageTurn turn)
    : files_(std::move(files)), turn_(std::move(turn)), models_(describe(files_)),
      api_(std::string(image_page),models_,[this](const ImageRequest& request,const ImageApi::Progress& progress) {
        return draw(request,progress);
      },!files_.mmproj.empty()) {}
ImageService::~ImageService()=default;

Result<std::vector<uint8_t>> ImageService::draw(const ImageRequest& request, const ImageApi::Progress& progress) {
  qwen_image::GenerateOptions options;
  options.diffusion_model=files_.diffusion[request.model];
  options.llm=files_.llm;
  options.vae=files_.vae;
  options.mmproj=files_.mmproj;
  options.steps=request.steps;
  options.flux_schedule=!models_[request.model].fixed_steps;
  options.prompt=request.prompt;
  options.width=request.width;
  options.height=request.height;
  options.seed=request.seed;
  options.pictures=request.pictures;
  options.negative_prompt=request.negative_prompt;
  options.cfg_scale=request.cfg_scale;
  const auto start=std::chrono::steady_clock::now();
  const ImageApi::Progress going=[&](std::string_view stage,uint32_t step,uint32_t steps) {
    return !stop_requested() && progress(stage,step,steps);
  };
  std::vector<uint8_t> png;
  const auto work=[&]() -> Status {
    if (!context_) { ZERO_ASSIGN(context,ZeContext::create()); context_=std::move(context); }
    ZERO_ASSIGN(rgba,qwen_image::generate(*context_,ze_kernel_directory(),options,going));
    ZERO_ASSIGN(file,qwen_image::encode_png(options.width,options.height,rgba));
    png=std::move(file);
    return {};
  };
  ZERO_ASSIGN(need,qwen_image::generation_memory(options));
  const auto done=turn_?turn_(need,going,work):work();
  const double seconds=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
  const auto log=std::format("{} {}x{}, {}, {} steps{}, seed {}: {}\n",options.pictures.empty()?std::string("image"):std::format("edit of {}",options.pictures.size()),options.width,options.height,
                             models_[request.model].name,options.steps,
                             options.cfg_scale==1.0f?std::string():std::format(", cfg {:g}",options.cfg_scale),options.seed,
                             done?std::format("{:.1f} s",seconds):done.error().message);
  std::cerr<<log;
  if (!done) return std::unexpected(done.error());
  return png;
}

Result<int> run_image_server(int argc, const char* const* argv) {
  ImageFiles files;
  uint16_t port=8080;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (i+1==argc) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=argv[++i];
    if (files.set(flag=="--mmproj"?"--image-mmproj":flag,value)) continue;
    if (flag=="--port") { ZERO_ASSIGN(n,parse_number<uint16_t>(value,"port")); port=n; }
    else return failure("unknown option of the image server: "+std::string(flag));
  }
  ZERO_CHECK(files.check());
  ImageService images(std::move(files));
  catch_stop_signals();
  ZERO_ASSIGN(server,HttpServer::start(images.api(),"127.0.0.1",port));
  std::cerr<<"listening on http://127.0.0.1:"<<server->port()<<std::endl;
  while (!stop_requested()) std::this_thread::sleep_for(std::chrono::milliseconds(100));
  begin_shutdown();
  std::cerr<<"stopping; press Ctrl+C again to force"<<std::endl;
  server.reset();
  return 0;
}
}
