#include "file_read.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_speculative.hpp"
#include "q8_head_weights.hpp"
#include "tokenizer.hpp"
#include "mtp_model.hpp"
#include <algorithm>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=6) return failure("usage: mtp_head_capture MODEL MTP PROMPT_FILE NEW_PREFIX ROUNDS");
  ZERO_ASSIGN(rounds,parse_number<uint32_t>(argv[5],"ROUNDS"));
  if (!rounds || rounds>8) return failure("capture ROUNDS must be 1..8");
  std::ifstream source(argv[3]);ZERO_ASSIGN(text,read_text(source,argv[3]));
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  const uint64_t needed=encoded.size()+uint64_t(rounds+1)*INKLING_PREFILL_BATCH;
  if (needed>UINT32_MAX || tokenizer.size()!=head.visible) return failure("capture position/vocabulary range");
  ZERO_ASSIGN(speculator,MtpModel::open(argv[2]));
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(needed),ModelRunner::Speculation::mtp,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,head.visible,false,{},&speculator));
  const std::vector<uint32_t> prompt(encoded.begin(),encoded.end());
  ZERO_CHECK(runner.prefill(prompt));
  const auto first=runner.greedy_tokens(head.visible);
  if (first.empty() || first.back()<0) return failure("capture prefill selected no token",ErrorCode::validation);
  uint32_t token=uint32_t(first.back());
  for (uint32_t round=0;round<rounds && !chat.is_stop(int32_t(token));++round) {
    const uint32_t past=runner.position();
    ZERO_ASSIGN(drafted,runner.mtp_draft(token));
    const std::vector<uint32_t> proposals(drafted.begin(),drafted.end());
    for (uint32_t step=1;step<=proposals.size();++step) {
      ZERO_ASSIGN(capture,runner.captured_mtp_head(step));
      if (capture.input.size()!=head.k || capture.logits.size()!=head.n)
        return failure("MTP capture/checkpoint geometry mismatch",ErrorCode::validation);
      capture.weight_identity=head.identity;
      const auto top=std::max_element(capture.logits.begin(),capture.logits.begin()+head.visible);
      if (uint32_t(top-capture.logits.begin())!=proposals[step-1])
        return failure("MTP capture disagrees with proposed token",ErrorCode::validation);
      const std::string path=std::string(argv[4])+"-round"+std::to_string(round)+"-step"+std::to_string(step)+".bin";
      ZERO_CHECK(write_head_capture(path,capture));
      std::cout<<"capture="<<path<<" prompt_tokens="<<prompt.size()<<" context="<<past
          <<" round="<<round<<" step="<<step<<" previous="<<capture.token<<" draft="<<proposals[step-1]<<'\n';
    }
    ZERO_ASSIGN(selected,verify_selected(runner,token,proposals,head.visible));
    ZERO_CHECK(runner.rewind(past+uint32_t(selected.size())));
    token=uint32_t(selected.back());
  }
  if (!std::cout.flush()) return failure("writing MTP capture log failed",ErrorCode::io);
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
}
