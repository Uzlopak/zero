#include "cli/image.hpp"

namespace zero::cli {
std::string_view image_help() {
  return "usage: zero image --diffusion-model FILE --llm FILE --vae FILE -p TEXT [-W N] [-H N] [-s SEED] [-o FILE]\n"
         "                  [--image FILE --mmproj FILE] [--cfg-scale N [--negative-prompt TEXT]]\n"
         "  --diffusion-model FILE  Qwen-Image 2.1 DiT (GGUF, Q4_K/Q5_K or Q8_0)\n"
         "  --llm FILE              Qwen3-VL-8B text encoder (GGUF, Q8_0)\n"
         "  --vae FILE              Qwen-Image 2.1 VAE (safetensors)\n"
         "  -p, --prompt TEXT\n"
         "  --cfg-scale N           guidance: above 1, each step also runs against the negative prompt and moves N times as\n"
         "                          far from it (default 1, off). Denoising then takes about twice as long\n"
         "  --negative-prompt TEXT  what guidance steers away from (default empty)\n"
         "  --image FILE            change this picture as the prompt says; up to 3, image 1, 2 and 3 in the prompt\n"
         "  --mmproj FILE           Qwen3-VL-8B vision projector (GGUF, F16), for --image\n"
         "  -W, --width N, -H, --height N   multiples of 32 up to 2048 (default 1024)\n"
         "  -s, --seed N            (default 42)\n"
         "  -o, --output FILE       RGBA PNG (default output.png)\n"
         "  --sigmas NAME           qwen-image-2.1-turbo (default, 8 steps) or flux\n"
         "  --steps N               steps of the flux schedule\n"
         "  --trace-graph DIR       GPU time per kernel on stderr and a Mermaid flowchart per stage in DIR\n";
}

Result<ImageOptions> parse_image(std::span<const std::string_view> args) {
  ImageOptions o;
  for (size_t i=0;i<args.size();++i) {
    const std::string_view flag=args[i];
    if (i+1>=args.size()) return failure("missing value or unknown option: "+std::string(flag));
    const std::string_view value=args[++i];
    if (flag=="--diffusion-model") o.diffusion_model=value;
    else if (flag=="--llm") o.llm=value;
    else if (flag=="--vae") o.vae=value;
    else if (flag=="-p" || flag=="--prompt") o.prompt=value;
    else if (flag=="-o" || flag=="--output") o.output=value;
    else if (flag=="--image") o.images.emplace_back(value);
    else if (flag=="--mmproj") o.mmproj=value;
    else if (flag=="--trace-graph") o.trace_graph=value;
    else if (flag=="--negative-prompt") o.negative_prompt=value;
    else if (flag=="--cfg-scale") { ZERO_ASSIGN(n,parse_number<float>(value,"cfg scale")); o.cfg_scale=n; }
    else if (flag=="-W" || flag=="--width") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"width")); o.width=n; }
    else if (flag=="-H" || flag=="--height") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"height")); o.height=n; }
    else if (flag=="--steps") { ZERO_ASSIGN(n,parse_number<uint32_t>(value,"steps")); o.steps=n; }
    else if (flag=="-s" || flag=="--seed") { ZERO_ASSIGN(n,parse_number<uint64_t>(value,"seed")); o.seed=n; }
    else if (flag=="--sigmas") {
      if (value!="flux" && value!="qwen-image-2.1-turbo") return failure("unknown schedule: "+std::string(value));
      o.flux_schedule=value=="flux";
    } else return failure("unknown option: "+std::string(flag));
  }
  if (o.diffusion_model.empty() || o.llm.empty() || o.vae.empty())
    return failure("--diffusion-model, --llm and --vae are required");
  if (o.images.size()>qwen_image::max_pictures) return failure("--image can be given at most 3 times");
  if (!o.images.empty() && o.mmproj.empty()) return failure("--image needs --mmproj");
  for (const uint32_t side:{o.width,o.height})
    if (!side || side%32 || side>2048) return failure("width and height are multiples of 32 up to 2048");
  if (!o.flux_schedule && o.steps!=8) return failure("the Turbo schedule has 8 steps; other counts need --sigmas flux");
  if (!o.steps || o.steps>1000) return failure("steps are 1 to 1000");
  if (!(o.cfg_scale>=1.0f && o.cfg_scale<=100.0f)) return failure("the cfg scale is 1 (off) to 100");
  if (o.cfg_scale==1.0f && !o.negative_prompt.empty()) return failure("--negative-prompt needs --cfg-scale above 1");
  return o;
}
}
