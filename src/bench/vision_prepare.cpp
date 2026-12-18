// Isolate Projector::prepare, which runs before the CLI prompt timer starts.
#include "cli/qwen4_prompt.hpp"
#include "format/gguf.hpp"
#include "model/config.hpp"
#include "model/vision_fixtures.hpp"
#include <chrono>
#include <iostream>

namespace {
using namespace zero;
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=6) return failure("usage: vision_prepare_bench MODEL MMPROJ RED BLUE NEWSPAPER");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(projector,Projector::open(argv[2],argv[1],file,config,tokenizer,1024));
  ZERO_ASSIGN(red,vision_fixture(argv[3]));
  ZERO_ASSIGN(blue,vision_fixture(argv[4]));
  ZERO_ASSIGN(paper,vision_fixture(argv[5]));
  ZERO_ASSIGN(fresh,tagged_jpeg(paper,255));
  const std::vector<ImageBytes> colors{red,blue,red};
  const std::string question="Name the colors of the three pictures in order. Use only three words.";
  std::cout<<"scenario,sample,prompt_tokens,microseconds\n";
  auto measure=[&](std::string_view name,const std::vector<ImageBytes>& images,bool encode,int repeats)->Status {
    ZERO_ASSIGN(ids,qwen4_prompt(tokenizer,question,true,images.size()));
    const std::vector<int32_t> input(ids.begin(),ids.end());
    using Clock=std::chrono::steady_clock;
    for (int i=0;i<repeats;++i) {
      const auto start=Clock::now();
      ZERO_ASSIGN(plan,projector->prepare(input,images,encode));
      const std::chrono::duration<double,std::micro> elapsed=Clock::now()-start;
      if (plan.embeddings.empty()==encode) return failure("unexpected projector output");
      if (!name.empty()) std::cout<<name<<','<<i<<','<<plan.tokens.size()<<','<<elapsed.count()<<'\n';
    }
    return {};
  };
  ZERO_CHECK(measure("",{paper},true,1));
  ZERO_CHECK(measure("new_jpeg",{fresh},true,1));
  ZERO_CHECK(measure("warm_jpeg",{paper},true,50));
  ZERO_CHECK(measure("count_uncached_aba",colors,false,50));
  ZERO_CHECK(measure("new_aba",colors,true,1));
  ZERO_CHECK(measure("warm_aba",colors,true,50));
  ZERO_CHECK(measure("count_warm_aba",colors,false,50));
  // Establish A then B as the two most recent entries in both implementations.
  ZERO_CHECK(measure("",{red,blue},true,1));
  for (uint8_t i=0;i<15;++i) {
    ZERO_ASSIGN(extra,tagged_jpeg(paper,i));
    ZERO_CHECK(measure("",{extra},true,1));
  }
  return measure("eviction_aba",colors,true,1);
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n';return 1; }
  return 0;
}
