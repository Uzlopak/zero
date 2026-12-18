// ChatSession::turn over several turns: what the model is given, when it restarts, and what is emitted.
#include "cli/chat_session.hpp"
#include "core/test_support.hpp"
#include "core/dispatch_trace.hpp"
#include "text/tokenizer_fixture.hpp"

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <map>
#include <sstream>
#include <vector>

namespace {
using namespace zero;
using Tokens=std::vector<uint32_t>;

enum Id : uint32_t { kUnknown, kSpace, kNewline, kA, kB, kByteC3, kByteBC, kImEnd, kEos };

fixture::Fixture vocabulary() {
  fixture::Fixture f;
  f.text("model","llama");
  f.strings("tokens",{"<unk>","\xe2\x96\x81","\n","a","b","<0xC3>","<0xBC>","<|im_end|>","</s>"});
  f.numbers<int32_t>("token_type",fixture::kInt32,{2,1,1,1,1,6,6,3,3});
  f.numbers<float>("scores",fixture::kFloat32,{0,0,0,0,0,0,0,0,0});
  f.boolean("add_space_prefix",false);
  f.id("unknown_token_id",kUnknown);
  f.id("eos_token_id",kEos);
  return f;
}

// Holds the tokens it was given; `picks` are its choices, one after each prefill or forward.
struct Model {
  Tokens tokens, picks, drafted_step;
  std::vector<size_t> prefills;
  bool active=false,fail_grammar=false;
  size_t configurations=0,constrained_steps=0,unselected=0;
  Status set_grammar(const ByteGrammar*,const Tokenizer* tokenizer) {
    if (!tokenizer || fail_grammar) return failure("missing grammar support",ErrorCode::unsupported);
    ++configurations;
    return {};
  }
  void constraint_selection(bool on) { active=on; }
  Status prefill_only(std::span<const uint32_t> input,size_t) {
    if (active) return failure("constraint active before the final prompt token");
    tokens.insert(tokens.end(),input.begin(),input.end());
    unselected+=input.size();
    return {};
  }
  size_t at=0;
  int resets=0;
  size_t position() const { return tokens.size(); }
  void reset() { tokens.clear(); ++resets; }
  Status prefill(std::span<const uint32_t> input) {
    if (active) ++constrained_steps;
    prefills.push_back(input.size());
    time("chunk_kernel");
    tokens.insert(tokens.end(),input.begin(),input.end());
    return {};
  }
  Status forward(uint32_t token) {
    if (active) ++constrained_steps;
    tokens.push_back(token); ++at; time("step_kernel"); return {};
  }
  Result<int32_t> selected() const {
    if (at>=picks.size()) return failure("the model ran out of choices",ErrorCode::internal);
    return int32_t(picks[at]);
  }
  // One verified step: the pending token and all but the last of the returned ones enter the sequence.
  Result<Tokens> speculate(uint32_t pending) {
    if (active) ++constrained_steps;
    tokens.push_back(pending);
    tokens.insert(tokens.end(),drafted_step.begin(),drafted_step.end()-1);
    return drafted_step;
  }
  // GPU time, summed per dispatch while profiling is on.
  struct Cost { double ms=0; uint64_t weight_bytes=0; };
  std::map<std::string,Cost> costs;
  bool profiling=false;
  void enable_profile(bool on) { profiling=on; }
  const std::map<std::string,Cost>& profile() const { return costs; }
  void clear_profile() { costs.clear(); }
  void time(const char* name) {
    if (profiling) costs[name].ms+=2;
    // As ZeBatch does for a profiled submission.
    const std::array<DispatchInfo,1> one{{{name,"layer 0",true}}};
    const std::array<double,1> ms{2.0};
    const std::array<uint64_t,1> bytes{0};
    if (profiling && DispatchTrace::current()) DispatchTrace::current()->add(this,one,ms,bytes);
  }
  // The choices of the next turn.
  void choose(Tokens next) { picks=std::move(next); at=0; }
};

// The message alone, so that the expected token counts stay small.
Result<std::vector<uint32_t>> plain(const Tokenizer& tokenizer, std::string_view user, bool) {
  ZERO_ASSIGN(ids,tokenizer.encode(user));
  return std::vector<uint32_t>(ids.begin(),ids.end());
}

struct Turn {
  Result<ChatTurnStats> stats;
  std::vector<std::string> emitted;
};
Turn run(ChatSession<Model>& session, std::string_view user) {
  std::vector<std::string> emitted;
  auto stats=session.turn(user,[&](std::string_view text)->Status { emitted.emplace_back(text); return {}; });
  return {std::move(stats),std::move(emitted)};
}

void conversation(const Tokenizer& tokenizer) {
  Model model;
  ChatSessionOptions options;
  ChatSession<Model> session{tokenizer,model,options,plain,64};
  model.choose({kA,kB,kImEnd});
  const auto first=run(session,"a");
  const auto stats=test_value(first.stats);
  test_require(first.emitted==std::vector<std::string>({"a","b"}),"each token is emitted");
  test_require(stats.finish==ChatFinish::stop && stats.generated==2 && stats.prefill_tokens==1,"the first turn's counts");
  test_require(session.history==Tokens({kA,kA,kB}) && model.tokens==session.history,"the history ends before the end token");
  // The next input closes the answer and only the new tokens are processed.
  model.choose({kImEnd});
  test_require(test_value(run(session,"b").stats).prefill_tokens==3,"the end token, the newline and the message");
  test_require(session.history==Tokens({kA,kA,kB,kImEnd,kNewline,kB}) && model.tokens==session.history && !model.resets,
      "the second turn extends the first");
}

void split_character(const Tokenizer& tokenizer) {
  Model model;
  ChatSessionOptions options;
  ChatSession<Model> session{tokenizer,model,options,plain,64};
  model.choose({kByteC3,kByteBC,kImEnd});
  const auto turn=run(session,"a");
  test_require(bool(turn.stats) && turn.emitted==std::vector<std::string>({"\xc3\xbc"}),"a split character is emitted whole");
}

void constrained(const Tokenizer& tokenizer) {
  ChatSessionOptions options;
  options.constraint.program=std::make_shared<const ByteGrammar>();
  options.constraint.validate=[](std::string_view text)->Status {
    if (text!="ab") return failure("incomplete answer",ErrorCode::validation);
    return {};
  };
  Model model;
  ChatSession<Model> session{tokenizer,model,options,plain,64};
  model.choose({kA,kB,kImEnd});
  const auto first=run(session,"aba");
  test_require(first.stats && first.emitted==std::vector<std::string>{"ab"} && model.unselected==2 &&
      model.constrained_steps==3 && !model.active,"gate only the final prompt token and decode, then validate once");
  options.draft=true;
  model.choose({kA});
  model.drafted_step={kB,kImEnd};
  test_require(run(session,"a").stats && model.configurations==2 && model.constrained_steps==5 && !model.active,
      "reset grammar per turn and constrain speculative verification");
  options.max_tokens=1;
  const auto truncated=run(session,"b");
  test_require(!truncated.stats && truncated.emitted.empty() && !model.active,"no partial JSON on truncation");
  options.constraint.validate={};
  const auto unfinished=run(session,"b");
  test_require(!unfinished.stats && unfinished.emitted.empty(),"GBNF requires a grammar-approved end token");
  options.max_tokens=4;
  const auto complete=run(session,"b");
  test_require(complete.stats && complete.emitted==std::vector<std::string>{"ab"},"GBNF reply with a valid end");
  model.fail_grammar=true;
  test_require(!run(session,"b").stats && !model.active,"propagate grammar failure");
  Model filters;
  options.constraint={};
  options.max_tokens=1;
  options.filters=true;
  filters.choose({kA});
  ChatSession<Model> filtered{tokenizer,filters,options,plain,64};
  test_require(run(filtered,"ab").stats && filters.constrained_steps==1 && !filters.active,
      "filters without a grammar still enable constrained selection");
}

void limits(const Tokenizer& tokenizer) {
  Model model;
  ChatSessionOptions options;
  options.max_tokens=2;
  ChatSession<Model> cut{tokenizer,model,options,plain,64};
  model.choose({kA,kB,kA});
  test_require(test_value(run(cut,"a").stats).finish==ChatFinish::limit,"cut off at --predict");
  test_require(cut.history==Tokens({kA,kA,kB}) && model.position()==2,"the last token was not processed");
  model.choose({kImEnd});
  test_require(test_value(run(cut,"b").stats).prefill_tokens==4 && !model.resets,"the cut answer is processed with the next input");

  Model small;
  options.max_tokens=256;
  ChatSession<Model> full{tokenizer,small,options,plain,3};
  small.choose({kA,kB,kA});
  test_require(test_value(run(full,"a").stats).finish==ChatFinish::context,"cut off by the context");
  const auto held=small.tokens;
  const auto refused=run(full,"b");
  test_require(!refused.stats && refused.stats.error().code==ErrorCode::invalid_argument && small.tokens==held &&
      full.history==Tokens({kA,kA,kB}),"a message that does not fit changes nothing");
}

// A verified step can run past the answer's limit: the model is reused only if the extra tokens begin the next input.
void overshoot(const Tokenizer& tokenizer) {
  ChatSessionOptions options;
  options.draft=true;
  options.max_tokens=2;
  for (const bool matching:{true,false}) {
    Model model;
    ChatSession<Model> session{tokenizer,model,options,plain,64};
    model.choose({kA});
    model.drafted_step={kB,matching?kImEnd:kA,kNewline,kA};
    test_require(test_value(run(session,"a").stats).generated==2,"the limit holds");
    test_require(session.history==Tokens({kA,kA,kB}) && model.position()==5,"the model is past the history");
    model.choose({kImEnd});
    const auto stats=test_value(run(session,"b").stats);
    test_require(model.resets==(matching?0:1) && stats.prefill_tokens==(matching?1u:6u),
        "reused only when the drafted tokens begin the next input");
    test_require(model.tokens==session.history,"the model holds the history again");
  }
}

// A model that keeps checkpoints goes back to the last prompt instead of starting over.
struct Kept : Model {
  std::vector<Tokens> saved;
  Status checkpoint(bool) { saved.push_back(tokens); return {}; }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input, size_t) {
    for (auto one=saved.rbegin();one!=saved.rend();++one)
      if (one->size()<input.size() && std::ranges::equal(*one,input.first(one->size()))) {
        tokens=*one;
        return tokens.size();
      }
    return size_t(0);
  }
};

