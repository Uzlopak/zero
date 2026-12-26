#include "cli/launch.hpp"
#include "cli/fit.hpp"
#include "cli/launch_menu.hpp"
#include "cli/options.hpp"
#include "cli/preset.hpp"
#include "core/memory.hpp"
#include "core/terminal.hpp"
#include "format/gguf.hpp"
#include "qwen-vl/tower.hpp"
#include "serve/cli.hpp"

#include <algorithm>
#include <csignal>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>

namespace zero {
namespace {
namespace fs=std::filesystem;
volatile std::sig_atomic_t interrupted=0;
void interrupt(int) { interrupted=1; }

std::string env(const char* name,std::string fallback={}) {
  const char* value=std::getenv(name);
  return value && *value?std::string(value):std::move(fallback);
}

std::vector<std::string> engram_tables(const std::string& folder) {
  std::vector<std::string> tables;
  std::error_code error;
  for (fs::directory_iterator at(folder,error),end;!error && at!=end;at.increment(error))
    if (at->path().extension()==".gguf_file") tables.push_back(at->path().filename().string());
  std::ranges::sort(tables);
  return tables;
}

// What the settings need, from the sizes `--fit` uses. Reading the model's headers is kept until a setting changes.
class Estimate {
 public:
  explicit Estimate(const LaunchPaths& paths):paths_(paths) {}
  [[nodiscard]] Result<LaunchMemory> operator()(const LaunchSettings& settings,uint64_t available) {
    ZERO_ASSIGN(chosen,measure(settings,available,0));
    auto without_draft=settings, plain=settings;
    without_draft.load("draft=off");
    plain.load("mmproj=off\ndraft=off");
    ZERO_ASSIGN(image_only,measure(without_draft,available,1));
    ZERO_ASSIGN(base,measure(plain,available,2));
    return launch_split(chosen,image_only,base);
  }

