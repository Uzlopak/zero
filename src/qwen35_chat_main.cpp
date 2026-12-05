// Greedy single-turn generation with the Qwen3.5 ChatML layout (thinking off).
#include "qwen35_gpu.hpp"
#include "qwen35_prompt.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <chrono>
#include <iostream>

namespace {
using namespace zero;

// Bytes of a trailing, still incomplete UTF-8 sequence.
size_t incomplete(std::string_view s) {
  for (size_t back=1;back<=std::min<size_t>(3,s.size());++back) {
    const auto byte=static_cast<unsigned char>(s[s.size()-back]);
    if ((byte&0xc0)==0x80) continue;
    const size_t width=byte>=0xf0?4:byte>=0xe0?3:byte>=0xc0?2:1;
    return width>back?back:0;
  }
  return 0;
}

Status run(int argc, char** argv) {
  Qwen35Options options;
  for (;argc>1 && std::string_view(argv[1]).starts_with("--");++argv,--argc) {
    const std::string_view flag=argv[1];
    if (flag=="--int8") options.int8=true;
    else if (flag=="--draft") options.draft=3;
    else return failure("unknown option: "+std::string(flag));
  }
  if (argc<3 || argc>4) return failure("usage: qwen35_chat [--int8] [--draft] MODEL PROMPT [MAX_TOKENS]");
  uint32_t limit=128;
  if (argc==4) { ZERO_ASSIGN(parsed,parse_number<uint32_t>(argv[3],"token limit")); limit=parsed; }
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(ids,qwen35_prompt(tokenizer,argv[2]));
  if (limit>UINT32_MAX-ids.size()) return failure("token limit too large");
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,uint32_t(ids.size())+limit,options));
  const auto stop=tokenizer.special_id("<|im_end|>");
  std::span<const float> logits;
  const auto started=std::chrono::steady_clock::now();
  { ZERO_ASSIGN(out,model->prefill(ids)); logits=out; }
  const auto prompted=std::chrono::steady_clock::now();
  std::vector<int32_t> answer;
  size_t printed=0;
  const auto argmax=[](std::span<const float> v) { return uint32_t(std::ranges::max_element(v)-v.begin()); };
  std::vector<uint32_t> next{argmax(logits)};
  for (bool ended=false;!ended && answer.size()<limit;) {
    for (const uint32_t token:next) {
      if (int32_t(token)==stop || int32_t(token)==tokenizer.eos_id()) { ended=true; break; }
      answer.push_back(int32_t(token));
      ZERO_ASSIGN(decoded,tokenizer.decode(answer));
      const size_t complete=decoded.size()-incomplete(decoded);
      if (complete>printed) { std::cout<<std::string_view(decoded).substr(printed,complete-printed)<<std::flush; printed=complete; }
      if (answer.size()==limit) break;
    }
    if (ended || answer.size()==limit) break;
    if (options.draft) {
      ZERO_ASSIGN(tokens,model->speculate(next.back()));
      next=std::move(tokens);
    } else {
      ZERO_ASSIGN(out,model->forward(next.back()));
      next={argmax(out)};
    }
  }
  const auto done=std::chrono::steady_clock::now();
  const auto seconds=[](auto d){ return std::chrono::duration<double>(d).count(); };
  std::cout<<'\n';
  std::cerr<<"prompt "<<ids.size()<<" tokens "<<seconds(prompted-started)<<" s; generated "<<answer.size()
      <<" tokens, "<<(answer.size()>1?double(answer.size()-1)/seconds(done-prompted):0.0)<<" tok/s";
  if (options.draft) std::cerr<<"; accepted "<<model->accepted()<<"/"<<model->drafted()<<" drafts";
  std::cerr<<'\n';
  if (!std::cout) return failure("cannot write output",ErrorCode::io);
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr<<"qwen35_chat: "<<status.error().message<<'\n'; return 1; }
  return 0;
}
