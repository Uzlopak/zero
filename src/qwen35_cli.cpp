// One-shot and interactive generation in the Qwen3.5 ChatML layout (thinking
// off). Tokens are selected, drafted and accepted on the GPU.
#include "qwen35_cli.hpp"
#include "chat_session.hpp"
#include "loading_progress.hpp"
#include "qwen35_cli_options.hpp"
#include "qwen35_prompt.hpp"
#include "qwen35_ze.hpp"

#include <algorithm>
#include <filesystem>
#include <iostream>

namespace zero {
namespace {
Result<std::vector<uint32_t>> message_prompt(const Tokenizer& tokenizer, std::string_view user, bool) {
  return qwen35_prompt(tokenizer,user);
}

Status generate(const Qwen35CliOptions& options) {
  const ChatSessionOptions session{options.prompt,options.chat,options.gpu.draft!=0,options.max_tokens,
      options.temperature,options.top_p,options.seed,{}};
  ZERO_ASSIGN(file,GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  uint32_t context=options.context;
  if (!options.chat) {
    ZERO_ASSIGN(ids,qwen35_prompt(tokenizer,options.prompt));
    if (options.max_tokens>UINT32_MAX-1-ids.size()) return failure("token limit too large");
    context=uint32_t(ids.size())+options.max_tokens;
  }
  LoadingBar loading(std::cerr,is_terminal(stderr));
  if (qwen35_use_level_zero(options.backend)) {
    ZERO_ASSIGN(model,Qwen35Ze::create(file,context,qwen35_ze_kernel_directory(),256,{options.gpu.draft,options.gpu.draft_min,options.gpu.draft_p_min},!options.gpu.int8));
    return converse(session,tokenizer,*model,message_prompt,context);
  }
  Qwen35Options gpu=options.gpu;
  gpu.select=true;  // tokens are selected on the GPU
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,context,gpu));
  return converse(session,tokenizer,*model,message_prompt,context);
}
}

bool is_qwen35_command(int argc, const char* const* argv) {
  for (int i=1;i+1<argc;++i) {
    if (std::string_view(argv[i])!="--model") continue;
    const auto file=GgufFile::open(argv[i+1]);
    if (!file) return false;
    const auto found=file->metadata().find("general.architecture");
    return found!=file->metadata().end() && std::string_view(found->second.text).starts_with("qwen35");
  }
  return false;
}

int run_qwen35_cli(int argc, char** argv) {
  const auto options=parse_qwen35_cli(argc,argv);
  const Status status=options?generate(*options):Status{std::unexpected(options.error())};
  if (status) return 0;
  std::cerr<<"zero: "<<status.error().message<<'\n';
  return 1;
}
}
