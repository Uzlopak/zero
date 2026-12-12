// Qwen4 ChatML with thinking off, on Level Zero.
#include "qwen4/cli/qwen4_cli.hpp"
#include "cli/chat_session.hpp"
#include "core/loading_progress.hpp"
#include "qwen4/cli/qwen4_cli_options.hpp"
#include "ze/ze_kernels.hpp"
#include "qwen4/ze/qwen4_ze.hpp"

namespace zero {
namespace {
// The model's template with reasoning effort "off": a system line says so, and
// the answer starts after an empty think block.
Result<std::vector<uint32_t>> prompt(const Tokenizer& tokenizer, std::string_view user, bool first) {
  std::vector<uint32_t> ids;
  const auto special=[&](std::string_view piece)->Status {
    const auto id=tokenizer.special_id(piece);
    if (!id) return failure("tokenizer lacks "+std::string(piece));
    ids.push_back(uint32_t(*id));
    return {};
  };
  const auto text=[&](std::string_view value)->Status {
    ZERO_ASSIGN(encoded,tokenizer.encode(value));
    ids.insert(ids.end(),encoded.begin(),encoded.end());
    return {};
  };
  if (first) {
    ZERO_CHECK(special("<|im_start|>"));
    ZERO_CHECK(text("system\nReasoning effort is set to off."));
    ZERO_CHECK(special("<|im_end|>"));
    ZERO_CHECK(text("\n"));
  }
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("user\n"+std::string(user)));
  ZERO_CHECK(special("<|im_end|>"));
  ZERO_CHECK(text("\n"));
  ZERO_CHECK(special("<|im_start|>"));
  ZERO_CHECK(text("assistant\n"));
  ZERO_CHECK(special("<think>"));
  ZERO_CHECK(special("</think>"));
  return ids;
}

Status generate(const Qwen4CliOptions& options) {
  const auto& o=options.common;
  ZERO_ASSIGN(file,GgufFile::open(o.gguf));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(options.engram,config));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  // Sparse attention keeps each token's cost bounded; the KV caches take -c positions.
  const uint32_t context=std::min(config.context,o.context);
  Qwen4ZeOptions gpu;
  gpu.positions=context;
  gpu.draft=options.draft;
  gpu.dflash2=options.drafter;
  gpu.drafts=options.drafts;
  gpu.ngram=options.ngram;
  gpu.nvfp4_kv=options.kv==KvCacheType::nvfp4;
  LoadingBar loading(std::cerr,is_terminal(stderr));
  ZERO_ASSIGN(model,Qwen4Ze::create(file,engram,ze_kernel_directory(),gpu));
  return converse({o.prompt,o.chat,options.draft||!options.drafter.empty()||options.ngram,o.max_tokens,o.temperature,o.top_p,o.seed,{options.prompt_cache,options.prompt_cache_ro,options.prompt_cache_all}},tokenizer,*model,prompt,
                  context);
}
}

bool is_qwen4_command(int argc, const char* const* argv) {
  for (int i=1;i+1<argc;++i) {
    if (std::string_view(argv[i])!="--model") continue;
    const auto file=GgufFile::open(argv[i+1]);
    if (!file) return false;
    const auto found=file->metadata().find("general.architecture");
    return found!=file->metadata().end() && found->second.text=="qwen4exp";
  }
  return false;
}

int run_qwen4_cli(int argc, char** argv) {
  const auto options=parse_qwen4_cli(argc,argv);
  const Status status=options?generate(*options):Status{std::unexpected(options.error())};
  if (status) return 0;
  std::cerr<<"zero: "<<status.error().message<<'\n';
  return 1;
}
}
