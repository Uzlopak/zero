#pragma once
// One-shot and interactive generation over a model that holds one sequence. The
// model gives position(), reset(), prefill(), forward(), selected() and
// set_sampling(), and optionally speculate().
#include "cli/model_chat.hpp"
#include "cli/schema.hpp"
#include "cli/trace_report.hpp"
#include "core/dispatch_trace.hpp"
#include "core/penalties.hpp"
#include "core/terminal.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <chrono>
#include <concepts>
#include <functional>
#include <iostream>
#include <optional>
#include <span>

namespace zero {
// Encodes a user message with the generation prompt; `first` opens a conversation.
using ChatPrompt=std::function<Result<std::vector<uint32_t>>(const Tokenizer&, std::string_view user, bool first)>;

// llama.cpp's --prompt-cache FILE, --prompt-cache-ro (use the file, never write it) and --prompt-cache-all (save again
// after the answer, so the file holds the answer too: the next prompt must continue the conversation).
struct PromptCache {
  std::string_view file;
  bool read_only=false, all=false, disk=false;
};

struct ChatSessionOptions {
  std::string_view prompt;  // unused with chat
  bool chat=false, draft=false;
  uint32_t max_tokens=256;
  double temperature=0, top_p=0.9;
  uint64_t seed=0;
  PenaltyParams penalties{};
  PromptCache prompt_cache;  // for a model that can save its sequence state
  const char* drafter="mtp";  // names the drafted tokens in the chat footer
  bool trace_prefill=false, trace_decode=false;  // --trace: GPU time per kernel for each turn
  std::string graph_dir{};  // --trace-graph: where each traced phase's flowchart goes; empty: none
  CliConstraint constraint{};
  bool filters=false;
  std::string model_name{};  // heads the /context report
};

// Bytes of a trailing, still incomplete UTF-8 sequence.
size_t incomplete_utf8(std::string_view);
// Whether a model that took the first `position` of `held` holds a prefix of `input`.
bool holds_prefix(std::span<const uint32_t> held, size_t position, std::span<const uint32_t> input);
[[nodiscard]] Status write_stdout(std::string_view);

// The prompt cache (`cache` is a file name, empty for none), for a model that has save_state and load_state. A
// sequence not yet begun takes the file's tokens when they are a prefix of the input; the prompt is then
// processed but its last token, the state is saved there (that token's logits are not in the file), and the last
// token follows. A cache that cannot be written is reported and the run goes on.
template <class Model>
concept PromptCached = requires(Model& model, const std::string& path, std::span<const uint32_t> tokens) {
  { model.save_state(path) } -> std::same_as<Status>;
  { model.load_state(path,tokens) } -> std::same_as<Result<size_t>>;
};

// A model that keeps checkpoints of its state (runner/checkpoints.hpp): its recurrent state cannot step back.
template <class Model>
concept Checkpointed = requires(Model& model, std::span<const uint32_t> tokens) {
  { model.checkpoint(true) } -> std::same_as<Status>;
  { model.restore_checkpoint(tokens,size_t(0)) } -> std::same_as<Result<size_t>>;
};

template <class Model>
[[nodiscard]] Status restore_prompt(Model& model, const PromptCache& cache, std::span<const uint32_t> input,
                                    std::vector<uint32_t>& held, std::ostream& notes) {
  if (model.position()!=0) return {};
  size_t restored=0;
  if constexpr (PromptCached<Model>) {
    if (!cache.file.empty()) {
      ZERO_ASSIGN(loaded,model.load_state(std::string(cache.file),input));
      restored=loaded;
    }
  }
  if constexpr (Checkpointed<Model>) {
    if (cache.disk) {
      const auto beyond=model.position();
      ZERO_ASSIGN(longer,model.restore_checkpoint(input,beyond));
      if (longer && longer<=beyond) return failure("checkpoint does not extend the restored prefix",ErrorCode::internal);
      if (longer) restored=longer;
    }
  }
  if (!restored) return {};
  if (restored>=input.size()) return failure("cached state must be a proper prompt prefix",ErrorCode::internal);
  held.assign(input.begin(),input.begin()+std::ptrdiff_t(restored));
  notes<<"prompt cache: "<<restored<<" of "<<input.size()<<" prompt tokens restored\n";
  return {};
}

// `keep`: a checkpoint before the prompt's last token, for a turn that may run past what the next one can use.
template <class Model>
[[nodiscard]] Status prefill_prompt(Model& model, const PromptCache& cache, std::span<const uint32_t> rest,
                                    std::ostream& notes, bool keep=false, bool penalized=false, bool constrained=false) {
  const auto select=[&](std::span<const uint32_t> ids)->Status {
    if constexpr (requires { model.constraint_selection(true); })
      if (constrained) model.constraint_selection(true);
    return model.prefill(ids);
  };
  // The saved prefix has its own DFlash2 exact tail, just as in prefill(ids).
  // With penalties, skip its unused selection so cache hits and cold runs use the same draw.
  const auto prefix=[&]() -> Status {
    const auto ids=rest.first(rest.size()-1);
    if constexpr (requires { model.prefill_only(ids,0); })
      if (penalized || constrained) return model.prefill_only(ids,0);
    return model.prefill(ids);
  };
  if constexpr (PromptCached<Model>) {
    if (!cache.file.empty() && !cache.read_only && rest.size()>=2) {
      ZERO_CHECK(prefix());
      if (const Status saved=model.save_state(std::string(cache.file));!saved)
        notes<<"prompt cache: not saved: "<<saved.error().message<<'\n';
      return select(rest.last(1));
    }
  }
  if constexpr (Checkpointed<Model>) {
    if ((keep || cache.disk) && rest.size()>=2) {
      ZERO_CHECK(prefix());
      ZERO_CHECK(model.checkpoint(true));
      return select(rest.last(1));
    }
  }
  // An exact DFlash2 tail can split a long prefill. Only the final row may advance the grammar.
  if constexpr (requires { model.prefill_only(rest,1); }) {
    if (constrained && rest.size()>=2) {
      ZERO_CHECK(model.prefill_only(rest.first(rest.size()-1),1));
      return select(rest.last(1));
    }
  }
  return select(rest);
}

// With --prompt-cache-all, after an answer: the sequence as it stands, answer included.
template <class Model>
[[nodiscard]] Status save_sequence(Model& model, const PromptCache& cache, std::ostream& notes) {
  if constexpr (PromptCached<Model>) {
    if (cache.file.empty() || cache.read_only || !cache.all || model.position()==0) return {};
    if (const Status saved=model.save_state(std::string(cache.file));!saved)
      notes<<"prompt cache: not saved: "<<saved.error().message<<'\n';
  }
  return {};
}

// model.speculate(), adding its verified drafts to the reply's counts.
template <class Model>
[[nodiscard]] Result<std::vector<uint32_t>> speculate_counted(Model& model, uint32_t pending, ChatTurnStats& stats) {
  if constexpr (requires { model.drafted(); model.accepted(); }) {
    const auto drafted=model.drafted(), accepted=model.accepted();
    ZERO_ASSIGN(tokens,model.speculate(pending));
    if (model.drafted()!=drafted) { ++stats.draft_rounds; stats.drafts_accepted+=model.accepted()-accepted; }
    return tokens;
  } else return model.speculate(pending);
}

inline std::optional<double> accepted_per_round(const ChatTurnStats& stats) {
  if (!stats.draft_rounds) return {};
  return double(stats.drafts_accepted)/double(stats.draft_rounds);
}

// Profiling for one traced phase of a turn: on from here, or off.
template <class Model>
void start_trace(Model& model, bool traced) {
  if constexpr (requires { model.enable_profile(true); model.clear_profile(); }) {
    model.clear_profile();
    model.enable_profile(traced);
  }
}
template <class Model>
void finish_trace(Model& model, bool traced, std::string_view phase, size_t tokens, double seconds, std::ostream& out,
                  std::optional<DispatchTrace>& graph, const std::string& directory) {
  if constexpr (requires { model.profile(); }) {
    if (traced) out<<trace_report(phase,model.profile(),tokens,seconds);
    if (graph) {
      if (const Status written=write_graph(directory,phase,graph->mermaid(phase,tokens,seconds));!written)
        out<<"trace: "<<written.error().message<<'\n';
      graph.reset();
    }
    start_trace(model,false);
  }
}

// The conversation's tokens; the model holds a prefix of them, or must restart.
template <class Model>
struct ChatSession {
  const Tokenizer& tokenizer;
  Model& model;
  const ChatSessionOptions& options;
  ChatPrompt prompt;
  uint32_t context;
  std::vector<uint32_t> history{};
  // The tokens the model was given or returned, in order: it took the first model.position() of them,
  // which can run past the history into a drafted end token.
  std::vector<uint32_t> held{};
  std::ostream* trace_out=&std::cerr;  // where --trace reports go

