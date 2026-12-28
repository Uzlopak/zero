#include "cli/cli.hpp"
#include "cli/expert_options.hpp"
#include "cli/penalty_help.hpp"
#include "core/penalties.hpp"
#include "core/advanced.hpp"

#include <algorithm>
#include <string_view>

namespace zero {
namespace {
struct Alias { std::string_view llama, ours; };
constexpr Alias aliases[]{{"-m","--model"},{"-p","--prompt"},{"-n","--predict"},{"--n-predict","--predict"},
    {"-c","--ctx-size"},{"-s","--seed"},{"-cnv","--conversation"},
    {"-ctk","--cache-type-k"},{"-ctv","--cache-type-v"},{"-md","--model-draft"},
    {"-cram","--cache-ram"},{"-ctxcp","--ctx-checkpoints"},{"-np","--parallel"}};
// Options followed by a value. A new one must be listed here.
constexpr std::string_view valued[]{
    "--model","--prompt","--predict","--ctx-size","--seed","--temp","--top-p","--ple","--mmproj","--asr-model","--image","--host",
    "--port","--api-key","--api-key-file","--slot-save-path","--fit-target","--reasoning-budget","--top-k","--min-p","--mcp-origin","--alias","--spec-draft-n-max","--cache-type-k","--cache-type-v","--prompt-cache",
    "--model-draft","--spec-ngram-size-n","--spec-type","--trace","--trace-graph","--cache-disk","--cache-disk-max-size","--cache-disk-max-age","--cache-disk-min-tokens","--start-cache-dir","--start-cache-max-size","--start-cache-max-age","--json-schema-file","--grammar-file","--grammar-depth","--cache-ram","--ctx-checkpoints","--parallel","--draft-budget"};
}
std::vector<std::string> cli_llama_aliases(std::span<const char* const> arguments) {
  std::vector<std::string> out(arguments.begin(),arguments.end());
  for (size_t i=1;i<out.size();++i) {
    const auto found=std::ranges::find(aliases,std::string_view(out[i]),&Alias::llama);
    if (found!=std::end(aliases)) out[i]=found->ours;
    if (is_advanced_flag(out[i]) || is_expert_cache_flag(out[i]) || is_penalty_flag(out[i]) || std::ranges::contains(valued,std::string_view(out[i]))) ++i;
  }
  return out;
}
std::string_view cli_help() {
  static const std::string help=std::string(
         "usage: zero                                       menu for the server's settings, then serve\n"
         "         [--model-dir DIR] [--dflash2-dir DIR]     where the menu looks for the models\n"
         "       zero -m FILE [-p TEXT | -cnv] [options]   answer one prompt, or chat (the default without -p)\n"
         "       zero asr --model DIR --audio FILE       transcribe 16 kHz PCM16 WAV audio\n"
         "       zero serve -m FILE [options]              OpenAI-compatible server\n"
         "       zero image --diffusion-model FILE ...     text to image with Qwen-Image 2.1 (zero image --help)\n"
         "       zero bench -m FILE [options]              prompt and generation speed, as llama-bench\n"
         "       zero bench --generate --help              compare speculative generation modes\n"
         "       zero --inspect-model -m FILE             inspect a GGUF without loading weights\n"
         "       zero download --repo OWNER/REPO --file PATH --output FILE [--revision REF]\n"
         "       zero split-experts -m FILE [--verify]     pack or verify routed experts beside the GGUF\n"
         "       zero connect [opencode] [options]         setup for an app connected to a running server\n"
         "\n"
         "options of zero -m FILE (Qwen4):\n"
         "        --preset FILE NAME  read defaults from the named INI section (also serve and bench)\n"
         "        --fit              fit expert placement to available memory\n"
         "        --fit-target MIB   fit with this much free memory reserved (default 2048)\n"
         "        --fit-dry-run      report memory needs and exit before loading weights\n"
         "  -m,   --model FILE      the GGUF model; for a split model, its first file\n"
         "        --ple FILE        required: Q8_0 or BF16 engram table\n"
         "        --mmproj FILE     native Qwen4 vision projector GGUF\n"
         "        --image FILE      attach a still image to the first user turn (repeatable)\n"
         "        --expert-cache-max-slots N       cache up to N experts per layer (auto-detect MODEL.experts/, default 0 keeps all resident)\n"
         "        --expert-cache-unpacked-path DIR  reuse packed experts or create them in a new or empty directory\n"
         "        --expert-cache-idle-timeout SEC  evict cached experts after SEC seconds of inactivity (default 0, which never does)\n"
         "        --expert-cache-idle-core N  keep the N most used experts per layer at the idle timeout (default 0)\n"
         "        --expert-cache-core-idle-timeout SEC  release the idle core after SEC seconds (default 3600)\n"
         "        --expert-cache-memory-reserve-mib N  target available memory in MiB (default 2048, 0 disables pressure eviction)\n"
         "        --expert-cache-read-threads N  disk reader threads (1 to 768, default 16)\n"
         "  -p,   --prompt TEXT     answer TEXT and exit\n"
         "  -cnv, --conversation    chat in the terminal (the default without -p); /context shows what fills it,\n"
         "                          /reset clears it, /exit ends it\n"
         "  -n,   --predict N       at most N tokens per answer (default 256)\n"
         "  -c,   --ctx-size N      chat context in tokens (default 8192; every prompt)\n"
         "        --temp T          temperature (default 0 with -p, 0.7 in chat)\n"
         "        --top-k K         keep the K highest logits (default 0, disabled)\n"
         "        --min-p P         relative probability cutoff in [0,1] (default 0)\n"
         "        --typical P --xtc-probability P --xtc-threshold P --samplers LIST\n"
         "        --dry-multiplier N --dry-base N --dry-allowed-length N --dry-penalty-last-n N --dry-sequence-breaker STR\n"
         "        --top-p P         nucleus sampling (default 0.9)\n")+penalty_help+
         "  -s,   --seed N          sampling seed (default 0)\n"
         "        --trace LIST      report on stderr: startup (loading), vision, prefill and decode (GPU time per kernel);\n"
         "                          a comma-separated list. zero serve takes startup\n"
         "        --trace-graph DIR also write each traced phase as a Mermaid flowchart, DIR/PHASE.mmd (the last turn's);\n"
         "                          view them with scripts/mermaid_viewer.html\n"
         "  -ctk, --cache-type-k T  the KV cache type, f32 (default) or nvfp4 (vLLM's QAT NVFP4, 7x smaller);\n"
         "  -ctv, --cache-type-v T  keys and values share one cache, so give both the same type\n"
         "        --prompt-cache FILE keep the state and its checkpoints in FILE; a later prompt that starts with the\n"
         "                          same tokens restores the longest and processes only the rest\n"
         "        --prompt-cache-ro   use the cache file but never write it\n"
         "        --prompt-cache-all  save again after the answer (the next prompt must continue the conversation)\n"
         "  --cache-disk DIR        persist evicted checkpoints (--cache-disk-max-size MiB, default 8192)\n"
         "  --cache-disk-max-age N  delete those unused for N days (default 30; 0: keep)\n"
         "  --cache-disk-min-tokens N  do not write conversations shorter than this (default 1000)\n"
         "  --grammar-file FILE     constrain output to a GBNF grammar\n"
         "  --grammar-depth N       optionally bound byte grammars to N active rules (1 to 64)\n"
         "  --json-schema-file FILE constrain generated JSON to a schema\n"
         "  -cram, --cache-ram N    host memory for state checkpoints, MiB (default 2048; 0: none)\n"
         "  -ctxcp, --ctx-checkpoints N  the most checkpoints kept (default 32)\n"
         "        --draft           speculative decoding, at most --spec-draft-n-max N drafts per step (default 3).\n"
         "                          The MTP block chains up to N drafts, 1 to 3, and stops at drafts unlikely to be kept\n"
         "  -md,  --model-draft DIR a DFlash 2 checkpoint (incoai/Qwen4-35B-A3B-DFlash2) drafts instead, up to N tokens\n"
         "                          per step (--spec-draft-n-max, 1 to 7); not with --draft\n"
         "        --spec-type LIST  stacked speculation (llama.cpp): ngram-mod first, then one of draft-dflash2 (needs -md)\n"
         "                          or draft-mtp; ngram-mod alone also works\n"
         "        --spec-ngram-size-n N ngram-mod's match length (default 6): when the last N tokens occurred before, draft the tokens that followed\n"
         "                          (no drafter pass); 0 or absent: off\n"
         "\n"
         "example:\n"
         "  zero -m Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf --ple Qwen4-35B-A3B-engram-Q8_0.gguf_file\n";
  return help;
}
CliArguments::CliArguments(int argc, const char* const* argv)
    : strings_(cli_llama_aliases(std::span<const char* const>(argv,size_t(argc)))) {
  for (auto& argument:strings_) pointers_.push_back(argument.data());
  pointers_.push_back(nullptr);
}
}
