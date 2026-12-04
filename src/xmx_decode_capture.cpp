#include "file_read.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "tokenizer.hpp"
#include "xmx_decode_replay.hpp"
#include <algorithm>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
Status capture(int argc,char** argv) {
  if (argc!=6) return failure("usage: xmx_decode_capture MODEL PROMPT_FILE OUTPUT_PREFIX LOGICAL_LAYER STEPS");
  ZERO_ASSIGN(logical,parse_number<uint32_t>(argv[4],"LOGICAL_LAYER"));
  ZERO_ASSIGN(steps,parse_number<uint32_t>(argv[5],"STEPS"));
  if (!steps || steps>64) return failure("capture STEPS must be 1..64");
  std::ifstream source(argv[2]);
  ZERO_ASSIGN(text,read_text(source,argv[2]));
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,ModelConfig::create(file));
  if (logical>=config.state_slots()) return failure("capture layer exceeds logical model depth");
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  if (std::ranges::any_of(encoded,[](int32_t token){return token<0;}))
    return failure("capture prompt contains an invalid token",ErrorCode::validation);
  const std::vector<uint32_t> prompt(encoded.begin(),encoded.end());
  const uint64_t needed=prompt.size()+uint64_t(steps)+8;
  if (needed>std::min(config.context,config.window))
    return failure("capture exceeds one context window");
  const uint32_t vocab=uint32_t(tokenizer.size());
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(needed),ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,vocab,true,{},nullptr,
      INKLING_PREFILL_BATCH-1,64,false,logical));
  ZERO_CHECK(runner.prefill(prompt));
  uint64_t identity=0;
  for (uint32_t step=0;step<steps;++step) {
    const auto selected=runner.greedy_tokens(vocab);
    if (selected.empty() || selected.back()<0)
      return failure("capture has no greedy token",ErrorCode::validation);
    ZERO_CHECK(runner.forward(uint32_t(selected.back())));
    ZERO_ASSIGN(row,runner.captured_moe());
    if (!identity) {
      ZERO_ASSIGN(weights,xmx_decode_real_weights(file,row.physical_layer));
      identity=xmx_decode_weight_identity(weights);
    }
    row.weight_identity=identity;
    const std::string path=std::string(argv[3])+"-step"+std::to_string(step)+".bin";
    ZERO_CHECK(write_moe_capture(path,row));
    std::cout<<"capture="<<path<<" prompt_tokens="<<prompt.size()<<" context="<<row.context_begin
        <<" logical="<<logical<<" physical="<<row.physical_layer<<" token="<<row.token<<" experts=";
    for (const auto& route:row.routes) std::cout<<route.expert<<',';
    std::cout<<'\n';
  }
  if (!std::cout.flush()) return failure("writing capture report failed",ErrorCode::io);
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto status=zero::capture(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
