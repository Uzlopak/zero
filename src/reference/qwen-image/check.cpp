// Manual tool: compares the CPU references with the arrays tests/qwen-image/oracle.dgl dumped. Each stage takes
// the oracle's input, so a difference belongs to that stage.
//   qwen_image_reference_check MODEL_DIR DUMP_DIR text|vae|dit [steps]
#include "format/gguf.hpp"
#include "format/npy.hpp"
#include "format/safetensors.hpp"
#include "qwen-image/noise.hpp"
#include "qwen-image/prompt.hpp"
#include "qwen-image/schedule.hpp"
#include "reference/qwen-image/dit.hpp"
#include "reference/qwen-image/text.hpp"
#include "reference/qwen-image/vae.hpp"
#include <algorithm>
#include <cmath>
#include <iostream>

using namespace zero;
using namespace zero::qwen_image;

namespace {
// Largest absolute difference and the RMS difference relative to the oracle's RMS.
Status report(const std::string& name, std::span<const float> ours, std::span<const float> oracle) {
  if (ours.size()!=oracle.size())
    return failure(name+": "+std::to_string(ours.size())+" values, oracle has "+std::to_string(oracle.size()),
                   ErrorCode::validation);
  double error=0, norm=0, peak=0;
  for (size_t i=0;i<ours.size();++i) {
    const double d=double(ours[i])-double(oracle[i]);
    error+=d*d;
    norm+=double(oracle[i])*double(oracle[i]);
    peak=std::max(peak,std::abs(d));
  }
  std::cout<<name<<": relative rms "<<std::sqrt(error/std::max(norm,1e-30))<<", max "<<peak<<'\n'<<std::flush;
  return {};
}

[[nodiscard]] Status check_text(const std::string& models, const std::string& dump) {
  ZERO_ASSIGN(file,GgufFile::open(models+"/Qwen-Image-2.1-Turbo-Uncensored-Q8_0.gguf"));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(weights,load_text(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(prompt,encode_prompt(tokenizer,"a red apple on a wooden table"));
  ZERO_ASSIGN(oracle,read_npy(dump+"/context.npy"));
  std::cout<<"tokens "<<prompt.tokens.size()<<", dropped "<<prompt.drop<<'\n';
  ZERO_ASSIGN(context,encode_text(weights,prompt.tokens,prompt.drop));
  return report("context",context,oracle.values);
}

[[nodiscard]] Status check_vae(const std::string& models, const std::string& dump) {
  ZERO_ASSIGN(file,SafeTensorsFile::open(models+"/qwen_image_2.1_vae_bf16.safetensors"));
  ZERO_ASSIGN(vae,load_vae_decoder(file.tensors()));
  ZERO_ASSIGN(latent,read_npy(dump+"/latent8.npy"));
  ZERO_ASSIGN(denormalized,read_npy(dump+"/vae_latent.npy"));
  ZERO_ASSIGN(pixels,read_npy(dump+"/pixels.npy"));
  if (latent.shape.size()<3) return failure("latent8: unexpected rank",ErrorCode::validation);
  const Image input{vae.latent_channels,static_cast<uint32_t>(latent.shape[latent.shape.size()-2]),
                    static_cast<uint32_t>(latent.shape.back()),latent.values};
  std::vector<float> scaled=input.values;
  const size_t area=size_t(input.height)*input.width;
  if (scaled.size()!=area*input.channels) return failure("latent8: unexpected size",ErrorCode::validation);
  for (size_t i=0;i<scaled.size();++i) scaled[i]=scaled[i]*vae.deviation[i/area]+vae.mean[i/area];
  ZERO_CHECK(report("latent de-normalization",scaled,denormalized.values));
  ZERO_ASSIGN(image,decode_latent(vae,input));
  for (float& x:image.values) x=std::clamp((x+1.0f)*0.5f,0.0f,1.0f);
  return report("pixels",image.values,pixels.values);
}

[[nodiscard]] Status check_dit(const std::string& models, const std::string& dump, uint32_t steps) {
  ZERO_ASSIGN(file,GgufFile::open(models+"/Qwen-Image-2.1-Turbo-AD-Q4_K.gguf"));
  ZERO_ASSIGN(weights,load_dit(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(context,read_npy(dump+"/context.npy"));
  ZERO_ASSIGN(noise,read_npy(dump+"/noise.npy"));
  std::vector<float> ours(noise.values.size());
  philox_normal(42,ours);
  ZERO_CHECK(report("noise",ours,noise.values));
  if (noise.shape.size()<3) return failure("noise: unexpected rank",ErrorCode::validation);
  const auto height=static_cast<uint32_t>(noise.shape[noise.shape.size()-2]);
  const auto width=static_cast<uint32_t>(noise.shape.back());
  ZERO_ASSIGN(prefix,dit_prefix(weights,context.values));
  const auto sigmas=turbo_sigmas();
  std::vector<float> x=noise.values;
  for (uint32_t i=0;i<steps && i+1<sigmas.size();++i) {
    ZERO_ASSIGN(velocity,dit_step(weights,prefix,x,height,width,sigmas[i]));
    ZERO_ASSIGN(next,read_npy(dump+"/latent"+std::to_string(i+1)+".npy"));
    if (next.values.size()!=x.size()) return failure("latent: unexpected size",ErrorCode::validation);
    std::vector<float> theirs(x.size());
    for (size_t at=0;at<x.size();++at) theirs[at]=(next.values[at]-x[at])/(sigmas[i+1]-sigmas[i]);
    ZERO_CHECK(report("step "+std::to_string(i+1)+" velocity",velocity,theirs));
    x=std::move(next.values);
  }
  return {};
}

[[nodiscard]] Status run(std::span<char*> args) {
  if (args.size()<4 || args.size()>5) return failure("usage: MODEL_DIR DUMP_DIR text|vae|dit [steps]");
  const std::string models=args[1], dump=args[2], stage=args[3];
  uint32_t steps=1;
  if (args.size()==5) { ZERO_ASSIGN(given,parse_number<uint32_t>(args[4],"steps")); steps=given; }
  if (stage=="text") return check_text(models,dump);
  if (stage=="vae") return check_vae(models,dump);
  if (stage=="dit") return check_dit(models,dump,steps);
  return failure("unknown stage "+stage);
}
}

int main(int argc, char** argv) {
  const auto status=run(std::span(argv,static_cast<size_t>(argc)));
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
