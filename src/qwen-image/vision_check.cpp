// qwen_image_vision_check KERNELS MMPROJ PICTURE [CELLS]: the vision tower on the GPU against the CPU reference.
#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "qwen-image/vision_gpu.hpp"
#include "reference/qwen-image/vision.hpp"
#include "ze/context.hpp"
#include <chrono>
#include <cmath>
#include <fstream>
#include <iostream>
#include <iterator>

using namespace zero;
using namespace zero::qwen_image;

int main(int argc, char** argv) {
  test_require(argc>=4,"usage: qwen_image_vision_check KERNELS MMPROJ PICTURE [CELLS]");
  const auto file=test_value(GgufFile::open(argv[2]));
  std::ifstream in(argv[3],std::ios::binary);
  const std::vector<uint8_t> bytes{std::istreambuf_iterator<char>(in),{}};
  auto context=test_value(ZeContext::create());
  auto gpu=test_value(VisionGpu::create(*context,argv[1],file));
  const auto start=std::chrono::steady_clock::now();
  const auto got=test_value(gpu->encode(bytes,argc>4?uint32_t(std::stoul(argv[4])):64));
  const std::chrono::duration<double,std::milli> took=std::chrono::steady_clock::now()-start;
  std::cout<<got.grid.width<<'x'<<got.grid.height<<" cells, "<<took.count()<<" ms\n";
  std::vector<uint8_t> rgb;
  for (size_t i=0;i<got.rgba.size();++i) if (i%4!=3) rgb.push_back(got.rgba[i]);
  const auto want=test_value(encode_vision(file.tensors(),{file.data(),file.mapped_size()},gpu->deep_blocks(),rgb,
                                           got.grid.height*32,got.grid.width*32,true));
  const auto compare=[&](const char* name, std::span<const float> a, std::span<const float> b) {
    test_require(a.size()==b.size(),"size differs");
    double error=0, norm=0;
    for (size_t i=0;i<a.size();++i) { error+=std::pow(double(a[i])-b[i],2); norm+=std::pow(double(b[i]),2); }
    std::cout<<name<<": relative rms "<<std::sqrt(error/norm)<<'\n';
  };
  compare("rows",got.image.rows,want.rows);
  test_require(got.image.deep.size()==want.deep.size(),"DeepStack blocks");
  for (size_t i=0;i<want.deep.size();++i) compare("DeepStack",got.image.deep[i],want.deep[i]);
}
