#include "cli/image.hpp"
#include "core/test_support.hpp"
#include <utility>
#include <vector>

using namespace zero;
using namespace zero::cli;

namespace {
Result<ImageOptions> parse(std::vector<std::string_view> extra) {
  std::vector<std::string_view> args{"--diffusion-model","d.gguf","--llm","t.gguf","--vae","v.safetensors","-p","a cat"};
  args.insert(args.end(),extra.begin(),extra.end());
  return parse_image(args);
}
}

int main() {
  const auto defaults=test_value(parse({}));
  test_require(defaults.diffusion_model=="d.gguf" && defaults.llm=="t.gguf" && defaults.vae=="v.safetensors" &&
      defaults.prompt=="a cat" && defaults.output=="output.png" && defaults.width==1024 && defaults.height==1024 &&
      defaults.steps==8 && defaults.seed==42 && !defaults.flux_schedule,"defaults");
  const auto given=test_value(parse({"-W","512","--height","768","-s","7","-o","x.png","--prompt","a dog"}));
  test_require(given.width==512 && given.height==768 && given.seed==7 && given.output=="x.png" &&
      given.prompt=="a dog","short and long flags");
  test_require(test_value(parse({"--trace-graph","g"})).trace_graph=="g" && defaults.trace_graph.empty(),"graphs");
  const auto flux=test_value(parse({"--sigmas","flux","--steps","20"}));
  test_require(flux.flux_schedule && flux.steps==20,"flux schedule");
  const auto edit=test_value(parse({"--image","in.png","--mmproj","m.gguf"}));
  test_require(edit.images==std::vector<std::string>{"in.png"} && edit.mmproj=="m.gguf" && defaults.images.empty(),"a picture to edit");
  test_require(test_value(parse({"--image","a.png","--image","b.png","--mmproj","m.gguf"})).images==
               std::vector<std::string>{"a.png","b.png"},"several pictures, in order");
  test_require(!parse({"--image","a","--image","b","--image","c","--image","d","--mmproj","m.gguf"}),"at most three");
  test_require(!parse({"--image","in.png"}),"a picture without the projector");
  test_require(!parse({"-W","500"}),"a width that is not a multiple of 32");
  test_require(!parse({"-H","0"}),"a zero height");
  test_require(!parse({"-W","4096"}),"too large");
  for (const auto& [w,h]:{std::pair{"2752","1536"},std::pair{"1696","2528"},std::pair{"2048","2048"}})
    test_require(parse({"-W",w,"-H",h}).has_value(),"a native size of the model");
  test_require(!parse({"-W","2784","-H","512"}),"a side that is too long");
  test_require(!parse({"-W","2752","-H","1600"}),"too many pixels");
  // The decoder works in strips of 256 rows from 1024x1024 pixels up, and on smaller pictures all at once.
  for (const auto& [w,h]:{std::pair{1024u,1024u},std::pair{2752u,1536u},std::pair{1536u,2752u},std::pair{2048u,512u}})
    test_require(qwen_image::decoder_strip_rows(w,h)==256,"strips from 1024x1024 up");
  for (const auto& [w,h]:{std::pair{512u,512u},std::pair{1024u,992u},std::pair{2752u,352u}})
    test_require(!qwen_image::decoder_strip_rows(w,h),"a smaller picture at once");
  test_require(!parse({"--steps","4"}),"the Turbo schedule has 8 steps");
  test_require(!parse({"--sigmas","linear"}),"an unknown schedule");
  test_require(!parse({"--seed","-1"}),"a negative seed");
  test_require(!parse({"--seed"}),"a missing value");
  test_require(defaults.cfg_scale==1.0f && defaults.negative_prompt.empty(),"no guidance");
  const auto steered=test_value(parse({"--cfg-scale","2.5","--negative-prompt","blurry"}));
  test_require(steered.cfg_scale==2.5f && steered.negative_prompt=="blurry","guidance");
  test_require(test_value(parse({"--cfg-scale","3"})).negative_prompt.empty(),"guidance against an empty prompt");
  test_require(!parse({"--negative-prompt","blurry"}),"a negative prompt that guidance would ignore");
  test_require(!parse({"--cfg-scale","0.5"}),"a scale below 1");
  test_require(!parse({"--cfg-scale","inf"}),"a scale that is not finite");
  test_require(!parse({"--cfg-scale","x"}),"a scale that is not a number");
  test_require(!parse({"--nonsense","4"}),"an unsupported flag");
  test_require(!parse_image(std::vector<std::string_view>{"-p","x"}),"missing model files");
}
