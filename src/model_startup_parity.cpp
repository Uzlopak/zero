#include "gguf.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "tokenizer.hpp"
#include <algorithm>
#include <cmath>
#include <fstream>
#include <iostream>
#include <iterator>

namespace {
zero::Status run(int argc,char** argv) {
  using namespace zero;
  if (argc!=5) return failure("usage: model_startup_parity MODEL PROMPT OUTPUT_PREFIX 8|64");
  ZERO_ASSIGN(batch,parse_number<uint32_t>(argv[4],"prefill batch"));
  if (batch!=8 && batch!=64) return failure("prefill batch must be 8 or 64");
  std::ifstream input(argv[2]);
  if (!input) return failure("cannot read parity prompt",ErrorCode::io);
  const std::string text{std::istreambuf_iterator<char>(input),{}};
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  if (encoded.size()<64) return failure("parity fixture requires at least 64 prompt tokens");
  std::vector<uint32_t> tokens(encoded.begin(),encoded.begin()+64);
  ZERO_ASSIGN(runner,ModelRunner::create(file,67,ModelRunner::Speculation::disabled,8,
      ModelRunner::DraftRouting::top_two,uint32_t(tokenizer.size()),batch==64));
  ZERO_ASSIGN(logits,runner.prefill(tokens));
  std::ofstream output(std::string(argv[3])+".f32",std::ios::binary);
  std::ofstream ids(std::string(argv[3])+".ids");
  if (!output || !ids) return failure("cannot create parity outputs",ErrorCode::io);
  for (uint32_t step=0;step<3;++step) {
    if (logits.size()<tokenizer.size()) return failure("parity logits too short",ErrorCode::validation);
    const auto visible=logits.first(tokenizer.size());
    if (!std::ranges::all_of(visible,[](float x){return std::isfinite(x);}))
      return failure("parity logits contain nonfinite values",ErrorCode::validation);
    // Tokenizer creation bounds the vocabulary to INT32_MAX entries.
    if (!std::in_range<std::streamsize>(visible.size_bytes())) return failure("parity output exceeds the stream range",ErrorCode::io);
    output.write(reinterpret_cast<const char*>(visible.data()),static_cast<std::streamsize>(visible.size_bytes()));
    const auto token=uint32_t(std::max_element(visible.begin(),visible.end())-visible.begin());
    ids<<token<<'\n';
    if (step!=2) { ZERO_ASSIGN(next,runner.forward(token)); logits=next; }
  }
  if (!output || !ids) return failure("cannot write parity outputs",ErrorCode::io);
  std::cout<<"prefill_batch="<<batch<<" prompt_tokens=64 decode_steps=2 visible_logits="<<tokenizer.size()<<'\n';
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
}