  [[nodiscard]] Result<ContextUsage> context_usage() const {
    ZERO_ASSIGN(marks,context_marks(tokenizer));
    auto usage=count_context(history,marks);
    usage.context=context;
    usage.model=options.model_name;
    return usage;
  }

  [[nodiscard]] Result<ChatTurnStats> turn(std::string_view user, const ChatStream& emit) {
    using clock=std::chrono::steady_clock;
    const auto seconds=[](clock::duration d) { return std::chrono::duration<double>(d).count(); };
    std::vector<uint32_t> input=history;
    const auto end=tokenizer.special_id("<|im_end|>");
    if (!end) return failure("tokenizer lacks <|im_end|>");
    if (!input.empty()) {
      input.push_back(uint32_t(*end));
      ZERO_ASSIGN(newline,tokenizer.encode("\n"));
      input.insert(input.end(),newline.begin(),newline.end());
    }
    ZERO_ASSIGN(message,prompt(tokenizer,user,history.empty()));
    input.insert(input.end(),message.begin(),message.end());
    if (input.size()>=context) return failure("the message does not fit the context");
    const auto limit=uint32_t(std::min<size_t>(options.max_tokens,context-input.size()));
    ZERO_CHECK(restore_prompt(model,options.prompt_cache,input,held,std::cerr));
    // A turn that drafted past its end left rows that cannot be rewound, unless they begin this input
    // (an accepted draft of the end token).
    if (!holds_prefix(held,model.position(),input)) {
      size_t resumed=0;
      if constexpr (Checkpointed<Model>) {
        ZERO_ASSIGN(restored,model.restore_checkpoint(input,size_t(0)));
        if (restored && restored>=input.size()) return failure("invalid checkpoint prefix",ErrorCode::internal);
        resumed=restored;
      }
      if (!resumed) model.reset();
    }
    held=input;
    const bool constrained=options.constraint.program || options.filters;
    if (constrained) {
      if constexpr (requires { model.set_grammar(options.constraint.program.get(),&tokenizer);
                               model.constraint_selection(true); model.prefill_only(std::span<const uint32_t>{},1); }) {
        ZERO_CHECK(model.set_grammar(options.constraint.program.get(),&tokenizer));
      } else return failure("this model cannot constrain generation",ErrorCode::unsupported);
    }
    struct Selection {
      Model& model;
      bool enabled;
      ~Selection() {
        if constexpr (requires { model.constraint_selection(false); })
          if (enabled) model.constraint_selection(false);
      }
    } selection{model,constrained};
    ChatTurnStats stats;
    stats.prefill_tokens=input.size()-model.position();
    std::optional<DispatchTrace> graph;
    if (options.trace_prefill && !options.graph_dir.empty()) graph.emplace();
    start_trace(model,options.trace_prefill);
    const auto started=clock::now();
    ZERO_CHECK(prefill_prompt(model,options.prompt_cache,std::span<const uint32_t>(input).subspan(model.position()),std::cerr,
                              options.draft,options.penalties.enabled(),constrained));
    const auto prompted=clock::now();
    finish_trace(model,options.trace_prefill,"prefill",stats.prefill_tokens,seconds(prompted-started),*trace_out,graph,options.graph_dir);
    if (options.trace_decode && !options.graph_dir.empty()) graph.emplace();
    start_trace(model,options.trace_decode);
    std::vector<int32_t> answer;
    size_t printed=0;
    ZERO_ASSIGN(first,model.selected());
    std::vector<uint32_t> next{uint32_t(first)};
    stats.finish=ChatFinish::limit;
    for (bool ended=false;!ended && answer.size()<limit;) {
      held.insert(held.end(),next.begin(),next.end());
      for (const uint32_t token:next) {
        if (int32_t(token)==*end || int32_t(token)==tokenizer.eos_id()) {
          ended=true; stats.finish=ChatFinish::stop; break;
        }
        answer.push_back(int32_t(token));
        if (!options.constraint.program) {
          ZERO_ASSIGN(decoded,tokenizer.decode(answer));
          const size_t complete=decoded.size()-incomplete_utf8(decoded);
          if (complete>printed) {
            ZERO_CHECK(emit(std::string_view(decoded).substr(printed,complete-printed)));
            printed=complete;
          }
        }
        if (answer.size()==limit) break;
      }
      if (ended || answer.size()==limit) break;
      if constexpr (requires { model.speculate(0u); }) if (options.draft) {
        ZERO_ASSIGN(tokens,speculate_counted(model,next.back(),stats));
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
    stats.decode_seconds=seconds(clock::now()-prompted);
    finish_trace(model,options.trace_decode,"decode",stats.decode_tokens,stats.decode_seconds,*trace_out,graph,options.graph_dir);
    if (options.constraint.program) {
      ZERO_ASSIGN(decoded,tokenizer.decode(answer));
      ZERO_CHECK(options.constraint.finish(decoded,stats.finish==ChatFinish::stop));
      ZERO_CHECK(emit(decoded));
    }
    history=std::move(input);
    history.insert(history.end(),answer.begin(),answer.end());
    ZERO_CHECK(save_sequence(model,options.prompt_cache,std::cerr));
    return stats;
  }
};

template <class Model>
[[nodiscard]] Status converse(const ChatSessionOptions& options, const Tokenizer& tokenizer, Model& model,
                              ChatPrompt prompt, uint32_t context) {
  ZERO_CHECK(model.set_sampling(options.temperature,options.top_p,options.seed,options.penalties));
  ChatSession<Model> session{tokenizer,model,options,prompt,context};
  if (!options.chat) {
    ZERO_ASSIGN(stats,session.turn(options.prompt,write_stdout));
    ZERO_CHECK(write_stdout("\n"));
    std::cerr<<"prompt "<<stats.prefill_tokens<<" tokens "<<stats.prefill_seconds<<" s; generated "<<stats.generated
        <<" tokens, "<<(stats.decode_seconds>0?double(stats.decode_tokens)/stats.decode_seconds:0.0)<<" tok/s";
    if constexpr (requires { model.accepted(); }) if (options.draft)
      std::cerr<<"; accepted "<<model.accepted()<<"/"<<model.drafted()<<" drafts";
    std::cerr<<'\n';
    return {};
  }
  return run_chat_loop(std::cin,std::cout,std::cerr,{is_terminal(stdin),is_terminal(stderr)},{
      [&](std::string_view user,const ChatStream& stream)->Result<ChatReply> {
        ZERO_ASSIGN(stats,session.turn(user,stream));
        return ChatReply{stats,uint32_t(session.history.size()),context,accepted_per_round(stats),options.drafter};
      },
      [&]()->Status {
        session.history.clear();
        model.reset();
        return {};
      },
      [&]() { return session.context_usage(); }});
}
}
