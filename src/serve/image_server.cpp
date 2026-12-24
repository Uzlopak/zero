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
#include <iostream>
#include <thread>

namespace zero::serve {
Result<int> run_image_server(int argc, const char* const* argv) {
  qwen_image::GenerateOptions files;
  uint16_t port=8080;
  for (int i=1;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (i+1==argc) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=argv[++i];
    if (flag=="--diffusion-model") files.diffusion_model=value;
    else if (flag=="--llm") files.llm=value;
    else if (flag=="--vae") files.vae=value;
    else if (flag=="--port") { ZERO_ASSIGN(n,parse_number<uint16_t>(value,"port")); port=n; }
    else return failure("unknown option of the image server: "+std::string(flag));
  }
  for (const auto& file:{files.diffusion_model,files.llm,files.vae})
    if (std::error_code error;!std::filesystem::is_regular_file(file,error))
      return failure("cannot find the model file '"+file+"'",ErrorCode::io);
  ZERO_ASSIGN(context,ZeContext::create());
  const std::string kernels=ze_kernel_directory();
  ImageApi api(std::string(image_page),[&](const ImageRequest& request,const ImageApi::Progress& progress)
                                           ->Result<std::vector<uint8_t>> {
    auto options=files;
    options.prompt=request.prompt;
    options.width=request.width;
    options.height=request.height;
    options.seed=request.seed;
    const auto start=std::chrono::steady_clock::now();
    auto rgba=qwen_image::generate(*context,kernels,options,[&](std::string_view stage,uint32_t step,uint32_t steps) {
      return !stop_requested() && progress(stage,step,steps);
    });
    const double seconds=std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
    std::cerr<<"image "<<options.width<<'x'<<options.height<<" seed "<<options.seed<<": ";
    if (!rgba) { std::cerr<<rgba.error().message<<'\n'; return std::unexpected(rgba.error()); }
    std::cerr<<seconds<<" s\n";
    return qwen_image::encode_png(options.width,options.height,*rgba);
  });
  catch_stop_signals();
  ZERO_ASSIGN(server,HttpServer::start(api,"127.0.0.1",port));
  std::cerr<<"listening on http://127.0.0.1:"<<server->port()<<std::endl;
  while (!stop_requested()) std::this_thread::sleep_for(std::chrono::milliseconds(100));
  begin_shutdown();
  std::cerr<<"stopping; press Ctrl+C again to force"<<std::endl;
  server.reset();
  return 0;
}
}
