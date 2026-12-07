#include "cli.hpp"

#include <algorithm>
#include <string_view>

namespace zero {
namespace {
struct Alias { std::string_view llama, ours; };
constexpr Alias aliases[]{{"-m","--model"},{"-p","--prompt"},{"-n","--predict"},{"--n-predict","--predict"},
    {"-c","--ctx-size"},{"-s","--seed"},{"-f","--file"},{"-sys","--system-prompt"},{"-cnv","--conversation"}};
// Options followed by a value. A new one must be listed here.
constexpr std::string_view valued[]{
    "--model","--prompt","--predict","--ctx-size","--seed","--system-prompt","--chat-request","--jinja-dir","--temp",
    "--top-p","--ple","--backend","--host","--port","--api-key","--alias","--draft-tokens","--mtp","--mtp-drafts",
    "--mtp-verify-width","--prefill-batch","--file","--steps","--rounds","--layer","--batch",
    "--grid-workgroups","--dump-mermaid","--mermaid-profile","--mermaid-samples","--mermaid-warmup",
    "--mermaid-hot-blocks","--mermaid-fusion-grf-limit","--mermaid-hot-pct","--mermaid-warm-pct",
    "--mermaid-block-hot-pct","--mermaid-block-warm-pct","--spec-draft-n-max","--spec-draft-n-min",
    "--spec-draft-p-min"};
}
std::vector<std::string> cli_llama_aliases(std::span<const char* const> arguments) {
  std::vector<std::string> out(arguments.begin(),arguments.end());
  for (size_t i=1;i<out.size();++i) {
    const auto found=std::ranges::find(aliases,std::string_view(out[i]),&Alias::llama);
    if (found!=std::end(aliases)) out[i]=found->ours;
    if (std::ranges::contains(valued,std::string_view(out[i]))) ++i;
  }
  return out;
}
CliArguments::CliArguments(int argc, const char* const* argv)
    : strings_(cli_llama_aliases(std::span<const char* const>(argv,size_t(argc)))) {
  for (auto& argument:strings_) pointers_.push_back(argument.data());
  pointers_.push_back(nullptr);
}
}
