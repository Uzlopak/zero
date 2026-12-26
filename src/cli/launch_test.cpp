#include "cli/launch_menu.hpp"
#include "core/test_support.hpp"

#include <algorithm>

using namespace zero;

namespace {
LaunchSettings settings() { return test_value(LaunchSettings::create({"a.gguf_file","b.gguf_file"})); }
bool has(const std::vector<std::string>& args,std::initializer_list<std::string_view> part) {
  return !std::ranges::search(args,part).empty();
}
bool shows(const LaunchSettings& s,LaunchKey key) { return std::ranges::contains(s.shown(),key); }
const LaunchPaths paths{"/models","/drafter","/store"};

void defaults_and_command() {
  test_require(!LaunchSettings::create({}),"an engram table is required");
  const auto args=settings().arguments(paths);
  test_require(has(args,{"--model","/models/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"}) &&
               has(args,{"--ple","/models/engram/a.gguf_file"}) && has(args,{"--draft"}) && has(args,{"--cache-ram","2048"}) &&
               has(args,{"--parallel","1","-ctk","nvfp4","-ctv","nvfp4","-c","131072","--port","8080"}),"default command");
  test_require(!has(args,{"--think"}) && !has(args,{"--expert-cache-max-slots"}) && !has(args,{"--mmproj"}),"defaults off");
}

void prompt_cache_values() {
  auto s=settings();
  test_require(shows(s,LaunchKey::ramsize) && !shows(s,LaunchKey::disksize) && !s.disabled(LaunchKey::ramsize),"ram");
  s.step(LaunchKey::cache,1);
  auto args=s.arguments(paths);
  test_require(s.value(LaunchKey::cache)=="disk" && shows(s,LaunchKey::disksize) && !shows(s,LaunchKey::ramsize) &&
               has(args,{"--cache-disk","/store/prompts","--cache-disk-max-size","8192","--start-prompt-cache",
                         "--start-cache-dir","/store/starts"}) && !has(args,{"--cache-ram"}),"disk");
  s.step(LaunchKey::cache,1);
  test_require(s.value(LaunchKey::cache)=="none" && shows(s,LaunchKey::ramsize) && s.disabled(LaunchKey::ramsize) &&
               has(s.arguments(paths),{"--cache-ram","0"}),"none keeps a disabled size row");
}

void images_and_drafting_exclude_each_other() {
  auto s=settings();
  s.step(LaunchKey::draft,1);  // dflash2
  s.step(LaunchKey::mmproj,1);
  test_require(s.value(LaunchKey::draft)=="mtp","the row changed last wins");
  s.step(LaunchKey::draft,1);
  test_require(s.value(LaunchKey::mmproj)=="off" && has(s.arguments(paths),{"--model-draft","/drafter"}),"drafting wins");
}

// The most tokens a model drafter proposes; the lookup alone always takes up to 7.
void drafted_tokens() {
  auto s=settings();  // draft mtp
  test_require(s.value(LaunchKey::drafts)=="auto" && !s.disabled(LaunchKey::drafts) &&
               !has(s.arguments(paths),{"--spec-draft-n-max"}),"the drafter's own default");
  s.step(LaunchKey::drafts,-1);
  test_require(s.value(LaunchKey::drafts)=="3" && has(s.arguments(paths),{"--spec-draft-n-max","3"}),"MTP drafts 1 to 3");
  s.step(LaunchKey::drafts,1);
  test_require(s.value(LaunchKey::drafts)=="auto","around the end of MTP's range");
  s.step(LaunchKey::draft,1);  // dflash2
  s.step(LaunchKey::drafts,-1);
  test_require(s.value(LaunchKey::drafts)=="7" && has(s.arguments(paths),{"--spec-draft-n-max","7"}),"DFlash 2 drafts 1 to 7");
  s.step(LaunchKey::draft,-1);
  test_require(s.value(LaunchKey::drafts)=="3","a value MTP cannot take is lowered");
  s.step(LaunchKey::draft,1);
  s.step(LaunchKey::draft,1);  // ngram
  test_require(s.disabled(LaunchKey::drafts) && !has(s.arguments(paths),{"--spec-draft-n-max"}),"the lookup alone");
  s.load("draft=off\n");
  test_require(s.disabled(LaunchKey::drafts) && !has(s.arguments(paths),{"--spec-draft-n-max"}),"no drafting");
  s.load("draft=ngram+mtp\ndrafts=7\n");
  test_require(s.value(LaunchKey::drafts)=="3","a saved value out of range is lowered");
  const auto frame=launch_frame({s},{},"",0);
  test_require(frame.contains("Drafted tokens, at most      < 3 >"),"row");
  s.load("draft=ngram\n");
  test_require(launch_frame({s},{},"",0).contains("7, fixed"),"fixed");
}

void experts_in_ram() {
  auto s=settings();
  s.step(LaunchKey::experts,-1);
  test_require(s.value(LaunchKey::experts)=="192" && has(s.arguments(paths),{"--expert-cache-max-slots","192"}),"192 experts");
}

void saved_settings() {

  auto s=settings();
  s.load("think=on\nengram=b.gguf_file\ncontext=999\nunknown=1\nparallel=4\ncache=4096\n");
  test_require(s.value(LaunchKey::think)=="on" && s.value(LaunchKey::engram)=="b.gguf_file" &&
               s.value(LaunchKey::context)=="131072" && s.value(LaunchKey::parallel)=="4" &&
               s.value(LaunchKey::cache)=="ram" && s.value(LaunchKey::ramsize)=="4096","only known values are taken");
  auto again=settings();
  again.load(s.save());
  test_require(again.save()==s.save(),"round trip");
  again.load("cache=0\n");
  test_require(again.value(LaunchKey::cache)=="none","an old size of 0");
}

void qwen_image() {
  auto s=settings();
  test_require(!s.image() && shows(s,LaunchKey::model),"Qwen4 is the default");
  s.step(LaunchKey::model,1);
  test_require(s.image() && s.shown()==std::vector<LaunchKey>{LaunchKey::model,LaunchKey::port},"only a model and a port");
  const auto args=s.arguments({"/models","/drafter","/store","/image"});
  test_require(has(args,{"--diffusion-model","/image/Qwen-Image-2.1-Turbo-AD-Q4_K.gguf"}) && has(args,{"--port","8080"}) &&
               has(args,{"--diffusion-model","/image/qwen-image-2.1-Q8_0.gguf"}) &&
               has(args,{"--image-mmproj","/image/mmproj-Qwen3VL-8B-Instruct-F16.gguf"}) &&
               has(args,{"--vae","/image/qwen_image_2.1_vae_bf16.safetensors"}) && !has(args,{"--model"}),"image command");
  auto again=settings();
  again.load(s.save());
  test_require(again.image(),"saved");
  const auto frame=launch_frame({s},{},"",0);
  test_require(frame.contains("< qwen-image >") && !frame.contains("KV cache"),"frame");
  s.step(LaunchKey::model,1);
  test_require(s.both() && !s.image() && shows(s,LaunchKey::context),"chat and pictures keep the chat's settings");
  const auto two=s.arguments({"/models","/drafter","/store","/image"});
  test_require(has(two,{"--model","/models/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"}) &&
               has(two,{"--diffusion-model","/image/qwen-image-2.1-Q8_0.gguf"}) && has(two,{"--port","8080"}),"one command for both");
  test_require(launch_frame({s},{},"",0).contains("pictures at /image"),"what it does");
  again.load(s.save());
  test_require(again.both(),"saved too");
}

void keys_and_movement() {
  using enum LaunchInput;
  test_require(launch_inputs("\x1b[A\x1b[Bk j l h\n")==std::vector<LaunchInput>{up,down,up,next,down,next,next,next,previous,enter},"keys");
  test_require(launch_inputs("\x1b[<35;10;5M\x1b[1;5B\x1bOBq")==std::vector<LaunchInput>{down,quit},"other sequences are skipped whole");
  LaunchMenu menu{settings()};
  menu.settings.load("cache=none\n");
  for (size_t i=0;i<16 && menu.selected()!=LaunchKey::cache;++i) menu.press(down);
  menu.press(down);
  test_require(menu.selected()==LaunchKey::port,"down skips the disabled row");
  menu.press(up);
  test_require(menu.selected()==LaunchKey::cache,"up skips it too");
  test_require(menu.press(enter)==LaunchAction::start && menu.press(quit)==LaunchAction::leave,"actions");
}

void estimate_and_frame() {
  constexpr uint64_t gib=1ull<<30;
  FitSizes sizes;
  sizes.weights=4*gib; sizes.experts=16*gib; sizes.state_full=2*gib; sizes.prefill=gib; sizes.checkpoints=2*gib;
  const FitPlan plan{.peak=25*gib,.required=27*gib};
  auto fits=launch_memory(sizes,plan,30*gib,2*gib);
  test_require(fits.fits && fits.total==25*gib && fits.margin==5*gib && fits.experts==16*gib,"fits");
  auto short_of=launch_memory(sizes,plan,20*gib,2*gib);
  test_require(!short_of.fits && short_of.total==25*gib && short_of.margin==7*gib,"short");
  const LaunchMenu menu{settings()};
  const auto frame=launch_frame(menu,short_of,"",20*gib);
  test_require(frame.contains("Image input (mmproj)         [ ]") && frame.contains("< mtp >") &&
               frame.contains("DOES NOT FIT: short by 7.0 GiB") && frame.contains("20.0 GiB of memory available"),"frame");
  test_require(frame.contains("weights without experts") && frame.contains("expert weights ") && !frame.contains("all in RAM") &&
               frame.contains("RAM-Usage with every slot at full context\n"),"the texts of the estimate");
  test_require(!frame.contains("disk cache staging") && launch_memory(sizes,{.peak=1,.required=1,.disk_staging=3*gib},gib,0).staging==3*gib &&
               launch_frame(menu,{.staging=3*gib},"",0).contains("disk cache staging              3.0 GiB"),"staging has its own row");
  // What drafting and image input add is shown apart from what the server takes without them.
  const LaunchMemory base{.weights=2*gib,.total=20*gib}, image_only{.weights=3*gib,.total=21*gib};
  const LaunchMemory chosen{.weights=4*gib,.total=23*gib,.margin=gib,.fits=true};
  const auto split=launch_split(chosen,image_only,base);
  test_require(split.weights==2*gib && split.drafting==int64_t(2*gib) && split.image==int64_t(gib) &&
               split.total==23*gib && split.margin==gib && split.fits,"split");
  auto extras=settings();
  extras.step(LaunchKey::mmproj,1);
  const auto both=launch_frame({extras},split,"",0);
  test_require(both.contains("drafting                        2.0 GiB") &&
               both.contains("image input                     1.0 GiB"),"both rows");
  extras.load("mmproj=off\ndraft=off\n");
  const auto neither=launch_frame({extras},base,"",0);
  test_require(neither.contains("drafting                        0.0 GiB") && neither.contains("image input                     0.0 GiB"),"off takes nothing");
  test_require(launch_frame(menu,{},"no model",0).contains("no estimate: no model"),"estimate failure");

}
}

int main() {
  defaults_and_command();
  prompt_cache_values();
  images_and_drafting_exclude_each_other();
  saved_settings();
  experts_in_ram();
  drafted_tokens();
  keys_and_movement();
  qwen_image();
  estimate_and_frame();
  return 0;
}
