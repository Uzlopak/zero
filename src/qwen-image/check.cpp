// Manual tool: the whole pipeline on the GPU for tests/qwen-image/oracle.dgl's seed and a prompt (the script's), comparing the
// conditioning and each step's latent with its dumps, and writing the PNG. The stages run one after another, each
// freeing its weights. With "reference", the conditioning and the first step are also compared with the FP32 CPU
// reference (minutes).
//   qwen_image_check KERNEL_DIR MODEL_DIR DUMP_DIR OUT.png PROMPT [reference]
#include "format/gguf.hpp"
#include "format/npy.hpp"
#include "format/safetensors.hpp"
#include "qwen-image/dit_gpu.hpp"
#include "qwen-image/noise.hpp"
#include "qwen-image/prompt.hpp"
#include "qwen-image/text_gpu.hpp"
#include "qwen-image/png.hpp"
#include "qwen-image/schedule.hpp"
#include "qwen-image/vae_gpu.hpp"
#include "reference/qwen-image/dit.hpp"
#include "reference/qwen-image/text.hpp"
#include <cmath>
#include <iostream>

using namespace zero;
using namespace zero::qwen_image;

namespace {
void report(const std::string& name, std::span<const float> got, std::span<const float> want) {
  double error=0, norm=0, peak=0;
  for (size_t i=0;i<got.size() && i<want.size();++i) {
    const double d=double(got[i])-want[i];
    error+=d*d; norm+=double(want[i])*want[i]; peak=std::max(peak,std::abs(d));
  }
  std::cout<<name<<": relative rms "<<std::sqrt(error/std::max(norm,1e-30))<<", max "<<peak<<'\n'<<std::flush;
}

[[nodiscard]] Status run(std::span<char*> args) {
  if (args.size()<6 || args.size()>7) return failure("usage: KERNEL_DIR MODEL_DIR DUMP_DIR OUT.png PROMPT [reference]");
  const std::string models=args[2], dump=args[3];
  ZERO_ASSIGN(context,ZeContext::create());
  std::vector<float> conditioning;
  {
    ZERO_ASSIGN(text_file,GgufFile::open(models+"/Qwen-Image-2.1-Turbo-Uncensored-Q8_0.gguf"));
    ZERO_ASSIGN(tokenizer,Tokenizer::create(text_file));
    ZERO_ASSIGN(text_weights,load_text(text_file.tensors(),{text_file.data(),text_file.mapped_size()}));
    ZERO_ASSIGN(prompt,encode_prompt(tokenizer,args[5]));
    ZERO_ASSIGN(encoder,TextGpu::create(*context,args[1],text_weights,static_cast<uint32_t>(prompt.tokens.size())));
    std::cout<<prompt.tokens.size()<<" prompt tokens, "<<encoder->device_bytes()/1000000<<" MB of device buffers\n";
    ZERO_ASSIGN(encoded,encoder->encode(prompt.tokens,prompt.drop));
    conditioning=std::move(encoded);
    ZERO_ASSIGN(theirs,read_npy(dump+"/context.npy"));
    report("conditioning against sd.cpp",conditioning,theirs.values);
    if (args.size()==7) {
      ZERO_ASSIGN(want,encode_text(text_weights,prompt.tokens,prompt.drop));
      report("conditioning against the CPU reference",conditioning,want);
    }
  }
  ZERO_ASSIGN(file,GgufFile::open(models+"/Qwen-Image-2.1-Turbo-AD-Q4_K.gguf"));
  ZERO_ASSIGN(weights,load_dit(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(noise,read_npy(dump+"/noise.npy"));
  if (noise.shape.size()<3) return failure("noise: unexpected rank",ErrorCode::validation);
  const auto height=static_cast<uint32_t>(noise.shape[noise.shape.size()-2]);
  const auto width=static_cast<uint32_t>(noise.shape.back());
  const auto tokens=static_cast<uint32_t>(conditioning.size()/weights.config.context);
  std::vector<float> start(noise.values.size());
  philox_normal(42,start);
  report("seeded noise against sd.cpp",start,noise.values);
  std::vector<float> latent;
  {
    ZERO_ASSIGN(gpu,DitGpu::create(*context,args[1],weights,tokens,height,width));
    std::cout<<tokens<<" text tokens, "<<height<<'x'<<width<<" latent, "<<gpu->device_bytes()/1000000
             <<" MB of device buffers\n";
    ZERO_CHECK(gpu->prefix(conditioning));
    ZERO_CHECK(gpu->set_latent(start));
    const auto sigmas=turbo_sigmas();
    std::vector<float> before=start;
    for (size_t i=0;i+1<sigmas.size();++i) {
      ZERO_CHECK(gpu->step(sigmas[i],sigmas[i+1]));
      if (!i && args.size()==7) {
        ZERO_ASSIGN(prefix,dit_prefix(weights,conditioning));
        ZERO_ASSIGN(want,dit_step(weights,prefix,start,height,width,sigmas[0]));
        report("step 1 velocity against the CPU reference",gpu->velocity(),want);
      }
      ZERO_ASSIGN(next,read_npy(dump+"/latent"+std::to_string(i+1)+".npy"));
      std::vector<float> theirs(next.values.size());
      for (size_t at=0;at<theirs.size() && at<before.size();++at)
        theirs[at]=(next.values[at]-before[at])/(sigmas[i+1]-sigmas[i]);
      before=std::move(next.values);
      ZERO_ASSIGN(now,gpu->latent());
      report("step "+std::to_string(i+1)+" latent against sd.cpp",now,before);
      latent=std::move(now);
    }
  }
  ZERO_ASSIGN(vae_file,SafeTensorsFile::open(models+"/qwen_image_2.1_vae_bf16.safetensors"));
  ZERO_ASSIGN(vae,load_vae_decoder(vae_file.tensors()));
  ZERO_ASSIGN(decoder,VaeGpu::create(*context,args[1],vae,height,width));
  ZERO_ASSIGN(bytes,decoder->decode(latent));
  ZERO_CHECK(write_png(args[4],decoder->width(),decoder->height(),bytes));
  std::cout<<"wrote "<<args[4]<<'\n';
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(std::span(argv,static_cast<size_t>(argc)));
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