void disk_cache(const Tokenizer& tokenizer) {
  struct Disk : Kept {
    std::vector<size_t> lookups;
    Status save_state(const std::string&) { return {}; }
    Result<size_t> load_state(const std::string&,std::span<const uint32_t> input) {
      tokens={input.front()};
      return 1;
    }
    Result<size_t> restore_checkpoint(std::span<const uint32_t> input,size_t beyond) {
      lookups.push_back(beyond);
      return Kept::restore_checkpoint(input,beyond);
    }
  };
  for (const bool file:{false,true}) {
    Disk model;
    model.saved.push_back({kA,kB});
    ChatSessionOptions options;
    options.prompt_cache={file?"prefix":"",true,false,true};
    ChatSession<Disk> session{tokenizer,model,options,plain,64};
    model.choose({kImEnd});
    const auto turn=[&] { return test_value(session.turn("abba",[](std::string_view)->Status {return {};})); };
    test_require(turn().prefill_tokens==2 && model.lookups==std::vector<size_t>{file?1u:0u},
        "cold disk lookup starts beyond the prompt cache prefix");
    test_require(model.saved.back()==Tokens({kA,kB,kB}) && !model.resets,"keep a new disk checkpoint without drafting");
    test_require(turn().prefill_tokens==6 && model.lookups.size()==1,"a warm conversation uses its existing prefix");
  }
}