 private:
  struct Sizes {
    std::string key;
    Result<FitSizes> fit{};
    uint64_t projector=0;  // image input, which the fit sizes leave out
  };
  [[nodiscard]] Result<LaunchMemory> measure(const LaunchSettings& settings,uint64_t available,size_t variant) {
    auto& cached=sizes_[variant];
    const auto key=settings.save();
    if (key!=cached.key) {
      cached.fit=compute(settings);
      cached.projector=0;
      if (settings.value(LaunchKey::mmproj)=="on") {
        ZERO_ASSIGN(bytes,projector_bytes());
        cached.projector=bytes;
      }
      cached.key=key;
    }
    if (!cached.fit) return std::unexpected(cached.fit.error());
    const auto experts=settings.value(LaunchKey::experts);
    uint32_t slots=0;
    if (experts!="all") { ZERO_ASSIGN(n,parse_number<uint32_t>(experts,"experts")); slots=n; }
    ZERO_ASSIGN(parallel,parse_number<uint32_t>(settings.value(LaunchKey::parallel),"parallel"));
    // Unlimited memory gives the plan of exactly this placement, with what it requires.
    const uint64_t reserve=uint64_t(CliOptions{}.fit_target_mib)<<20;
    ZERO_ASSIGN(plan,fit_memory(*cached.fit,{.available=UINT64_MAX,.reserve=reserve,.parallel=parallel,.slots=slots}));
    plan.peak+=cached.projector;
    plan.required+=cached.projector;
    return launch_memory(*cached.fit,plan,available,reserve);
  }
  // The projector's tensors and the vision tower's buffers for the largest grid.
  [[nodiscard]] Result<uint64_t> projector_bytes() const {
    ZERO_ASSIGN(file,GgufFile::open(paths_.model_dir+"/mmproj-F16.gguf"));
    ZERO_ASSIGN(tower,vl::plan_tower({32,32}));
    uint64_t bytes=tower.total_bytes;
    for (const auto& tensor:file.tensors()) {
      // A tensor of unknown type has no size here: the estimate would leave it out.
      if (tensor.type==GgufType::Unknown)
        return failure("unsupported tensor type in the image projector: "+tensor.name,ErrorCode::unsupported);
      bytes+=tensor.byte_size;
    }
    return bytes;
  }
  [[nodiscard]] Result<FitSizes> compute(const LaunchSettings& settings) {
    auto args=settings.model_arguments(paths_);
    args.insert(args.begin(),"zero");
    std::vector<const char*> argv;
    for (const auto& arg:args) argv.push_back(arg.c_str());
    ZERO_ASSIGN(options,parse_cli(int(argv.size()),argv.data()));
    ZERO_ASSIGN(context,parse_number<uint32_t>(settings.value(LaunchKey::context),"context"));
    ZERO_ASSIGN(parallel,parse_number<uint32_t>(settings.value(LaunchKey::parallel),"parallel"));
    options.context=context;
    return estimate_fit(options,parallel);
  }
  const LaunchPaths& paths_;
  std::array<Sizes,3> sizes_;
};

LaunchAction show(LaunchMenu& menu,Estimate& estimate) {
  KeyInput keys;
  if (!keys.active()) return LaunchAction::leave;
  interrupted=0;
  const auto on_int=std::signal(SIGINT,interrupt), on_term=std::signal(SIGTERM,interrupt);
  std::cout<<"\x1b[?1049h\x1b[?25l\x1b[H\x1b[J";
  auto action=LaunchAction::stay;
  while (action==LaunchAction::stay && !interrupted) {
    const auto available=available_memory().value_or(0);
    // The image server checks memory itself, stage by stage.
    const auto memory=menu.settings.image()?Result<LaunchMemory>(LaunchMemory{}):estimate(menu.settings,available);
    // Written over the last frame, clearing only what is left of each line, so that it does not flicker.
    std::string frame="\x1b[H";
    for (const char c:launch_frame(menu,memory?*memory:LaunchMemory{},memory?"":memory.error().message,available))
      frame+=c=='\n'?std::string("\x1b[K\n"):std::string(1,c);
    std::cout<<frame<<"\x1b[J"<<std::flush;
    // Without a key for half a second, draw again so the free memory stays current.
    for (const auto input:launch_inputs(keys.read(500)))
      if (action==LaunchAction::stay) action=menu.press(input);
  }
  std::cout<<"\x1b[?25h\x1b[?1049l"<<std::flush;
  std::signal(SIGINT,on_int);
  std::signal(SIGTERM,on_term);
  return interrupted?LaunchAction::leave:action;
}
}

Result<int> run_launch(std::span<const char* const> args,const char* executable) {
  const auto home=env("HOME");
  if (home.empty()) return failure("HOME is not set");
  LaunchPaths paths{home+"/models/Qwen4-35B-A3B-GGUF",home+"/models/Qwen4-35B-A3B-DFlash2",
                    env("XDG_CACHE_HOME",home+"/.cache")+"/zero",
                    home+"/models/Qwen-Image-2.1"};
  for (size_t i=0;i<args.size();++i) {
    const std::string_view flag=args[i];
    if (flag!="--model-dir" && flag!="--dflash2-dir") return failure("unknown option of the menu: "+std::string(flag));
    if (++i==args.size()) return failure(std::string(flag)+" needs a directory");
    (flag=="--model-dir"?paths.model_dir:paths.dflash2_dir)=args[i];
  }
  ZERO_ASSIGN(settings,LaunchSettings::create(engram_tables(paths.model_dir+"/engram")));
  const fs::path saved=env("XDG_CONFIG_HOME",home+"/.config")+"/zero/run.conf";
  if (std::ifstream in{saved}) settings.load(std::string(std::istreambuf_iterator<char>(in),{}));
  // ZERO_CONTEXT overrides the saved context for this run.
  if (const auto context=env("ZERO_CONTEXT");!context.empty()) settings.load("context="+context);
  LaunchMenu menu{std::move(settings)};
  Estimate estimate(paths);
  if (show(menu,estimate)==LaunchAction::leave) return 0;
  std::error_code failed;
  fs::create_directories(saved.parent_path(),failed);
  std::ofstream out(saved,std::ios::trunc);
  out<<menu.settings.save()<<std::flush;
  if (!out) std::cerr<<"zero: the settings could not be saved to "<<saved.string()<<'\n';
  std::vector<std::string> command{executable,"serve"};
  const auto chosen=menu.settings.arguments(paths);
  command.insert(command.end(),chosen.begin(),chosen.end());
  if (!menu.settings.image() && menu.settings.value(LaunchKey::cache)=="disk") {
    std::error_code error;
    fs::create_directories(paths.store,error);
    if (error) return failure("cannot create "+paths.store+": "+error.message(),ErrorCode::io);
  }
  std::string line;
  for (size_t i=0;i<command.size();++i)
    line+=(i?" ":"")+(i && command[i-1]=="--api-key"?std::string("\"${ZERO_API_KEY}\""):shell_quote(command[i]));
  std::cout<<line<<std::endl;
  std::vector<const char*> argv;
  for (const auto& arg:command) argv.push_back(arg.c_str());
  ZERO_ASSIGN(expanded,expand_preset(argv));
  std::vector<char*> serve;
  for (auto& arg:expanded) serve.push_back(arg.data());
  serve.push_back(nullptr);
  return run_serve_cli(int(serve.size())-2,serve.data()+1,serve[0]);
}
}
