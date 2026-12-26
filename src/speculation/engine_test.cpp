// The whole engine on a synthetic Qwen4 (engine_fixture.hpp): every way of speculating gives the tokens one-token
// decoding gives, with drafts accepted and rejected on the way.
#include "speculation/engine_fixture.hpp"
#include "runner/ze.hpp"

#include <filesystem>
#include <iostream>
#include <memory>

using namespace zero;
namespace {
struct Sampling { double temperature; PenaltyParams penalties{}; };
constexpr size_t kTokens=48;
const std::vector<uint32_t> kPrompt{40,41,42,43,44,45,46,47,48,49,50,51};

void start(Qwen4Ze& gpu, const Sampling& s, std::span<const uint32_t> prompt) {
  gpu.reset();
  test_ok(gpu.set_sampling(s.temperature,0.95,7,s.penalties));
  test_ok(gpu.prefill_only(prompt.first(prompt.size()-1),1));
  test_ok(gpu.forward(prompt.back()));
}

std::vector<uint32_t> plain(Qwen4Ze& gpu, const Sampling& s, std::span<const uint32_t> prompt=kPrompt) {
  start(gpu,s,prompt);
  std::vector<uint32_t> out{uint32_t(test_value(gpu.selected()))};
  while (out.size()<kTokens) {
    test_ok(gpu.forward(out.back()));
    out.push_back(uint32_t(test_value(gpu.selected())));
  }
  return out;
}

std::vector<uint32_t> speculated(Qwen4Ze& gpu, const Sampling& s) {
  start(gpu,s,kPrompt);
  std::vector<uint32_t> out{uint32_t(test_value(gpu.selected()))};
  while (out.size()<kTokens) {
    const auto known=test_value(gpu.speculate(out.back()));
    test_require(!known.empty(),"a speculative step returned nothing");
    out.insert(out.end(),known.begin(),known.end());
  }
  out.resize(kTokens);
  return out;
}

void same(std::span<const uint32_t> got, std::span<const uint32_t> want, const std::string& what) {
  for (size_t i=0;i<want.size();++i)
    test_require(got[i]==want[i],what+": token "+std::to_string(i)+" is "+std::to_string(got[i])+", not "+
        std::to_string(want[i]));
}

// Plain greedy first: the block's guesses are mostly right there. The penalty (which the block does not apply)
// and the high temperature make the trunk disagree with some.
const Sampling kSamplings[]{{0.0},{0.0,{.repeat_penalty=100.f}},{0.8,{.repeat_penalty=1.3f}},{40.0}};

void single(Qwen4Ze& gpu, const std::string& name) {
  const uint32_t first_offered=gpu.drafted(), first_accepted=gpu.accepted();
  for (const auto& s:kSamplings) {
    const auto want=plain(gpu,s);
    const uint32_t offered=gpu.drafted(), accepted=gpu.accepted();
    const auto got=speculated(gpu,s);
    const auto what=name+" at temperature "+std::to_string(s.temperature)+(s.penalties.enabled()?", penalized":"");
    same(got,want,what);
    test_require(gpu.drafted()>offered,what+": nothing was drafted");
    if (&s==kSamplings) test_require(gpu.accepted()>accepted,what+": no draft was accepted");
    std::cout<<what<<": "<<gpu.accepted()-accepted<<" of "<<gpu.drafted()-offered<<" drafts accepted\n";
  }
  test_require(gpu.accepted()-first_accepted<gpu.drafted()-first_offered,name+": no draft was rejected");
}

// Two sibling sequences in one verify trunk.
void joint(Qwen4Ze& gpu) {
  auto peer=test_value(gpu.new_sequence());
  const std::vector<uint32_t> other{60,61,62,63,64,65,66};
  Qwen4Ze* sequences[]{&gpu,peer.get()};
  const std::span<const uint32_t> prompts[]{kPrompt,other};
  for (const auto& s:kSamplings) {
    std::vector<uint32_t> want[2], out[2];
    for (int i=0;i<2;++i) want[i]=plain(*sequences[i],s,prompts[i]);
    for (int i=0;i<2;++i) {
      start(*sequences[i],s,prompts[i]);
      out[i]={uint32_t(test_value(sequences[i]->selected()))};
    }
    const uint32_t accepted=gpu.accepted()+peer->accepted();
    while (out[0].size()<kTokens || out[1].size()<kTokens) {
      const Qwen4Ze::BatchStep steps[]{{&gpu,out[0].back(),3},{peer.get(),out[1].back(),3}};
      const auto known=test_value(Qwen4Ze::speculate_batch(steps));
      for (int i=0;i<2;++i) out[i].insert(out[i].end(),known.tokens[i].begin(),known.tokens[i].end());
    }
    for (int i=0;i<2;++i)
      same(out[i],want[i],"batched sequence "+std::to_string(i)+" at temperature "+std::to_string(s.temperature));
    if (&s==kSamplings) test_require(gpu.accepted()+peer->accepted()>accepted,"batched: no draft was accepted");
  }
}

// However many tokens are asked for, a repeat gives at most what the widest verify trunk takes.
void long_repeat(Qwen4Ze& gpu) {
  std::vector<uint32_t> prompt;
  for (uint32_t i=0;i<30;++i) prompt.push_back(100+i);
  prompt.insert(prompt.end(),{100,101});
  start(gpu,{0.0},prompt);
  // The pending 102 ends a repeat of the start, which 27 more tokens followed.
  uint32_t matched=0;
  const auto found=test_value(gpu.ngram_draft(102,100,matched));
  test_require(matched==3 && found.size()==Qwen4ZeVerify::max_width && found.front()==103 && found.back()==110,
      "a long repeat drafted "+std::to_string(found.size())+" tokens, matched "+std::to_string(matched));
}

// A drafter whose block holds fewer tokens than asked for would be read past its end.
void short_drafter(const GgufFile& file, const Qwen4Engram& engram, const std::string& kernels) {
  const auto directory=std::filesystem::temp_directory_path()/("zero-drafter-"+std::to_string(getpid()));
  std::filesystem::create_directories(directory);
  std::ofstream(directory/"config.json")<<R"({"hidden_size":2048,"num_hidden_layers":1,"num_attention_heads":8,
      "num_key_value_heads":8,"head_dim":128,"intermediate_size":4096,"vocab_size":2048,"sliding_window":64,
      "block_size":4,"dflash_config":{"mask_token_id":2,"target_layer_ids":[1]}})";
  Qwen4ZeOptions options;
  options.positions=256; options.dflash2=directory.string(); options.drafts=7;
  const auto made=Qwen4Ze::create(file,engram,kernels,options);
  std::filesystem::remove_all(directory);
  test_require(!made,"a drafter with a block of 4 was taken for 7 drafts");
  test_require(made.error().message.contains("drafts at most 3"),"short drafter: "+made.error().message);
}
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: qwen4_ze_speculation_test KERNEL_DIR");
  const std::string kernels=argv[1];
  const auto model_path=engine_model(), engram_path=engine_engram();
  auto file=test_value(GgufFile::open(model_path));
  const auto config=test_value(Qwen4Config::create(file));
  auto engram=test_value(Qwen4Engram::open(engram_path,config));
  std::remove(model_path.c_str());
  std::remove(engram_path.c_str());
  short_drafter(file,engram,kernels);
  Qwen4ZeOptions options;
  options.model_path=model_path;
  options.positions=256; options.draft=true; options.drafts=3; options.adaptive=false;
  {
    auto gpu=test_value(Qwen4Ze::create(file,engram,kernels,options));
    single(*gpu,"MTP");
    joint(*gpu);
  }
  options.ngram=2;
  auto gpu=test_value(Qwen4Ze::create(file,engram,kernels,options));
  single(*gpu,"MTP and n-gram");
  long_repeat(*gpu);
  return 0;
}