void overshoot_with_checkpoints(const Tokenizer& tokenizer) {
  ChatSessionOptions options;
  options.draft=true;
  options.max_tokens=2;
  Kept model;
  ChatSession<Kept> session{tokenizer,model,options,plain,64};
  model.choose({kA});
  model.drafted_step={kB,kA,kNewline,kA};  // past the end of the history with another token
  const auto take=[&](std::string_view user) {
    return session.turn(user,[](std::string_view)->Status { return {}; });
  };
  test_require(test_value(take("ab")).generated==2,"the limit holds");
  test_require(model.saved==std::vector<Tokens>({Tokens{kA}}),"the state before the prompt's last token is kept");
  model.choose({kImEnd});
  const auto stats=test_value(take("b"));
  test_require(!model.resets && stats.prefill_tokens==session.history.size()-1,"it goes on from the checkpoint");
  test_require(model.tokens==session.history,"the model holds the history again");

  Kept plain_model;
  options.draft=false;
  ChatSession<Kept> without{tokenizer,plain_model,options,plain,64};
  plain_model.choose({kImEnd});
  test_require(bool(without.turn("ab",[](std::string_view)->Status { return {}; })) && plain_model.saved.empty(),
      "without drafting the sequence only grows: nothing to keep");
}

void traced(const Tokenizer& tokenizer) {
  for (const bool decode:{false,true}) {
    Model model;
    ChatSessionOptions options;
    options.trace_prefill=!decode;
    options.trace_decode=decode;
    ChatSession<Model> session{tokenizer,model,options,plain,64};
    std::ostringstream report;
    session.trace_out=&report;
    model.choose({kA,kB,kImEnd});
    test_require(bool(run(session,"a").stats),"a traced turn");
    const auto text=report.str();
    test_require(text.starts_with(decode?"trace decode: 1 tokens":"trace prefill: 1 tokens"),"the phase and its tokens");
    test_require((text.find("step_kernel")!=std::string::npos)==decode && (text.find("chunk_kernel")!=std::string::npos)!=decode,
        "only the traced phase's dispatches");
    test_require(!model.profiling && model.costs.empty(),"profiling is left off and empty");
  }
}
}

