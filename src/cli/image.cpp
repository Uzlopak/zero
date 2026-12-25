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
  for (const auto& file:options.images) {
    std::ifstream in(file,std::ios::binary);
    auto& picture=options.pictures.emplace_back(std::istreambuf_iterator<char>(in),std::istreambuf_iterator<char>());
    if (picture.empty()) return failure("cannot read "+file,ErrorCode::io);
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
