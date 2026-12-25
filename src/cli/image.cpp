#include "cli/image.hpp"
#include "qwen-image/png.hpp"
#include "ze/context.hpp"
#include "ze/kernels.hpp"
#include <fstream>
#include <iostream>
#include <iterator>

namespace zero::cli {
Result<int> run_image(std::span<const std::string_view> args) {
  if (args.size()==1 && (args[0]=="-h" || args[0]=="--help")) {
    std::cout<<image_help();
    return 0;
  }
  ZERO_ASSIGN(options,parse_image(args));
  if (!options.image.empty()) {
    std::ifstream in(options.image,std::ios::binary);
    options.picture.assign(std::istreambuf_iterator<char>(in),{});
    if (options.picture.empty()) return failure("cannot read "+options.image,ErrorCode::io);
  }
  ZERO_ASSIGN(context,ZeContext::create());
  const auto progress=[](std::string_view stage,uint32_t step,uint32_t steps) {
    std::cerr<<stage;
    if (steps) std::cerr<<' '<<step<<'/'<<steps;
    std::cerr<<'\n';
    return true;
  };
  ZERO_ASSIGN(rgba,qwen_image::generate(*context,ze_kernel_directory(),options,progress));
  ZERO_CHECK(qwen_image::write_png(options.output,options.width,options.height,rgba));
  std::cerr<<"wrote "<<options.output<<'\n';
  return 0;
}
}
