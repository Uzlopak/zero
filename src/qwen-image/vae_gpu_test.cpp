// The whole decoder against the CPU reference, on a small random model: a block that changes width, both kinds of
// upsampling shortcut, the attention block, blocks wide enough for vae_conv_prep and widths that are not multiples of the kernels' tiles.
#include "core/test_support.hpp"
#include "qwen-image/vae_gpu.hpp"
#include "reference/qwen-image/vae.hpp"
#include "runner/test_support.hpp"
#include <algorithm>

using namespace zero;
using namespace zero::qwen_image;

namespace {
std::mt19937 rng(11);
// FP16 values, as the GPU holds the weights.
std::vector<float> random(size_t n, float scale) {
  auto v=qwen4_test_noise(rng,n,scale);
  for (float& x:v) x=float(_Float16(x));
  return v;
}
Conv conv(uint32_t outputs, uint32_t inputs, uint32_t kernel) {
  const float scale=1.6f/std::sqrt(float(inputs)*float(kernel*kernel));
  return {outputs,inputs,kernel,random(size_t(outputs)*inputs*kernel*kernel,scale),random(outputs,0.2f)};
}
std::vector<float> gamma(uint32_t n) {
  auto v=random(n,0.3f);
  for (float& x:v) x+=1.0f;
  return v;
}
ResidualBlock block(uint32_t inputs, uint32_t outputs) {
  ResidualBlock b{gamma(inputs),gamma(outputs),conv(outputs,inputs,3),conv(outputs,outputs,3),{}};
  if (inputs!=outputs) b.shortcut=conv(outputs,inputs,1);
  return b;
}
VaeDecoder model() {
  VaeDecoder v;
  v.latent_channels=32; v.image_channels=4;
  v.mean=random(32,1.0f); v.deviation=gamma(32);
  v.post_quant=conv(32,32,1); v.input=conv(64,32,3);
  v.middle_first=block(64,64); v.middle_second=block(64,64);
  v.attention_gamma=gamma(64); v.to_qkv=conv(192,64,1); v.projection=conv(64,64,1);
  v.up={{{block(64,64)},conv(64,64,3),2},{{block(64,32),block(32,32)},conv(32,32,3),1},{{block(32,128),block(128,128)},{},1}};
  v.head_gamma=gamma(128); v.head=conv(4,128,3);
  return v;
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen_image_vae_gpu_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const VaeDecoder v=model();
  for (const auto& [height,width]:{std::pair{4u,4u},std::pair{5u,18u},std::pair{2u,34u}}) {
    auto gpu=test_value(VaeGpu::create(*context,argv[1],v,height,width));
    test_require(gpu->height()==height*4 && gpu->width()==width*4,"output size");
    // Two latents through one recording.
    for (int pass=0;pass<2;++pass) {
      const Image latent{32,height,width,random(size_t(32)*height*width,1.0f)};
      const auto bytes=test_value(gpu->decode(latent.values));
      const auto got=test_value(gpu->values());
      const auto want=test_value(decode_latent(v,latent));
      test_require(got.size()==want.values.size(),"value count");
      double error=0, norm=0;
      for (size_t i=0;i<got.size();++i) {
        error+=std::pow(double(got[i])-want.values[i],2);
        norm+=std::pow(double(want.values[i]),2);
      }
      const double relative=std::sqrt(error/norm);
      std::cout<<height<<'x'<<width<<": relative rms "<<relative<<'\n';
      // FP16 activations against FP32.
      test_require(relative<3e-3,"decode differs from the reference");
      const auto pixels=image_bytes({4,gpu->height(),gpu->width(),got});
      test_require(bytes==pixels,"bytes differ from the values");
    }
    test_require(!gpu->decode(std::vector<float>(3)),"a wrong latent size is rejected");
  }
}
