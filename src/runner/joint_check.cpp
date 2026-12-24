// Opt-in real-model oracle: independent scalar decoding versus a shared verifier pass.
#include "runner/ze.hpp"
#include "serve/grammar.hpp"
#include <cstring>
#include <iostream>

using namespace zero;
namespace {
struct Answer { std::vector<uint32_t> tokens;std::vector<float> logits; };
struct Constraint {const Tokenizer* tokenizer=nullptr;const ByteGrammar* program=nullptr;PenaltyParams penalties{};};
Status begin(Qwen4Ze& gpu,std::span<const uint32_t> prompt,double temp,uint64_t seed,Constraint constraint) {
  gpu.constraint_selection(false);
  gpu.reset();ZERO_CHECK(gpu.set_sampling(temp,0.9,seed,constraint.penalties));
  ZERO_CHECK(gpu.prefill(prompt.first(prompt.size()-1),1));
  ZERO_CHECK(gpu.set_grammar(constraint.program,constraint.tokenizer));gpu.constraint_selection(true);
  ZERO_CHECK(gpu.set_sampling(temp,0.9,seed,constraint.penalties));return gpu.forward(prompt.back());
}
Result<Answer> scalar(Qwen4Ze& gpu,std::span<const uint32_t> prompt,double temp,uint64_t seed,Constraint constraint) {
  ZERO_CHECK(begin(gpu,prompt,temp,seed,constraint));ZERO_ASSIGN(first,gpu.selected());
  Answer out;out.tokens.push_back(uint32_t(first));
  while(out.tokens.size()<24) {ZERO_CHECK(gpu.forward(out.tokens.back()));ZERO_ASSIGN(t,gpu.selected());out.tokens.push_back(uint32_t(t));}
  ZERO_CHECK(gpu.forward(out.tokens.back()));ZERO_ASSIGN(logits,gpu.logits());out.logits.assign(logits.begin(),logits.end());return out;
}
Status check(int argc,char** argv) {
  if(argc<4)return failure("usage: qwen4_joint_check MODEL PLE KERNELS [--nvfp4] [--short] [--stream] [--grammar] [--penalties] [--profile-joint] [--mtp|--dflash2 DIR]");
  Qwen4ZeOptions options;options.positions=4096;bool constrained=false,profile_joint=false,penalize=false;
  for(int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if(flag=="--nvfp4")options.nvfp4_kv=true;
    else if(flag=="--short") {options.positions=128;options.qsa=64;}
    else if(flag=="--stream") {options.max_expert_cache=8;options.model_path=argv[1];}
    else if(flag=="--penalties")penalize=true;
    else if(flag=="--grammar")constrained=true;
    else if(flag=="--profile-joint")profile_joint=true;
    else if(flag=="--mtp") {options.draft=true;options.drafts=3;}
    else if(flag=="--dflash2"&&i+1<argc) {options.dflash2=argv[++i];options.drafts=7;}
    else return failure("unknown option");
  }
  // Two sequences can each propose at most three drafts in the eight-row test.
  if (options.positions==128 && !options.dflash2.empty()) options.drafts=3;
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(config,Qwen4Config::create(file));
  std::optional<Tokenizer> tokenizer;std::optional<ByteGrammar> grammar,peer_grammar;
  if(constrained) {
    ZERO_ASSIGN(t,Tokenizer::create(file));tokenizer.emplace(std::move(t));
    ZERO_ASSIGN(g,serve::compile_grammar(R"({"type":"object","properties":{"reply":{"type":"string","maxLength":64}},"required":["reply"],"additionalProperties":false})"));grammar.emplace(std::move(g));
    ZERO_ASSIGN(p,serve::compile_grammar(R"({"type":"object","properties":{"answer":{"enum":["yes","no"]}},"required":["answer"],"additionalProperties":false})"));peer_grammar.emplace(std::move(p));
  }
  Constraint ca{tokenizer?&*tokenizer:nullptr,grammar?&*grammar:nullptr},cb{tokenizer?&*tokenizer:nullptr,peer_grammar?&*peer_grammar:nullptr};
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));ZERO_ASSIGN(a,Qwen4Ze::create(file,engram,argv[3],options));
  ZERO_ASSIGN(b,a->new_sequence());
  if (options.max_expert_cache && a->expert_load_metrics()!=b->expert_load_metrics())
    return failure("sibling sequences must share one expert cache");
  const Qwen4Ze::BatchStep null[]{ {nullptr,0,0} },duplicate[]{ {a.get(),0,0},{a.get(),0,0} },invalid[]{ {a.get(),config.vocab,0} };
  if(Qwen4Ze::speculate_batch({})||Qwen4Ze::speculate_batch(null)||Qwen4Ze::speculate_batch(duplicate)||Qwen4Ze::speculate_batch(invalid)||a->position()||b->position())
    return failure("invalid joint input mutated a sequence");
  a->enable_profile(true);const Qwen4Ze::BatchStep profiled[]{ {a.get(),0,0},{b.get(),0,0} };
  if(Qwen4Ze::speculate_batch(profiled))return failure("mixed profiling flags must fail before execution");
  a->enable_profile(false);
  const bool packed=options.nvfp4_kv;
  if (packed) {
    b->set_batched(false);
    ZERO_ASSIGN(separate,Qwen4Ze::speculate_batch(profiled));
    if (separate.shared || separate.tokens.size()!=2) return failure("mixed layouts reported a shared pass");
    b->set_batched(true);
  }
  // Keep the first sequence on sparse attention and the second on dense
  // attention in the short check. The long check crosses the default cutoff.
  std::vector<uint32_t> pa(options.qsa?72:2050),pb(options.qsa?33:1201);
  for(size_t i=0;i<pa.size();++i)pa[i]=uint32_t(50+i*7%2000);
  for(size_t i=0;i<pb.size();++i)pb[i]=uint32_t(70+i*11%2000);
  for(auto temperatures:{std::pair{0.0,0.0},std::pair{0.7,0.7},std::pair{0.0,0.7}}) {
    a->enable_profile(false);b->enable_profile(false);
    const auto [temp,peer_temp]=temperatures;
    if (penalize) {
      // Reuse cached joint graphs with a neutral peer and then two different windows.
      ca.penalties={1.2f,temp==0?64:-1,0.2f,0.1f};
      cb.penalties=peer_temp==0?PenaltyParams{}:PenaltyParams{0.95f,8,0.1f,-0.2f};
    }
    ZERO_ASSIGN(want_a,scalar(*a,pa,temp,42,ca));ZERO_ASSIGN(want_b,scalar(*a,pb,peer_temp,43,cb));
    ZERO_CHECK(begin(*a,pa,temp,42,ca));ZERO_CHECK(begin(*b,pb,peer_temp,43,cb));
    a->clear_profile();
    a->enable_profile(profile_joint);b->enable_profile(profile_joint);
    ZERO_ASSIGN(first_a,a->selected());ZERO_ASSIGN(first_b,b->selected());
    std::vector<uint32_t> got_a{uint32_t(first_a)},got_b{uint32_t(first_b)};
    uint32_t round=0;
    while(got_a.size()<24||got_b.size()<24) {
      std::vector<Qwen4Ze::BatchStep> steps;
      const auto add=[&](Qwen4Ze* gpu,const std::vector<uint32_t>& out,uint32_t cap) {
        if(out.size()<24)steps.push_back({gpu,out.back(),std::min(cap,uint32_t(23-out.size()))});
      };
      // Exercise joint widths 2, 3 and 4, including a peer with no draft.
      // Every third round still runs the sequences separately.
      constexpr uint32_t first_caps[]{0,1,3,1,3,1,2},second_caps[]{0,0,3,1,2,0,3};
      add(a.get(),got_a,round<std::size(first_caps)?first_caps[round]:3u);
      add(b.get(),got_b,round<std::size(second_caps)?second_caps[round]:3u);
      std::vector<std::vector<uint32_t>> known;
      if(++round%3==0)for(const auto& step:steps) {
        ZERO_ASSIGN(one,Qwen4Ze::speculate_batch({&step,1}));
        if (one.shared || one.tokens.size()!=1) return failure("invalid single step result");
        known.push_back(std::move(one.tokens.front()));
      } else {
        ZERO_ASSIGN(together,Qwen4Ze::speculate_batch(steps));
        if (together.tokens.size()!=steps.size() || together.shared!=(steps.size()>1))
          return failure("incorrect shared target accounting");
        known=std::move(together.tokens);
      }
      size_t i=0;
      if(got_a.size()<24)got_a.insert(got_a.end(),known[i].begin(),known[i].end()),++i;
      if(got_b.size()<24)got_b.insert(got_b.end(),known[i].begin(),known[i].end());
    }
    if (profile_joint && options.draft && !a->profile().contains("draft screen pair"))
      return failure("missing paired MTP screening in joint profile",ErrorCode::validation);
    if (profile_joint && !a->profile().contains(packed?"joint q8_xmx_verify":"joint dense_q5k_gdn_verify"))
      return failure("missing shared target projection in joint profile",ErrorCode::validation);
    if(got_a!=want_a.tokens||got_b!=want_b.tokens)return failure("joint token sequence differs",ErrorCode::validation);
    for(auto pair:{std::pair{a.get(),&want_a},std::pair{b.get(),&want_b}}) {
      ZERO_CHECK(pair.first->forward(pair.second->tokens.back()));ZERO_ASSIGN(logits,pair.first->logits());
      if(logits.size()!=pair.second->logits.size()||std::memcmp(logits.data(),pair.second->logits.data(),logits.size()*4))
        return failure("joint continuation logits differ",ErrorCode::validation);
    }
    std::cout<<"temperatures "<<temp<<"/"<<peer_temp<<": joint tokens and continuation logits bit-identical"<<std::endl;
  }
  return {};
}
}
int main(int argc,char** argv) {const auto status=check(argc,argv);if(!status){std::cerr<<status.error().message<<'\n';return 1;}return 0;}
