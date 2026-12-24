// Manual tool: decodes a dumped latent on the GPU, writes the PNG and compares with dumped pixels.
//   qwen_image_vae_check KERNEL_DIR VAE.safetensors LATENT.npy OUT.png [PIXELS.npy]
#include "format/npy.hpp"
#include "format/safetensors.hpp"
#include "qwen-image/png.hpp"
#include "qwen-image/vae_gpu.hpp"
#include <algorithm>
#include <cmath>
#include <iostream>

using namespace zero;
using namespace zero::qwen_image;

namespace {
[[nodiscard]] Status run(std::span<char*> args) {
  if (args.size()<5 || args.size()>6) return failure("usage: KERNEL_DIR VAE.safetensors LATENT.npy OUT.png [PIXELS.npy]");
  ZERO_ASSIGN(file,SafeTensorsFile::open(args[2]));
  ZERO_ASSIGN(vae,load_vae_decoder(file.tensors()));
  ZERO_ASSIGN(latent,read_npy(args[3]));
  if (latent.shape.size()<3) return failure("latent: unexpected rank",ErrorCode::validation);
  const auto height=static_cast<uint32_t>(latent.shape[latent.shape.size()-2]);
  const auto width=static_cast<uint32_t>(latent.shape.back());
  ZERO_ASSIGN(context,ZeContext::create());
  ZERO_ASSIGN(gpu,VaeGpu::create(*context,args[1],vae,height,width));
  ZERO_ASSIGN(bytes,gpu->decode(latent.values));
  ZERO_CHECK(write_png(args[4],gpu->width(),gpu->height(),bytes));
  std::cout<<"wrote "<<args[4]<<", "<<gpu->width()<<'x'<<gpu->height()<<", "<<gpu->device_bytes()/1000000<<" MB of device buffers\n";
  if (args.size()<6) return {};
  ZERO_ASSIGN(want,read_npy(args[5]));
  ZERO_ASSIGN(got,gpu->values());
  if (want.values.size()!=got.size()) return failure("pixels: unexpected size",ErrorCode::validation);
  double error=0, norm=0, peak=0;
  for (size_t i=0;i<got.size();++i) {
    const double d=std::clamp((double(got[i])+1.0)*0.5,0.0,1.0)-double(want.values[i]);
    error+=d*d;
    norm+=double(want.values[i])*double(want.values[i]);
    peak=std::max(peak,std::abs(d));
  }
  std::cout<<"pixels: relative rms "<<std::sqrt(error/std::max(norm,1e-30))<<", max "<<peak<<'\n';
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(std::span(argv,static_cast<size_t>(argc)));
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
