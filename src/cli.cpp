#include "cli.hpp"

#include <algorithm>
#include <string_view>

namespace zero {
namespace {
struct Alias { std::string_view llama, ours; };
constexpr Alias aliases[]{{"-m","--model"},{"-p","--prompt"},{"-n","--predict"},{"--n-predict","--predict"},
    {"-c","--ctx-size"},{"-s","--seed"},{"-f","--file"},{"-sys","--system-prompt"},{"-cnv","--conversation"},
    {"-ctk","--cache-type-k"},{"-ctv","--cache-type-v"},{"-md","--model-draft"}};
// Options followed by a value. A new one must be listed here.
constexpr std::string_view valued[]{
    "--model","--prompt","--predict","--ctx-size","--seed","--system-prompt","--chat-request","--jinja-dir","--temp",
    "--top-p","--ple","--backend","--host","--port","--api-key","--alias","--draft-tokens","--mtp","--mtp-drafts",
    "--mtp-verify-width","--prefill-batch","--file","--steps","--rounds","--layer","--batch",
    "--grid-workgroups","--dump-mermaid","--mermaid-profile","--mermaid-samples","--mermaid-warmup",
    "--mermaid-hot-blocks","--mermaid-fusion-grf-limit","--mermaid-hot-pct","--mermaid-warm-pct",
    "--mermaid-block-hot-pct","--mermaid-block-warm-pct","--spec-draft-n-max","--spec-draft-n-min",
    "--spec-draft-p-min","--cache-type-k","--cache-type-v","--prompt-cache","--model-draft","--spec-ngram-size-n","--spec-type"};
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
std::string_view cli_help() {
  return "usage: zero -m FILE [-p TEXT | -cnv] [options]   answer one prompt, or chat (the default without -p)\n"
         "       zero serve -m FILE [options]              OpenAI-compatible server (Qwen3.5, Inkling)\n"
         "       zero bench -m FILE [options]              prompt and generation speed, as llama-bench\n"
         "\n"
         "options of zero -m FILE (Qwen3.5 and Qwen4):\n"
         "  -m,   --model FILE      the GGUF model; for a split model, its first file\n"
         "        --ple FILE        Qwen4 only, required: the engram table (*-engram-Q8_0.gguf_file)\n"
         "  -p,   --prompt TEXT     answer TEXT and exit\n"
         "  -cnv, --conversation    chat in the terminal (the default without -p); /reset clears it, /exit ends it\n"
         "  -n,   --predict N       at most N tokens per answer (default 256)\n"
         "  -c,   --ctx-size N      chat context in tokens (default 8192; Qwen4: every prompt)\n"
         "        --temp T          temperature (default 0 with -p, 0.7 in chat)\n"
         "        --top-p P         nucleus sampling (default 0.9)\n"
         "  -s,   --seed N          sampling seed (default 0)\n"
         "  -ctk, --cache-type-k T  Qwen4: the KV cache type, f32 (default) or nvfp4 (vLLM's QAT NVFP4, 7x smaller);\n"
         "  -ctv, --cache-type-v T  keys and values share one cache, so give both the same type\n"
         "        --prompt-cache FILE Qwen4: keep the prompt's state in FILE; a later prompt that starts with the same\n"
         "                          tokens restores it and processes only the rest (not with --draft)\n"
         "        --prompt-cache-ro   use the cache file but never write it\n"
         "        --prompt-cache-all  save again after the answer (the next prompt must continue the conversation)\n"
         "        --backend B       Qwen3.5: auto, level-zero or vulkan (Qwen4 runs on Level Zero)\n"
         "        --exact           Qwen3.5: FP32 inputs to the prompt projections instead of int8\n"
         "        --draft           speculative decoding, at most --spec-draft-n-max N drafts per step (default 3).\n"
         "                          Qwen3.5: also --spec-draft-n-min N and --spec-draft-p-min P; Qwen4: its MTP\n"
         "                          block chains up to N drafts, 1 to 3, and stops at drafts unlikely to be kept\n"
         "  -md,  --model-draft DIR Qwen4: a DFlash 2 checkpoint (incoai/Qwen4-35B-A3B-DFlash2) drafts instead, up to N tokens\n"
         "                          per step (--spec-draft-n-max, 1 to 7); not with --draft\n"
         "        --spec-type LIST  Qwen4: stacked speculation (llama.cpp): ngram-mod first, then one of draft-dflash2 (needs -md)\n"
         "                          or draft-mtp; ngram-mod alone also works\n"
         "        --spec-ngram-size-n N Qwen4: ngram-mod's match length (default 6): when the last N tokens occurred before, draft the tokens that followed\n"
         "                          (no drafter pass); 0 or absent: off\n"
         "\n"
         "example:\n"
         "  zero -m Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf --ple Qwen4-35B-A3B-engram-Q8_0.gguf_file\n";
}
CliArguments::CliArguments(int argc, const char* const* argv)
    : strings_(cli_llama_aliases(std::span<const char* const>(argv,size_t(argc)))) {
  for (auto& argument:strings_) pointers_.push_back(argument.data());
  pointers_.push_back(nullptr);
}
}
