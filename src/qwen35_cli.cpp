// One-shot and interactive generation in the Qwen3.5 ChatML layout (thinking
// off). Tokens are selected, drafted and accepted on the GPU.
#include "qwen35_cli.hpp"
#include "model_chat.hpp"
#include "qwen35_cli_options.hpp"
#include "qwen35_prompt.hpp"
#include "qwen35_ze.hpp"
#include "terminal.hpp"

#include <algorithm>
#include <chrono>
#include <filesystem>
#include <iostream>

namespace zero {
namespace {
// Bytes of a trailing, still incomplete UTF-8 sequence.
size_t incomplete(std::string_view s) {
  for (size_t back=1;back<=std::min<size_t>(3,s.size());++back) {
    const auto byte=static_cast<unsigned char>(s[s.size()-back]);
    if ((byte&0xc0)==0x80) continue;
    const size_t width=byte>=0xf0?4:byte>=0xe0?3:byte>=0xc0?2:1;
    return width>back?back:0;
  }
  return 0;
}
double seconds(std::chrono::steady_clock::duration d) { return std::chrono::duration<double>(d).count(); }

// The conversation's tokens; the runner holds a prefix of them, or must restart.
template <class Model>
struct Session {
  const Tokenizer& tokenizer;
  Model& model;
  const Qwen35CliOptions& options;
  uint32_t context;
  std::vector<uint32_t> history{};

  Result<ChatTurnStats> turn(std::string_view user, const ChatStream& emit) {
    std::vector<uint32_t> input=history;
    const auto end=tokenizer.special_id("<|im_end|>");
    if (!end) return failure("tokenizer lacks <|im_end|>");
    if (!input.empty()) {
      input.push_back(uint32_t(*end));
      ZERO_ASSIGN(newline,tokenizer.encode("\n"));
      input.insert(input.end(),newline.begin(),newline.end());
    }
    ZERO_ASSIGN(message,qwen35_prompt(tokenizer,user));
    input.insert(input.end(),message.begin(),message.end());
    if (input.size()>=context) return failure("the message does not fit the context");
    const auto limit=uint32_t(std::min<size_t>(options.max_tokens,context-input.size()));
    // A turn that drafted past its end left rows that cannot be rewound.
    if (model.position()>history.size()) model.reset();
    ChatTurnStats stats;
    stats.prefill_tokens=input.size()-model.position();
    const auto started=std::chrono::steady_clock::now();
    ZERO_CHECK(model.prefill(std::span<const uint32_t>(input).subspan(model.position())));
    const auto prompted=std::chrono::steady_clock::now();
    std::vector<int32_t> answer;
    size_t printed=0;
    ZERO_ASSIGN(first,model.selected());
    std::vector<uint32_t> next{uint32_t(first)};
    stats.finish=ChatFinish::limit;
    for (bool ended=false;!ended && answer.size()<limit;) {
      for (const uint32_t token:next) {
        if (int32_t(token)==*end || int32_t(token)==tokenizer.eos_id()) {
          ended=true; stats.finish=ChatFinish::stop; break;
        }
        answer.push_back(int32_t(token));
        ZERO_ASSIGN(decoded,tokenizer.decode(answer));
        const size_t complete=decoded.size()-incomplete(decoded);
        if (complete>printed) {
          ZERO_CHECK(emit(std::string_view(decoded).substr(printed,complete-printed)));
          printed=complete;
        }
        if (answer.size()==limit) break;
      }
      if (ended || answer.size()==limit) break;
      if constexpr (requires { model.speculate(0u); }) if (options.gpu.draft) {
        ZERO_ASSIGN(tokens,model.speculate(next.back()));
        next=std::move(tokens);
        continue;
      }
      {
        ZERO_CHECK(model.forward(next.back()));
        ZERO_ASSIGN(token,model.selected());
        next={uint32_t(token)};
      }
    }
    if (stats.finish==ChatFinish::limit && limit<options.max_tokens) stats.finish=ChatFinish::context;
    stats.generated=answer.size();
    stats.decode_tokens=answer.empty()?0:answer.size()-1;
    stats.prefill_seconds=seconds(prompted-started);
    stats.decode_seconds=seconds(std::chrono::steady_clock::now()-prompted);
    history=std::move(input);
    history.insert(history.end(),answer.begin(),answer.end());
    return stats;
  }
};

Status write(std::string_view text) {
  if (!(std::cout<<text<<std::flush)) return failure("cannot write output",ErrorCode::io);
  return {};
}

// Where the assembled Level Zero kernels live: next to the executable (build/ze), or ZERO_KERNELS.
std::string kernel_directory() {
  if (const char* env=std::getenv("ZERO_KERNELS")) return env;
  std::error_code error;
  const auto exe=std::filesystem::read_symlink("/proc/self/exe",error);
  return error?std::string("build/ze"):(exe.parent_path()/"ze").string();
}
bool use_level_zero(const Qwen35CliOptions& o) {
  if (o.backend!="auto") return o.backend=="level-zero";
  // Drafting and the exact (non-int8) prompt path exist only on Vulkan.
  return !o.gpu.draft && o.gpu.int8 && std::filesystem::exists(kernel_directory()+"/sample.bin");
}

template <class Model>
Status converse(const Qwen35CliOptions& options, const Tokenizer& tokenizer, Model& model, uint32_t context) {
  ZERO_CHECK(model.set_sampling(options.temperature,options.top_p,options.seed));
  Session<Model> session{tokenizer,model,options,context};
  if (!options.chat) {
    ZERO_ASSIGN(stats,session.turn(options.prompt,write));
    ZERO_CHECK(write("\n"));
    std::cerr<<"prompt "<<stats.prefill_tokens<<" tokens "<<stats.prefill_seconds<<" s; generated "<<stats.generated
        <<" tokens, "<<(stats.decode_seconds>0?double(stats.decode_tokens)/stats.decode_seconds:0.0)<<" tok/s";
    if constexpr (requires { model.accepted(); }) if (options.gpu.draft)
      std::cerr<<"; accepted "<<model.accepted()<<"/"<<model.drafted()<<" drafts";
    std::cerr<<'\n';
    return {};
  }
  return run_chat_loop(std::cin,std::cout,std::cerr,{is_terminal(stdin),is_terminal(stderr)},{
      [&](std::string_view user,const ChatStream& stream)->Result<ChatReply> {
        ZERO_ASSIGN(stats,session.turn(user,stream));
        return ChatReply{stats,uint32_t(session.history.size()),context,{},"mtp"};
      },
      [&]()->Status {
        session.history.clear();
        model.reset();
        return {};
      }});
}

Status generate(const Qwen35CliOptions& options) {
  ZERO_ASSIGN(file,GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  uint32_t context=options.context;
  if (!options.chat) {
    ZERO_ASSIGN(ids,qwen35_prompt(tokenizer,options.prompt));
    if (options.max_tokens>UINT32_MAX-1-ids.size()) return failure("token limit too large");
    context=uint32_t(ids.size())+options.max_tokens;
  }
  if (use_level_zero(options)) {
    ZERO_ASSIGN(model,Qwen35Ze::create(file,context,kernel_directory()));
    return converse(options,tokenizer,*model,context);
  }
  Qwen35Options gpu=options.gpu;
  gpu.select=true;  // tokens are selected on the GPU
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,context,gpu));
  return converse(options,tokenizer,*model,context);
}
}

bool is_qwen35_command(int argc, const char* const* argv) {
  for (int i=1;i+1<argc;++i) {
    if (std::string_view(argv[i])!="--gguf") continue;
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
