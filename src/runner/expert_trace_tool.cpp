// Records which experts every planner pass picks, and replays eviction rules over such traces.
//   qwen4_expert_trace record MODEL ENGRAM KERNEL_DIR OUT SLOTS WORKLOAD
//   qwen4_expert_trace replay TRACE...
// WORKLOAD has lines `new|more DECODE_TOKENS FILE [WORDS]`: a user message that starts a conversation or
// continues it, how many tokens of the answer to decode, and WORDS to put before the file's text. A relative
// FILE is beside the workload. SLOTS 0 keeps every expert resident; with slots the trace also notes what the
// engine read, to hold the replay against.
#include "runner/expert_trace.hpp"
#include "runner/ze.hpp"
#include "text/tokenizer.hpp"
#include <charconv>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <sstream>

using namespace zero;
namespace {
struct Turn { bool more=false; uint32_t budget=0; std::string text; };

[[nodiscard]] Result<std::vector<Turn>> read_workload(const std::filesystem::path& path) {
  std::ifstream in(path);
  if (!in) return failure("cannot read "+path.string(),ErrorCode::io);
  std::vector<Turn> turns;
  for (std::string line;std::getline(in,line);) {
    if (line.empty() || line.front()=='#') continue;
    std::istringstream words(line);
    std::string mode,file,note;
    uint32_t budget=0;
    if (!(words>>mode>>budget>>file) || (mode!="new" && mode!="more") || (mode=="more" && turns.empty()))
      return failure("bad workload line: "+line);
    std::getline(words>>std::ws,note);
    const auto source=path.parent_path()/file;
    std::ifstream body(source);
    if (!body) return failure("cannot read "+source.string(),ErrorCode::io);
    if (!note.empty()) note+="\n\n";
    note.append(std::istreambuf_iterator<char>(body),{});
    turns.push_back({mode=="more",budget,std::move(note)});
  }
  if (turns.empty()) return failure("empty workload");
  return turns;
}

[[nodiscard]] Status record(char** argv) {
  const std::string_view count(argv[4]);
  uint32_t slots=0;
  const auto parsed=std::from_chars(count.data(),count.data()+count.size(),slots);
  if (parsed.ec!=std::errc{} || parsed.ptr!=count.data()+count.size()) return failure("SLOTS is not a number");
  ZERO_ASSIGN(turns,read_workload(argv[5]));
  ZERO_ASSIGN(file,GgufFile::open(argv[0]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[1],config));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  const auto start=tokenizer.special_id("<|im_start|>"),end=tokenizer.special_id("<|im_end|>");
  if (!start || !end) return failure("missing chat tokens");
  Qwen4ZeOptions options;
  options.positions=16384;
  options.nvfp4_kv=true;
  options.expert_activity=true;
  options.max_expert_cache=slots;
  // Trimming would make the engine's reads depend on time and on free memory.
  options.eviction_idle_seconds=0;
  options.expert_cache_memory_reserve_mib=0;
  options.model_path=argv[0];
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[2],options));
  ExpertTrace trace{config.layers,config.experts,slots,0,0,{}};
  gpu->observe_experts([&trace](bool decode,uint32_t rows,std::span<const uint32_t> counts) {
    trace.calls.push_back({decode,rows,{counts.begin(),counts.end()}});
  });
  const auto read=[&] { return gpu->expert_reads().experts; };
  std::vector<uint32_t> ids;
  const auto text=[&](std::string_view piece)->Status {
    ZERO_ASSIGN(encoded,tokenizer.encode(piece));
    for (auto id:encoded) ids.push_back(uint32_t(id));
    return {};
  };
  for (const auto& turn:turns) {
    ids.clear();
    if (turn.more) { ids.push_back(uint32_t(*end)); ZERO_CHECK(text("\n")); }
    else gpu->reset();
    ids.push_back(uint32_t(*start));
    ZERO_CHECK(text("user\n"+turn.text));
    ids.push_back(uint32_t(*end));
    ZERO_CHECK(text("\n"));
    ids.push_back(uint32_t(*start));
    ZERO_CHECK(text("assistant\n"));
    const auto before=read();
    for (size_t at=0;at<ids.size();) {
      const auto piece=gpu->prompt_piece(ids.size()-at);
      ZERO_CHECK(gpu->prefill(std::span(ids).subspan(at,piece)));
      at+=piece;
    }
    const auto prompted=read();
    uint32_t made=0;
    for (;made<turn.budget;++made) {
      ZERO_ASSIGN(token,gpu->selected());
      if (token==*end) break;
      ZERO_CHECK(gpu->forward(uint32_t(token)));
    }
    trace.prompt_reads+=prompted-before;
    trace.decode_reads+=read()-prompted;
    std::cout<<ids.size()<<" prompt, "<<made<<" decoded"<<std::endl;
  }
  ZERO_CHECK(write_expert_trace(argv[3],trace));
  std::cout<<trace.calls.size()<<" passes; read at "<<slots<<" slots: prompt "<<trace.prompt_reads
           <<", decode "<<trace.decode_reads<<'\n';
  return {};
}

