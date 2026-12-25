// vae_conv_prep against vae_conv and then vae_prep: the same bits. Those two are tested against the CPU reference.
#include "core/test_support.hpp"
#include "qwen-image/vae_planes.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  using namespace zero::qwen_image;
  test_require(argc==2,"usage: qwen_image_vae_conv_prep_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto conv=test_value(Qwen4ZeKernel::load(*context,argv[1],"vae_conv"));
  const auto prep=test_value(Qwen4ZeKernel::load(*context,argv[1],"vae_prep"));
  const auto fused=test_value(Qwen4ZeKernel::load(*context,argv[1],"vae_conv_prep"));
  std::mt19937 rng(9);
  struct Case { uint32_t inputs, outputs, kernel, height, width; };
  // Odd and even counts of output tiles, one and several blocks of 64 columns, more threads than rows.
  for (const Case c:{Case{32,112,3,5,40},Case{144,144,3,5,72},Case{144,144,1,3,64},Case{288,144,3,9,136},
                     Case{48,240,3,6,328},Case{288,288,3,3,200},Case{144,144,3,1,8}}) {
    const Planes in{c.inputs,c.height,c.width}, out{c.outputs,c.height,c.width};
    test_require(fuses(in,c.outputs),"the engine fuses this shape");
    const Conv weights{c.outputs,c.inputs,c.kernel,qwen4_test_noise(rng,size_t(c.outputs)*c.inputs*c.kernel*c.kernel,0.05f),
                       qwen4_test_noise(rng,c.outputs,0.5f)};
    const auto blocked=test_value(to_planes(in,qwen4_test_noise(rng,size_t(c.inputs)*c.height*c.width,2.0f)));
    const auto packed=test_value(pack_conv(weights));
    std::vector<_Float16> halves;
    for (const float v:blocked) halves.push_back(static_cast<_Float16>(v));
    const auto x=qwen4_test_upload(*context,halves), w=qwen4_test_upload(*context,packed.weights);
    const auto b=qwen4_test_upload(*context,packed.bias), gamma=qwen4_test_upload(*context,qwen4_test_noise(rng,c.outputs,1.0f));
    const auto middle=qwen4_test_upload(*context,std::vector<float>(out.values()));
    // What must not be written holds a mark.
    const std::vector<uint16_t> mark(out.values(),0x1234);
    const auto want=qwen4_test_upload(*context,mark), got=qwen4_test_upload(*context,mark);
    const ConvGrid split=conv_grid(c.height,c.width,out.groups());
    const FusedGrid whole=fused_grid(c.height,c.width,out.groups());
    const auto u=[](uint32_t v){ return ZeArg::u32(v); };
    auto batch=test_value(ZeBatch::create(*context,3));
    test_ok(batch.add("vae_conv",conv.kernel,split.groups,{ConvGrid::threads*8,1,1},
        {x,w,b,middle,u(c.width),u(c.height),u(in.plane()),u(in.groups()),u(out.groups()),u(c.kernel),u(0),u(split.chunk)}));
    test_ok(batch.add("vae_prep",prep.kernel,{(c.width+9)/8,c.height+2,1},{8,1,1},
        {middle,gamma,want,u(c.width),u(c.height),u(out.groups()),u(2)}));
    test_ok(batch.add("vae_conv_prep",fused.kernel,whole.groups,{ConvGrid::threads*8,1,1},
        {x,w,b,got,gamma,u(c.width),u(c.height),u(in.plane()),u(in.groups()),u(out.groups()),u(c.kernel),u(whole.blocks),u(whole.chunk)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    std::vector<bool> image(out.values());
    for (uint32_t channel=0;channel<c.outputs;++channel)
      for (uint32_t row=0;row<c.height;++row)
        for (uint32_t column=0;column<c.width;++column) image[out.index(channel,row,column)]=true;
    const std::string shape=std::to_string(c.inputs)+" to "+std::to_string(c.outputs);
    for (size_t i=0;i<out.values();++i) {
      test_require(got.data<uint16_t>()[i]==(image[i]?want.data<uint16_t>()[i]:0x1234),shape+": value "+std::to_string(i));
      test_require(image[i] || want.data<uint16_t>()[i]==0,shape+": vae_prep clears the border");
    }
  }
}
