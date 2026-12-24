// The DiT on the GPU against the CPU reference, on a small random two-block model with Q4_K and Q5_K projections
// and sizes that are not multiples of the kernels' tiles.
#include "core/test_support.hpp"
#include "qwen-image/dit_gpu.hpp"
#include "reference/qwen-image/dit.hpp"
#include "runner/test_support.hpp"
#include <algorithm>
#include <list>

using namespace zero;
using namespace zero::qwen_image;

namespace {
std::mt19937 rng(17);
struct Model {
  std::list<std::vector<uint8_t>> bytes;
  DitWeights w;
  Matrix f32(uint32_t rows, uint32_t columns, float scale, float base=0.0f) {
    auto v=qwen4_test_noise(rng,size_t(rows)*columns,scale);
    for (float& x:v) x+=base;
    bytes.emplace_back(v.size()*4);
    std::memcpy(bytes.back().data(),v.data(),bytes.back().size());
    return {GgufType::F32,bytes.back(),rows,columns};
  }
  // gain: larger weights on the blocks' output projections, so that attention and MLP decide the output.
  Matrix quantized(GgufType type, uint32_t rows, uint32_t columns, float gain=1.0f) {
    const size_t block=type==GgufType::Q5_K?176:144;
    bytes.push_back(qwen4_test_blocks(rng,size_t(rows)*columns/256,block,{0,2},gain*(type==GgufType::Q5_K?2e-5f:4e-5f)));
    return {type,bytes.back(),rows,columns};
  }
  Model() {
    DitConfig& c=w.config;
    c={2,256,2,128,256,16,32,16,{16,56,56}};
    w.img_in=f32(c.hidden,c.latent_channels,0.4f);
    w.text_in=f32(c.hidden,c.context,0.3f);
    w.text_out=f32(c.hidden,c.hidden,0.1f);
    w.text_norm=f32(1,c.context,0.3f);
    w.time_in=f32(c.hidden,64,0.2f);
    w.time_out=f32(c.hidden,c.hidden,0.1f);
    w.modulation=f32(4*c.hidden,c.hidden,0.1f);
    w.norm_out=f32(c.hidden,c.hidden,0.1f);
    w.proj_out=f32(c.output_channels,c.hidden,0.1f);
    for (uint32_t i=0;i<c.layers;++i) {
      const GgufType type=i?GgufType::Q4_K:GgufType::Q5_K;
      w.blocks.push_back({quantized(type,c.hidden,c.hidden),quantized(type,c.hidden,c.hidden),
          quantized(type,c.hidden,c.hidden),quantized(type,c.hidden,c.hidden,16.0f),
          quantized(GgufType::Q4_K,2*c.ffn,c.hidden),quantized(GgufType::Q4_K,c.hidden,c.ffn,16.0f),
          f32(1,c.head_dim,0.3f,1.0f),f32(1,c.head_dim,0.3f,1.0f)});
    }
  }
};
double relative(std::span<const float> got, std::span<const float> want) {
  test_require(got.size()==want.size(),"size differs");
  double error=0, norm=0;
  for (size_t i=0;i<got.size();++i) {
    error+=std::pow(double(got[i])-want[i],2);
    norm+=std::pow(double(want[i]),2);
  }
  return std::sqrt(error/norm);
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen_image_dit_gpu_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const Model model;
  struct Case { uint32_t text, height, width; };
  for (const Case c:{Case{5,2,4},Case{21,4,6},Case{40,6,14}}) {
    auto gpu=test_value(DitGpu::create(*context,argv[1],model.w,c.text,c.height,c.width));
    // Two prompts through one recording.
    for (int pass=0;pass<2;++pass) {
      const auto text=qwen4_test_noise(rng,size_t(c.text)*model.w.config.context,1.0f);
      auto latent=qwen4_test_noise(rng,size_t(c.height)*c.width*16,1.5f);
      const auto prefix=test_value(dit_prefix(model.w,text));
      test_ok(gpu->prefix(text));
      test_ok(gpu->set_latent(latent));
      const float sigmas[]={1.0f,0.7f,0.2f};
      for (int i=0;i<2;++i) {
        const auto want=test_value(dit_step(model.w,prefix,latent,c.height,c.width,sigmas[i]));
        test_ok(gpu->step(sigmas[i],sigmas[i+1]));
        const double error=relative(gpu->velocity(),want);
        std::cout<<"text "<<c.text<<", "<<c.height<<'x'<<c.width<<", step "<<i<<": velocity relative rms "<<error<<'\n';
        test_require(error<5e-4,"velocity differs from the reference");
        for (size_t at=0;at<latent.size();++at) latent[at]+=(sigmas[i+1]-sigmas[i])*want[at];
      }
      test_require(relative(test_value(gpu->latent()),latent)<5e-4,"latent after two steps");
    }
    test_require(!gpu->set_latent(std::vector<float>(3)),"a wrong latent size is rejected");
  }
}