[[nodiscard]] Status replay(const char* path) {
  ZERO_ASSIGN(trace,read_expert_trace(path));
  uint64_t decoded=0,prompted=0;
  for (const auto& call:trace.calls) (call.decode?decoded:prompted)+=call.rows;
  if (!decoded) return failure("the trace decodes nothing");
  std::cout<<path<<": "<<trace.calls.size()<<" passes, "<<prompted<<" prompt and "<<decoded<<" decoded rows\n";
  std::cout<<std::fixed<<std::setprecision(2);
  if (trace.slots) {
    // The rule the engine runs: expert_plan's, or from default_expert_pool_min_slots on expert_pool_plan's.
    const bool pooled=trace.slots>=default_expert_pool_min_slots;
    ZERO_ASSIGN(same,replay_experts(trace,trace.slots,
                                    {.half_life=16,.pools=pooled?2u:0u,.keep_shares=pooled}));
    const auto off=[](uint64_t replayed,uint64_t engine) {
      return engine?100*(double(replayed)-double(engine))/double(engine):0.0;
    };
    std::cout<<"engine at "<<trace.slots<<" slots read "<<trace.prompt_reads<<" prompt and "<<trace.decode_reads
             <<" decode; the same rule replayed "<<same.prompt<<" ("<<off(same.prompt,trace.prompt_reads)<<"%) and "
             <<same.decode<<" ("<<off(same.decode,trace.decode_reads)<<"%)\n";
  }
  const std::pair<const char*,ExpertPolicy> policies[]={
      {"LRU",{}},{"half-life 8",{.half_life=8}},{"half-life 16",{.half_life=16}},{"half-life 32",{.half_life=32}},
      {"half-life 64",{.half_life=64}},{"16, prompts weigh 1",{.half_life=16,.whole_prompts=true}},{"LRU, one pool",{.pools=1}},{"LRU, two pools",{.pools=2}},
      {"half-life 16, one pool",{.half_life=16,.pools=1}},{"half-life 16, two pools",{.half_life=16,.pools=2}},
      {"LRU, one, shares",{.pools=1,.keep_shares=true}},
      {"16, one pool, shares",{.half_life=16,.pools=1,.keep_shares=true}},
      {"16, two pools, shares",{.half_life=16,.pools=2,.keep_shares=true}}};
  std::cout<<"slots  rule                      decode reads/token  decode reads  prompt reads\n";
  for (const uint32_t slots:{32u,64u,128u,192u}) for (const auto& [name,policy]:policies) {
    ZERO_ASSIGN(reads,replay_experts(trace,slots,policy));
    std::cout<<std::setw(5)<<slots<<"  "<<std::left<<std::setw(24)<<name<<std::right<<std::setw(20)
             <<double(reads.decode)/double(decoded)<<std::setw(14)<<reads.decode<<std::setw(14)<<reads.prompt<<'\n';
  }
  return {};
}

[[nodiscard]] Status run(int argc,char** argv) {
  if (argc==8 && std::string_view(argv[1])=="record") return record(argv+2);
  if (argc>=3 && std::string_view(argv[1])=="replay") {
    for (int i=2;i<argc;++i) ZERO_CHECK(replay(argv[i]));
    return {};
  }
  return failure("usage: qwen4_expert_trace record MODEL ENGRAM KERNEL_DIR OUT SLOTS WORKLOAD | replay TRACE...");
}
}

int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
}
