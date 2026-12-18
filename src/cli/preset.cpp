#include "cli/preset.hpp"
#include "cli/cli.hpp"
#include "cli/expert_options.hpp"

#include <algorithm>
#include <fstream>
#include <set>

namespace zero {
namespace {
std::string_view trim(std::string_view s) {
  constexpr std::string_view space=" \t\r";
  const auto begin=s.find_first_not_of(space);
  return begin==s.npos ? std::string_view{} : s.substr(begin,s.find_last_not_of(space)-begin+1);
}
}
bool cli_toggle(std::string_view flag) {
  constexpr std::string_view flags[]{"--generate","--draft","--fit","--fit-dry-run","--conversation","--expert-activity",
      "--prompt-cache-ro","--prompt-cache-all","--fake","--think","--ignore-unsupported","--constrain-tools",
      "--verify","--help","-h","--inspect-model"};
  return std::ranges::contains(flags,flag);
}
namespace {
std::string canonical(const char* flag,bool bench) {
  if (bench) {
    constexpr std::pair<std::string_view,std::string_view> aliases[]{
        {"-p","--n-prompt"},{"-n","--n-gen"},{"-d","--n-depth"},{"-ub","--ubatch-size"},
        {"-b","--batch-size"},{"-r","--repetitions"},{"-o","--output"}};
    for (const auto& [key,value]:aliases) if (flag==key) return std::string(value);
  }
  const char* args[]{"zero",flag};
  return std::string(expert_cache_flag(cli_llama_aliases(args).back()));
}

using Flags=std::set<std::string>;
[[nodiscard]] Result<std::vector<std::string>> read_section(const char* file,std::string_view name,const Flags& overrides) {
  std::ifstream input(file);
  if (!input) return failure(std::string("cannot read preset file ")+file,ErrorCode::io);
  std::vector<std::string> options;
  Flags names,seen;
  bool active=false;
  std::string line;
  for (size_t number=1;std::getline(input,line);++number) {
    const auto text=trim(line);
    if (text.empty() || text.starts_with('#') || text.starts_with(';')) continue;
    const auto invalid=[&] { return failure(std::string(file)+" line "+std::to_string(number)+": invalid or duplicate preset entry"); };
    if (text.contains('\0')) return invalid();
    if (text.starts_with('[')) {
      if (!text.ends_with(']')) return invalid();
      const auto section=trim(text.substr(1,text.size()-2));
      if (section.empty() || !names.emplace(section).second) return invalid();
      active=section==name;
      seen.clear();
      continue;
    }
    const auto sep=text.find('=');
    if (names.empty() || sep==text.npos) return invalid();
    const auto key=trim(text.substr(0,sep)),value=trim(text.substr(sep+1));
    if (key.empty() || key.front()=='-' || key=="preset" || key.contains(' ') || value.empty()) return invalid();
    const std::string flag(expert_cache_flag("--"+std::string(key)));
    if (!seen.insert(flag).second) return invalid();
    const bool boolean=cli_toggle(flag);
    if (boolean && value!="true" && value!="false") return invalid();
    if (!active || overrides.contains(flag) || (boolean && value=="false")) continue;
    if (flag=="--generate") options.insert(options.begin(),flag);
    else options.emplace_back(flag);
    if (!boolean) options.emplace_back(value);
  }
  if (input.bad()) return failure("error reading preset",ErrorCode::io);
  if (!names.contains(std::string(name))) return failure("unknown preset "+std::string(name));
  return options;
}
}

Result<std::vector<std::string>> expand_preset(std::span<const char* const> argv) {
  const std::string_view mode=argv.size()>1 ? argv[1] : "";
  const bool bench=mode=="bench";
  const bool generate=bench && argv.size()>2 && std::string_view(argv[2])=="--generate";
  const size_t start=generate?3u:(mode=="serve" || bench || mode=="split-experts")?2u:std::min<size_t>(1,argv.size());
  size_t preset=argv.size();
  Flags overrides;
  if (generate) overrides.insert("--generate");
  for (size_t i=start;i<argv.size();++i) {
    const auto flag=canonical(argv[i],bench);
    if (flag=="--preset") {
      if (i+2>=argv.size() || preset!=argv.size()) return failure("expected one --preset FILE NAME");
      preset=i;
      i+=2;
    } else {
      overrides.insert(flag);
      if (!cli_toggle(flag)) ++i;
    }
  }
  if (preset==argv.size()) return std::vector<std::string>(argv.begin(),argv.end());
  ZERO_ASSIGN(settings,read_section(argv[preset+1],argv[preset+2],overrides));
  std::vector<std::string> args(argv.begin(),argv.first(start).end());
  args.insert(args.end(),settings.begin(),settings.end());
  for (size_t i=start;i<argv.size();++i) {
    if (i==preset) i+=2;
    else args.emplace_back(argv[i]);
  }
  return args;
}
}
