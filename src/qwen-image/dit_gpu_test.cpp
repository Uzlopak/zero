// The DiT on the GPU against the CPU reference, on a small random two-block model with Q4_K and Q5_K projections,
// on one with Q8_0, and sizes that are not multiples of the kernels' tiles.
#include "core/test_support.hpp"
#include "qwen-image/file_test_support.hpp"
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
    if (type==GgufType::Q8_0) {
      bytes.push_back(qwen4_test_blocks(rng,size_t(rows)*columns/32,34,{0},gain*1e-4f));
      return {type,bytes.back(),rows,columns};
    }
    const size_t block=type==GgufType::Q5_K?176:144;
    bytes.push_back(qwen4_test_blocks(rng,size_t(rows)*columns/256,block,{0,2},gain*(type==GgufType::Q5_K?2e-5f:4e-5f)));
    return {type,bytes.back(),rows,columns};
  }
  explicit Model(bool q8, uint32_t layers=2) {
    DitConfig& c=w.config;
    c={layers,256,2,128,256,16,32,16,{16,56,56}};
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
      const GgufType type=q8?GgufType::Q8_0:i?GgufType::Q4_K:GgufType::Q5_K;
      const GgufType mlp=q8?GgufType::Q8_0:GgufType::Q4_K;
      w.blocks.push_back({quantized(type,c.hidden,c.hidden),quantized(type,c.hidden,c.hidden),
          quantized(type,c.hidden,c.hidden),quantized(type,c.hidden,c.hidden,16.0f),
          quantized(mlp,2*c.ffn,c.hidden),quantized(mlp,c.hidden,c.ffn,16.0f),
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
  for (const bool q8:{false,true}) {
    const Model model(q8);
    std::cout<<(q8?"Q8_0\n":"Q4_K and Q5_K\n");
    struct Case { uint32_t text, height, width; std::vector<DitImage> images; };
    for (const Case& c:{Case{5,2,4,{}},Case{21,4,6,{}},Case{40,6,14,{}},Case{11,4,6,{{3,4,6}}},Case{60,6,4,{{0,8,10},{25,6,14}}}}) {
      auto gpu=test_value(DitGpu::create(*context,argv[1],model.w,c.text,c.height,c.width,c.images));
      size_t pictures=0;
      for (const DitImage& image:c.images) pictures+=size_t(image.height)*image.width;
      // Two prompts through one recording.
      for (int pass=0;pass<2;++pass) {
        const auto text=qwen4_test_noise(rng,size_t(c.text)*model.w.config.context,1.0f);
        auto latent=qwen4_test_noise(rng,size_t(c.height)*c.width*16,1.5f);
        const auto references=qwen4_test_noise(rng,pictures*16,1.0f);
        const auto prefix=test_value(dit_prefix(model.w,text,c.images,references));
        test_ok(gpu->prefix(text,references));
        if (pictures) {
          // How much the pictures decide, so that the comparison means something.
          const auto other=test_value(dit_prefix(model.w,text,c.images,qwen4_test_noise(rng,pictures*16,1.0f)));
          const auto a=test_value(dit_step(model.w,prefix,latent,c.height,c.width,1.0f));
          const double moved=relative(test_value(dit_step(model.w,other,latent,c.height,c.width,1.0f)),a);
          std::cout<<"other pictures move the velocity by "<<moved<<'\n';
          test_require(moved>5e-3,"the pictures barely matter");
        }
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
      // Loaded through the copy engine, as beside another model: the same bits.
      {
        std::mt19937 own(7);
        auto beside=test_value(DitGpu::create(*context,argv[1],model.w,c.text,c.height,c.width,c.images,true));
        const auto text=qwen4_test_noise(own,size_t(c.text)*model.w.config.context,1.0f);
        const auto latent=qwen4_test_noise(own,size_t(c.height)*c.width*16,1.5f);
        const auto references=qwen4_test_noise(own,pictures*16,1.0f);
        for (DitGpu* each:{gpu.get(),beside.get()}) {
          test_ok(each->prefix(text,references));
          test_ok(each->set_latent(latent));
          test_ok(each->step(1.0f,0.7f));
        }
        test_require(std::ranges::equal(beside->velocity(),gpu->velocity()) &&
            test_value(beside->latent())==test_value(gpu->latent()),"the copy engine's weights give other bits");
      }
      // Guidance: the velocity is N + scale (P - N), with P from the prompt and N from another of another length.
      {
        std::mt19937 own(11);
        constexpr float scale=3.0f;
        const uint32_t other=c.text+19;
        auto guided=test_value(DitGpu::create(*context,argv[1],model.w,c.text,c.height,c.width,c.images,false,
                                              DitNegative{other,c.images,scale}));
        const auto text=qwen4_test_noise(own,size_t(c.text)*model.w.config.context,1.0f);
        const auto against=qwen4_test_noise(own,size_t(other)*model.w.config.context,1.0f);
        const auto latent=qwen4_test_noise(own,size_t(c.height)*c.width*16,1.5f);
        const auto references=qwen4_test_noise(own,pictures*16,1.0f);
        const auto with=test_value(dit_step(model.w,test_value(dit_prefix(model.w,text,c.images,references)),latent,
                                            c.height,c.width,1.0f));
        auto want=test_value(dit_step(model.w,test_value(dit_prefix(model.w,against,c.images,references)),latent,
                                      c.height,c.width,1.0f));
        for (size_t at=0;at<want.size();++at) want[at]+=scale*(with[at]-want[at]);
        test_require(relative(with,want)>1e-2,"the guidance barely matters");
        test_ok(guided->prefix(text,references));
        test_require(!guided->negative_prefix(text,references),"a negative prompt of another length is rejected");
        test_ok(guided->negative_prefix(against,references));
        test_ok(guided->set_latent(latent));
        test_ok(guided->step(1.0f,0.7f));
        const double error=relative(guided->velocity(),want);
        std::cout<<"guided: velocity relative rms "<<error<<", guidance moves it by "<<relative(with,want)<<'\n';
        test_require(error<5e-4,"the guided velocity differs from the reference");
        auto moved=latent;
        for (size_t at=0;at<moved.size();++at) moved[at]+=(0.7f-1.0f)*want[at];
        test_require(relative(test_value(guided->latent()),moved)<5e-4,"latent after a guided step");
        test_require(!gpu->negative_prefix(text,references),"a negative prompt without guidance");
      }
      test_require(!gpu->set_latent(std::vector<float>(3)),"a wrong latent size is rejected");
      test_require(!gpu->prefix(qwen4_test_noise(rng,size_t(c.text)*model.w.config.context,1.0f),std::vector<float>(3)),
                   "reference latents of a wrong size are rejected");
    }
  }
  // Weights read from a file, a block ahead, give the bits of weights held in memory. Five blocks use each of the
  // reader's two buffers again.
  const Model deep(false,5);
  DitWeights filed=deep.w;
  std::vector<Matrix*> matrices{&filed.img_in,&filed.modulation,&filed.norm_out,&filed.proj_out,&filed.time_in,
      &filed.time_out,&filed.text_norm,&filed.text_in,&filed.text_out};
  for (DitBlock& b:filed.blocks)
    matrices.insert(matrices.end(),{&b.to_q,&b.to_k,&b.to_v,&b.to_out,&b.gate_up,&b.out,&b.norm_q,&b.norm_k});
  std::vector<uint8_t> unread;
  auto file=put_on_file(matrices,unread);
  filed.file=&file;
  auto held=test_value(DitGpu::create(*context,argv[1],deep.w,21,4,6,{}));
  auto read=test_value(DitGpu::create(*context,argv[1],filed,21,4,6,{}));
  const auto text=qwen4_test_noise(rng,size_t(21)*deep.w.config.context,1.0f);
  const auto latent=qwen4_test_noise(rng,size_t(4)*6*16,1.5f);
  for (DitGpu* each:{held.get(),read.get()}) {
    test_ok(each->prefix(text,{}));
    test_ok(each->set_latent(latent));
    test_ok(each->step(1.0f,0.7f));
  }
  test_require(std::ranges::equal(read->velocity(),held->velocity()),"weights read from a file give other bits");
}
