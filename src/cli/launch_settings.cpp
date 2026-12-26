#include "cli/launch_settings.hpp"

#include <algorithm>
#include <charconv>

namespace zero {
namespace {
constexpr std::array<std::string_view,launch_keys> names{
    "model","mmproj","think","draft","drafts","engram","context","parallel","kv","experts","cache","ramsize","disksize","port"};
}

Result<LaunchSettings> LaunchSettings::create(std::vector<std::string> tables) {
  if (tables.empty()) return failure("no engram table (*.gguf_file) found");
  LaunchSettings s;
  s.choices_={{{"qwen4","qwen-image","qwen4 + qwen-image"},{"on","off"},{"on","off"},{"off","mtp","dflash2","ngram","ngram+mtp","ngram+dflash2"},
               {"auto","1","2","3","4","5","6","7"},std::move(tables),
               {"8192","16384","32768","65536","131072","262144","524288","1048576"},{"1","2","3","4","5","6","7","8"},
               {"nvfp4","f32"},{"all","32","64","128","192"},{"none","ram","disk"},{"512","1024","2048","4096","8192"},
               {"4096","8192","16384","32768","65536"},{"8080","8081","8097"}}};
  for (const auto& [key,value]:{std::pair{LaunchKey::mmproj,"off"},{LaunchKey::think,"off"},{LaunchKey::draft,"mtp"},
                                {LaunchKey::context,"131072"},{LaunchKey::cache,"ram"},{LaunchKey::ramsize,"2048"},
                                {LaunchKey::disksize,"8192"}})
    if (!s.choose(key,value)) return failure("invalid launch default");
  return s;
}

bool LaunchSettings::choose(LaunchKey key,std::string_view value) {
  const auto& list=choices_[size_t(key)];
  const auto found=std::ranges::find(list,value);
  if (found==list.end()) return false;
  chosen_[size_t(key)]=size_t(found-list.begin());
  return true;
}

void LaunchSettings::reconcile(LaunchKey changed) {
  // "auto" and "1" to "3" lead the choices.
  if (mtp() && chosen_[size_t(LaunchKey::drafts)]>3) chosen_[size_t(LaunchKey::drafts)]=3;
  const auto draft=value(LaunchKey::draft);
  if (value(LaunchKey::mmproj)!="on" || draft=="off" || draft=="mtp") return;
  // Both values are among the choices.
  if (changed==LaunchKey::mmproj) {
    (void)choose(LaunchKey::draft,"mtp");
    reconcile(LaunchKey::draft);  // MTP's limit applies now
  }
  else (void)choose(LaunchKey::mmproj,"off");
}

void LaunchSettings::step(LaunchKey key,int direction) {
  size_t count=choices_[size_t(key)].size();
  if (key==LaunchKey::drafts && mtp()) count=4;
  auto& at=chosen_[size_t(key)];
  at=(at+count+(direction<0?count-1:1))%count;
  reconcile(key);
}

std::vector<LaunchKey> LaunchSettings::shown() const {
  if (image()) return {LaunchKey::model,LaunchKey::port};
  const bool disk=value(LaunchKey::cache)=="disk";
  std::vector<LaunchKey> keys;
  for (size_t i=0;i<launch_keys;++i) {
    const auto key=LaunchKey(i);
    if (key==(disk?LaunchKey::ramsize:LaunchKey::disksize)) continue;
    keys.push_back(key);
  }
  return keys;
}

void LaunchSettings::load(std::string_view text) {
  while (!text.empty()) {
    const auto end=std::min(text.find('\n'),text.size());
    const auto line=text.substr(0,end);
    text.remove_prefix(std::min(end+1,text.size()));
    const auto split=line.find('=');
    if (split==line.npos) continue;
    const auto found=std::ranges::find(names,line.substr(0,split));
    if (found==names.end()) continue;
    const auto key=LaunchKey(found-names.begin());
    auto value=line.substr(split+1);
    // Older files held the RAM cache's size in MiB.
    uint32_t mib=0;
    const auto [stop,error]=std::from_chars(value.data(),value.data()+value.size(),mib);
    if (key==LaunchKey::cache && !value.empty() && error==std::errc() && stop==value.data()+value.size()) {
      if (mib) (void)choose(LaunchKey::ramsize,value);  // a size no longer offered keeps the default
      value=mib?"ram":"none";
    }
    (void)choose(key,value);  // a value that is not offered keeps the default
  }
  reconcile(LaunchKey::draft);
}

std::string LaunchSettings::save() const {
  std::string text;
  for (size_t i=0;i<launch_keys;++i) text+=std::string(names[i])+"="+std::string(value(LaunchKey(i)))+"\n";
  return text;
}

std::vector<std::string> LaunchSettings::model_arguments(const LaunchPaths& paths) const {
  const auto at=[&](LaunchKey key){return std::string(value(key));};
  std::vector<std::string> args{"--model",paths.model_dir+"/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf",
                                "--ple",paths.model_dir+"/engram/"+at(LaunchKey::engram)};
  const auto add=[&](std::initializer_list<std::string> more){args.insert(args.end(),more);};
  if (value(LaunchKey::mmproj)=="on") add({"--mmproj",paths.model_dir+"/mmproj-F16.gguf"});
  const auto draft=value(LaunchKey::draft);
  if (draft=="mtp") add({"--draft"});
  if (draft=="ngram") add({"--spec-type","ngram-mod"});
  if (draft=="ngram+mtp") add({"--spec-type","ngram-mod,draft-mtp"});
  if (draft=="ngram+dflash2") add({"--spec-type","ngram-mod,draft-dflash2"});
  if (draft=="dflash2" || draft=="ngram+dflash2") add({"--model-draft",paths.dflash2_dir});
  if (value(LaunchKey::drafts)!="auto" && !disabled(LaunchKey::drafts)) add({"--spec-draft-n-max",at(LaunchKey::drafts)});
  if (value(LaunchKey::experts)!="all") add({"--expert-cache-max-slots",at(LaunchKey::experts)});
  const auto cache=value(LaunchKey::cache);
  if (cache=="none") add({"--cache-ram","0"});
  if (cache=="ram") add({"--cache-ram",at(LaunchKey::ramsize)});
  if (cache=="disk")
    add({"--cache-disk",paths.store+"/prompts","--cache-disk-max-size",at(LaunchKey::disksize),
         "--start-prompt-cache","--start-cache-dir",paths.store+"/starts"});
  add({"-ctk",at(LaunchKey::kv),"-ctv",at(LaunchKey::kv)});
  return args;
}

std::vector<std::string> LaunchSettings::arguments(const LaunchPaths& paths) const {
  std::vector<std::string> pictures{"--diffusion-model",paths.image_dir+"/Qwen-Image-2.1-Turbo-AD-Q4_K.gguf",
            "--diffusion-model",paths.image_dir+"/qwen-image-2.1-Q8_0.gguf",
            "--llm",paths.image_dir+"/Qwen-Image-2.1-Turbo-Uncensored-Q8_0.gguf",
            "--vae",paths.image_dir+"/qwen_image_2.1_vae_bf16.safetensors",
            "--image-mmproj",paths.image_dir+"/mmproj-Qwen3VL-8B-Instruct-F16.gguf"};
  if (image()) {
    pictures.insert(pictures.end(),{"--port",std::string(value(LaunchKey::port))});
    return pictures;
  }
  auto args=model_arguments(paths);
  if (both()) args.insert(args.end(),pictures.begin(),pictures.end());
  const auto kv=std::ranges::find(args,"-ctk");
  args.insert(kv,{"--parallel",std::string(value(LaunchKey::parallel))});
  if (value(LaunchKey::think)=="on") args.push_back("--think");
  args.insert(args.end(),{"-c",std::string(value(LaunchKey::context)),"--port",std::string(value(LaunchKey::port))});
  return args;
}
}