namespace {
void graphs(const Tokenizer& tokenizer) {
  std::error_code error;
  const auto directory=std::filesystem::temp_directory_path(error)/"zero-chat-turn-graphs";
  std::filesystem::remove_all(directory,error);
  std::filesystem::create_directories(directory,error);
  Model model;
  ChatSessionOptions options;
  options.trace_decode=true;
  options.graph_dir=directory.string();
  ChatSession<Model> session{tokenizer,model,options,plain,64};
  std::ostringstream report;
  session.trace_out=&report;
  model.choose({kA,kB,kImEnd});
  test_require(bool(run(session,"a").stats),"a turn with graphs");
  std::ifstream file(directory/"decode.mmd");
  const std::string graph{std::istreambuf_iterator<char>(file),{}};
  test_require(graph.find("step_kernel")!=std::string::npos && graph.find("chunk_kernel")==std::string::npos,
      "the decode graph");
  test_require(!std::filesystem::exists(directory/"prefill.mmd",error),"a graph for an untraced phase");
  test_require(!DispatchTrace::current(),"the recorder outlived its phase");
  std::filesystem::remove_all(directory,error);
}
}

int main() {
  const auto file=test_value(vocabulary().open());
  const auto tokenizer=test_value(Tokenizer::create(file));
  conversation(tokenizer);
  constrained(tokenizer);
  split_character(tokenizer);
  limits(tokenizer);
  overshoot(tokenizer);
  overshoot_with_checkpoints(tokenizer);
  disk_cache(tokenizer);
  traced(tokenizer);
  graphs(tokenizer);
}
