// The whole decoder and encoder against the CPU reference, on a small random model: a block that changes width, both kinds of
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
// The values of convolution weights and biases the decoder still has memory for.
size_t held(const VaeDecoder& v) {
  size_t total=0;
  const auto count=[&](const Conv& c) { total+=c.weight.capacity()+c.bias.capacity(); };
  const auto both=[&](const ResidualBlock& b) { count(b.first); count(b.second); count(b.shortcut); };
  for (const Conv* c:{&v.post_quant,&v.input,&v.to_qkv,&v.projection,&v.head}) count(*c);
  both(v.middle_first); both(v.middle_second);
  for (const UpBlock& up:v.up) {
    for (const ResidualBlock& b:up.residual) both(b);
    count(up.resample);
  }
  return total;
}

// Both shortcuts, one with a change of width, and a last block that keeps the size.
VaeEncoder encoder() {
  VaeEncoder v;
  v.latent_channels=32; v.image_channels=4;
  v.mean=random(32,1.0f); v.deviation=gamma(32);
  v.input=conv(32,4,3);
  v.down={{{block(32,32)},conv(32,32,3),1},{{block(32,64),block(64,64)},conv(64,64,3),2},{{block(64,64)},{},1}};
  v.middle_first=block(64,64); v.middle_second=block(64,64);
  v.attention_gamma=gamma(64); v.to_qkv=conv(192,64,1); v.projection=conv(64,64,1);
  v.head_gamma=gamma(64); v.head=conv(64,64,3); v.quant=conv(64,64,1);
  return v;
}

void encodes(ZeContext& context, const char* kernels) {
  const VaeEncoder v=encoder();
  for (const auto& [height,width]:{std::pair{16u,16u},std::pair{20u,72u},std::pair{8u,140u}}) {
    auto gpu=test_value(VaeEncoderGpu::create(context,kernels,v,height,width));
    // Two pictures through one recording.
    for (int pass=0;pass<2;++pass) {
      std::vector<uint8_t> rgba(size_t(height)*width*4);
      for (uint8_t& b:rgba) b=uint8_t(rng());
      Image picture{4,height,width,std::vector<float>(rgba.size())};
      for (size_t p=0;p<size_t(height)*width;++p)
        for (size_t c=0;c<4;++c) picture.values[c*height*width+p]=float(rgba[p*4+c])/127.5f-1.0f;
      const auto got=test_value(gpu->encode(rgba));
      const auto want=test_value(encode_image(v,picture));
      test_require(got.size()==want.values.size() && want.height==height/4 && want.width==width/4,"latent size");
      double error=0, norm=0;
      for (size_t i=0;i<got.size();++i) {
        error+=std::pow(double(got[i])-want.values[i],2);
        norm+=std::pow(double(want.values[i]),2);
      }
      const double relative=std::sqrt(error/norm);
      std::cout<<"encode "<<height<<'x'<<width<<": relative rms "<<relative<<'\n';
      test_require(relative<3e-3,"encode differs from the reference");
    }
    test_require(!gpu->encode(std::vector<uint8_t>(3)),"a wrong picture size is rejected");
  }
  test_require(!VaeEncoderGpu::create(context,kernels,v,18,16),"a side that cannot be halved twice is rejected");
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen_image_vae_gpu_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  encodes(*context,argv[1]);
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
    test_require(gpu->strips()==1,"the whole picture at once");
  }
  // In strips of rows: the bytes of the whole picture, down to strips far thinner than the context they need.
  for (const auto& [height,width]:{std::pair{23u,18u},std::pair{12u,34u}}) {
    auto whole=test_value(VaeGpu::create(*context,argv[1],v,height,width));
    for (const uint32_t rows:{2u,10u,32u}) {
      auto split=test_value(VaeGpu::create(*context,argv[1],v,height,width,rows));
      test_require(split->strips()==(height*4+rows-1)/rows,"strip count");
      test_require(split->height()==height*4 && split->width()==width*4,"output size in strips");
      // Two latents through one recording.
      for (int pass=0;pass<2;++pass) {
        const auto latent=random(size_t(32)*height*width,1.0f);
        const auto want=test_value(whole->decode(latent));
        const auto got=test_value(split->decode(latent));
        size_t differ=0;
        for (size_t i=0;i<want.size();++i) differ+=got[i]!=want[i];
        std::cout<<height<<'x'<<width<<" in strips of "<<rows<<" rows: "<<differ<<" bytes differ\n";
        test_require(got==want,"strips give other bytes than the whole picture");
      }
      test_require(!split->values(),"a picture in strips has no values to return");
    }
    // Strips at least as tall as the picture are the whole picture.
    test_require(test_value(VaeGpu::create(*context,argv[1],v,height,width,height*4))->strips()==1,"one tall strip");
  }
  // A decoder given up to create() loses its convolution weights once the device has them, and gives the same bytes.
  for (const uint32_t rows:{0u,10u}) {
    auto kept=test_value(VaeGpu::create(*context,argv[1],v,23,18,rows));
    VaeDecoder given=v;
    auto gpu=test_value(VaeGpu::create(*context,argv[1],std::move(given),23,18,rows));
    test_require(!held(given),"the given weights are released");
    test_require(held(v),"a decoder that is only read keeps its weights");
    const auto latent=random(size_t(32)*23*18,1.0f);
    test_require(test_value(gpu->decode(latent))==test_value(kept->decode(latent)),"other bytes with released weights");
  }
}
