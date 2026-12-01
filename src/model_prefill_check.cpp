#include "gguf.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "tokenizer.hpp"
#include "dispatch_graph.hpp"
#include <algorithm>
#include <cmath>
#include <fstream>
#include <iostream>
#include <iterator>

namespace {
zero::Status run(int argc,char** argv) {
  using namespace zero;
  if (argc!=5 && argc!=6) return failure("usage: model_prefill_check MODEL PROMPT PREFIX legacy|packed [BATCH]");
  uint32_t batch=INKLING_DEFAULT_PREFILL_BATCH;
  if (argc==6) { ZERO_ASSIGN(value,parse_number<uint32_t>(argv[5],"prefill batch")); batch=value; }
  const std::string_view mode=argv[4];
  if (mode!="legacy" && mode!="packed") return failure("unknown prefill check mode");
  std::ifstream input(argv[2],std::ios::binary);
  if (!input) return failure("cannot read parity prompt",ErrorCode::io);
  std::string text{std::istreambuf_iterator<char>(input),{}};
  if (input.bad()) return failure("reading parity prompt failed",ErrorCode::io);
  while (!text.empty() && text.back()=='\n') text.pop_back();
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  if (encoded.empty() || encoded.size()>UINT32_MAX-3u) return failure("invalid parity prompt size");
  const std::vector<uint32_t> tokens(encoded.begin(),encoded.end());
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(tokens.size()+3u),ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,uint32_t(tokenizer.size()),mode=="packed",
      std::nullopt,nullptr,INKLING_PREFILL_BATCH-1,batch));
  runner.enable_profile();
  std::cerr<<"model_ready=1 prefill_begin=1 batch="<<batch<<'\n'<<std::flush;
  ZERO_ASSIGN(logits,runner.prefill(tokens));
  const auto profile=runner.profile();
  runner.enable_profile(false);
  std::cout<<"correctness_only=1 prompt_tokens="<<tokens.size()<<" active_batches=";
  for (const auto& submission:profile.submissions) {
    std::cout<<submission.active_tokens<<' ';
    if (mode!="packed") continue;
    for (const auto& d:submission.graph->dispatches) {
      if (d.shader=="inkling_moe_gate" || d.shader=="inkling_moe_down" || d.shader=="inkling_moe_fallback")
        return failure("packed prefill retained a standalone fallback",ErrorCode::validation);
      if (d.shader.starts_with("inkling_moe_prefill") && d.shader.ends_with("_pack") &&
          (d.subgroup!=8u || !d.registers || d.registers>64u || d.spills!=0u || d.fills!=0u))
        return failure("prefill projection violates SIMD8/GRF/spill limits",ErrorCode::validation);
    }
  }
  std::cout<<"gpu_pass_ms="<<profile.total_ms<<'\n'<<std::flush;
  std::ofstream output(std::string(argv[3])+".f32",std::ios::binary),ids(std::string(argv[3])+".ids");
  if (!output || !ids) return failure("cannot create parity outputs",ErrorCode::io);
  for (uint32_t step=0;step<3;++step) {
    if (logits.size()<tokenizer.size()) return failure("parity logits too short",ErrorCode::validation);
    const auto visible=logits.first(tokenizer.size());
    if (!std::ranges::all_of(visible,[](float x){return std::isfinite(x);}))
      return failure("parity logits contain nonfinite values",ErrorCode::validation);
    if (!std::in_range<std::streamsize>(visible.size_bytes())) return failure("parity output exceeds the stream range",ErrorCode::io);
    output.write(reinterpret_cast<const char*>(visible.data()),static_cast<std::streamsize>(visible.size_bytes()));
    const auto token=uint32_t(std::max_element(visible.begin(),visible.end())-visible.begin());
    ids<<token<<'\n';
    if (step!=2) { ZERO_ASSIGN(next,runner.forward(token)); logits=next; }
  }
  if (!output || !ids) return failure("cannot write parity outputs",ErrorCode::io);
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
}
