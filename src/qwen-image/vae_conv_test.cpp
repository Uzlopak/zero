// vae_conv against the CPU convolution, on FP16-representable inputs.
#include "core/test_support.hpp"
#include "qwen-image/vae_planes.hpp"
#include "reference/qwen-image/vae.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  using namespace zero::qwen_image;
  test_require(argc==2,"usage: qwen_image_vae_conv_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto conv=test_value(Qwen4ZeKernel::load(*context,argv[1],"vae_conv"));
  std::mt19937 rng(5);
  struct Case { uint32_t inputs, outputs, kernel, height, width; bool add; };
  // Sizes that are not multiples of the tile, channel counts below and above one group.
  for (const Case c:{Case{16,16,3,8,32,false},Case{64,144,3,6,34,false},Case{144,4,3,5,7,false},
                     Case{32,48,1,3,40,false},Case{48,32,3,9,66,true},Case{48,640,3,9,131,false}}) {
    Conv weights{c.outputs,c.inputs,c.kernel,qwen4_test_noise(rng,size_t(c.outputs)*c.inputs*c.kernel*c.kernel,0.05f),
                 qwen4_test_noise(rng,c.outputs,0.5f)};
    for (float& w:weights.weight) w=float(_Float16(w));
    Image input{c.inputs,c.height,c.width,qwen4_test_noise(rng,size_t(c.inputs)*c.height*c.width,2.0f)};
    for (float& x:input.values) x=float(_Float16(x));
    const Planes in{c.inputs,c.height,c.width}, out{c.outputs,c.height,c.width};
    const auto blocked=test_value(to_planes(in,input.values));
    const auto packed=test_value(pack_conv(weights));
    std::vector<_Float16> halves;
    for (const float v:blocked) halves.push_back(static_cast<_Float16>(v));
    const auto x=qwen4_test_upload(*context,halves);
    const auto w=qwen4_test_upload(*context,packed.weights);
    const auto b=qwen4_test_upload(*context,packed.bias);
    const auto before=qwen4_test_noise(rng,size_t(c.outputs)*c.height*c.width,1.0f);
    const auto start=c.add?test_value(to_planes(out,before)):std::vector<float>(out.values(),0.0f);
    const auto y=qwen4_test_upload(*context,start);
    const ConvGrid split=conv_grid(c.height,c.width,out.groups());
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("vae_conv",conv.kernel,split.groups,{ConvGrid::threads*8,1,1},
        {x,w,b,y,ZeArg::u32(c.width),ZeArg::u32(c.height),ZeArg::u32(in.plane()),ZeArg::u32(in.groups()),
         ZeArg::u32(out.groups()),ZeArg::u32(c.kernel),ZeArg::u32(c.add),ZeArg::u32(split.chunk)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    auto want=test_value(convolve(weights,input)).values;
    if (c.add) for (size_t i=0;i<want.size();++i) want[i]+=before[i];
    const auto got=test_value(from_planes(out,std::span(y.data<float>(),out.values())));
    qwen4_test_close("convolution "+std::to_string(c.inputs)+" to "+std::to_string(c.outputs),got,want);
    // Nothing is written outside the image.
    auto kept=test_value(to_planes(out,got));
    test_require(std::equal(kept.begin(),kept.end(),y.data<float>()),"the border changed");
  }
}
