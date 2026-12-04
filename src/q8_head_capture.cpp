#include "file_read.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "q8_head_weights.hpp"
#include "tokenizer.hpp"
#include <algorithm>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Status run(int argc,char** argv) {
  if (argc!=5) return failure("usage: q8_head_capture MODEL PROMPT_FILE OUTPUT_PREFIX STEPS");
  ZERO_ASSIGN(steps,parse_number<uint32_t>(argv[4],"STEPS"));
  if (!steps || steps>64) return failure("capture STEPS must be 1..64");
  std::ifstream source(argv[2]);
  ZERO_ASSIGN(text,read_text(source,argv[2]));
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  if (std::ranges::any_of(encoded,[](int32_t token){return token<0;}))
    return failure("head capture prompt has invalid token IDs");
  const std::vector<uint32_t> prompt(encoded.begin(),encoded.end());
  const uint64_t needed=prompt.size()+uint64_t(steps)+8;
  if (needed>std::min(config.context,config.window) || tokenizer.size()!=head.visible)
    return failure("head capture exceeds context or has a different visible vocabulary");
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(needed),ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,head.visible,true,{},nullptr,
      INKLING_PREFILL_BATCH-1,64,false,{},true));
  ZERO_CHECK(runner.prefill(prompt));
  for (uint32_t step=0;step<steps;++step) {
    const auto selected=runner.greedy_tokens(head.visible);
    if (selected.empty() || selected.back()<0) return failure("head capture has no pending token");
    ZERO_CHECK(runner.forward(uint32_t(selected.back())));
    ZERO_ASSIGN(row,runner.captured_head());
    row.weight_identity=head.identity;
    const std::string path=std::string(argv[3])+"-step"+std::to_string(step)+".bin";
    ZERO_CHECK(write_head_capture(path,row));
    std::cout<<"capture="<<path<<" prompt_tokens="<<prompt.size()<<" context="<<row.context_begin
        <<" token="<<row.token<<" k="<<head.k<<" n="<<head.n<<" visible="<<head.visible<<'\n';
  }
  if (!std::cout.flush()) return failure("writing head capture report failed",ErrorCode::io);
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto status=zero::run(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
