#include "core/test_support.hpp"
#include "reference/qwen-image/vae.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <list>

using namespace zero;
using namespace zero::qwen_image;

namespace {
// A tiny decoder of width 4: one upsampling block and a head. Every weight starts at zero, every gamma at one.
struct Model {
  std::vector<SafeTensor> tensors;
  std::list<std::vector<float>> storage;
  void add(const std::string& name, std::vector<uint64_t> shape, float fill=0) {
    SafeTensor t{name,"F32",std::move(shape),{}};
    storage.emplace_back(t.elements(),fill);
    t.bytes={reinterpret_cast<const uint8_t*>(storage.back().data()),storage.back().size()*4};
    tensors.push_back(t);
  }
  void conv(const std::string& name, uint64_t outputs, uint64_t inputs, uint64_t kernel) {
    add(name+".weight",{outputs,inputs,1,kernel,kernel});
    add(name+".bias",{outputs});
  }
  void block(const std::string& name) {
    add(name+".residual.0.gamma",{4},1);
    conv(name+".residual.2",4,4,3);
    add(name+".residual.3.gamma",{4},1);
    conv(name+".residual.6",4,4,3);
  }
  Model() {
    conv("conv2",4,4,1);
    conv("decoder.conv1",4,4,3);
    block("decoder.middle.0");
    block("decoder.middle.2");
    add("decoder.middle.1.norm.gamma",{4},1);
    conv("decoder.middle.1.to_qkv",12,4,1);
    conv("decoder.middle.1.proj",4,4,1);
    block("decoder.upsamples.0.upsamples.0");
    conv("decoder.upsamples.0.upsamples.1.resample.1",4,4,3);
    add("decoder.upsamples.0.upsamples.1.time_conv.weight",{1});
    add("decoder.head.0.gamma",{4},1);
    conv("decoder.head.2",4,4,3);
  }
  // One downsampling block with temporal 2, then the middle.
  static Model encoder() {
    Model m;
    m.tensors.clear();
    m.conv("encoder.conv1",4,4,3);
    m.block("encoder.downsamples.0.downsamples.0");
    m.conv("encoder.downsamples.0.downsamples.1.resample.1",4,4,3);
    m.add("encoder.downsamples.0.downsamples.1.time_conv.weight",{1});
    m.block("encoder.middle.0");
    m.block("encoder.middle.2");
    m.add("encoder.middle.1.norm.gamma",{4},1);
    m.conv("encoder.middle.1.to_qkv",12,4,1);
    m.conv("encoder.middle.1.proj",4,4,1);
    m.add("encoder.head.0.gamma",{4},1);
    m.conv("encoder.head.2",4,4,3);
    m.conv("conv1",4,4,1);
    return m;
  }
  void set(const std::string& name, size_t index, float value) {
    for (auto& t:tensors)
      if (t.name==name && index*4<t.bytes.size())
        std::memcpy(const_cast<uint8_t*>(t.bytes.data())+index*4,&value,4);
  }
};

void shift_and_pad() {
  // A weight in the top-left tap moves the image down and right, filling with zero.
  Conv c{1,1,3,std::vector<float>(9,0),{0.5f}};
  c.weight[0]=1;
  const auto out=test_value(convolve(c,Image{1,2,2,{1,2,3,4}}));
  test_require(out.values==std::vector<float>{0.5f,0.5f,0.5f,1.5f},"padding and bias");
  test_require(!convolve(c,Image{2,1,1,{1,2}}),"channel mismatch is rejected");
}

void decoder() {
  Model model;
  for (size_t i=0;i<4;++i) {
    model.set("conv2.weight",i*4+i,1);
    model.set("decoder.conv1.weight",(i*4+i)*9+4,1);
    model.set("decoder.head.2.weight",(i*4+i)*9+4,1);
  }
  const auto vae=test_value(load_vae_decoder(model.tensors));
  test_require(vae.latent_channels==4 && vae.image_channels==4 && vae.up.size()==1 && vae.up[0].temporal==2,"shape");
  // Zero block weights leave the residual stream alone, so the up block yields only its DupUp3D shortcut. With
  // temporal 2 and four channels, repeats is 8: output channel o reads input channel (o*2+1)*4/8 = o.
  const Image latent{4,1,1,{1,-2,3,-4}};
  const auto image=test_value(decode_latent(vae,latent));
  test_require(image.height==2 && image.width==2 && image.channels==4,"upsampled once");
  const float norm=1.0f/std::sqrt(30.0f/4+1e-12f);
  for (size_t c=0;c<4;++c) {
    const float x=latent.values[c]*norm;
    for (size_t p=0;p<4;++p) test_require(test_fp32_close(image.values[c*4+p],x/(1+std::exp(-x))),"head");
  }
  test_require(!decode_latent(vae,Image{3,1,1,{0,0,0}}),"a wrong latent width is rejected");

  // Attention over one pixel returns its value: with v = the normalized input the block adds it to its input.
  for (size_t i=0;i<4;++i) {
    model.set("decoder.middle.1.to_qkv.weight",(8+i)*4+i,1);
    model.set("decoder.middle.1.proj.weight",i*4+i,1);
  }
  const auto attending=test_value(load_vae_decoder(model.tensors));
  const auto with=test_value(decode_latent(attending,latent));
  std::vector<float> x(4);
  float sum=0;
  for (size_t c=0;c<4;++c) { x[c]=latent.values[c]+latent.values[c]*norm; sum+=x[c]*x[c]; }
  for (size_t c=0;c<4;++c) {
    const float y=x[c]/std::sqrt(sum/4+1e-12f);
    test_require(test_fp32_close(with.values[c*4],y/(1+std::exp(-y))),"attention residual");
  }
  test_require(image_bytes(Image{2,1,1,{-3,1}})==std::vector<uint8_t>{0,255},"bytes are clamped");
  model.tensors.pop_back();
  test_require(!load_vae_decoder(model.tensors),"a missing tensor is rejected");
}

// BF16 weights, wide enough to be widened in several pieces: every value in its place.
void bf16() {
  Model model;
  std::vector<uint16_t> bits(4*40001);
  for (size_t i=0;i<bits.size();++i) bits[i]=static_cast<uint16_t>((i*2654435761u)>>13);
  for (auto& t:model.tensors)
    if (t.name=="conv2.weight") t={t.name,"BF16",{4,40001,1,1,1},{reinterpret_cast<const uint8_t*>(bits.data()),bits.size()*2}};
  const auto vae=test_value(load_vae_decoder(model.tensors));
  test_require(vae.post_quant.weight.size()==bits.size(),"count");
  for (size_t i=0;i<bits.size();++i)
    test_require(std::bit_cast<uint32_t>(vae.post_quant.weight[i])==uint32_t(bits[i])<<16,"BF16 value "+std::to_string(i));
}

void encoder() {
  Model model=Model::encoder();
  for (size_t i=0;i<4;++i) {
    model.set("encoder.conv1.weight",(i*4+i)*9+4,1);
    model.set("encoder.head.2.weight",(i*4+i)*9+4,1);
    model.set("conv1.weight",i*4+i,1);
  }
  const auto expect=[](const VaeEncoder& vae, const Image& image, std::array<float,4> x) {
    const auto latent=test_value(encode_image(vae,image));
    test_require(latent.channels==2 && latent.height==1 && latent.width==1,"halved once, the mean only");
    float sum=0;
    for (const float value:x) sum+=value*value;
    for (size_t c=0;c<2;++c) {
      const float y=x[c]/std::sqrt(sum/4+1e-12f);
      test_require(test_fp32_close(latent.values[c],y/(1+std::exp(-y))),"encoded value");
    }
  };
  Image image{4,2,2,{}};
  for (size_t i=0;i<16;++i) image.values.push_back(float(i*i%7)-2);
  // Zero block weights leave the shortcut: groups of 8 of the 32 entries (channel, time, row, column), of which the first
  // four are the missing frame. Output c is the sum of channel c's four pixels over 8.
  std::array<float,4> want{};
  for (size_t i=0;i<16;++i) want[i/4]+=image.values[i]/8;
  const auto vae=test_value(load_vae_encoder(model.tensors));
  test_require(vae.latent_channels==2 && vae.image_channels==4 && vae.down.size()==1 && vae.down[0].temporal==2,"encoder shape");
  expect(vae,image,want);
  // The strided convolution: its first tap reads the top-left pixel of each 2x2, as only the far edges are padded.
  for (size_t c=0;c<4;++c) {
    model.set("encoder.downsamples.0.downsamples.1.resample.1.weight",(c*4+c)*9,1);
    want[c]+=image.values[c*4];
  }
  expect(test_value(load_vae_encoder(model.tensors)),image,want);
  test_require(!encode_image(vae,Image{4,1,2,std::vector<float>(8)}),"an odd side is rejected");
  model.tensors.pop_back();
  test_require(!load_vae_encoder(model.tensors),"a missing tensor is rejected");
}
}

int main() {
  encoder();
  shift_and_pad();
  decoder();
  bf16();
}
