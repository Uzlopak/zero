// Opt-in real-model check for RAM-only checkpoint sharing.
#include "runner/ze.hpp"
#include <cstring>
#include <iostream>

using namespace zero;
namespace {
Status check(int argc,char** argv) {
  if (argc<4) return failure("usage: qwen4_ram_check MODEL PLE KERNELS [--stream] [--mtp]");
  Qwen4ZeOptions options;
  options.positions=512;
  options.paged_state=true;
  options.nvfp4_kv=true;
  options.checkpoints={2,512u<<20};
  options.checkpoint_metrics=std::make_shared<CheckpointMetrics>();
  for (int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--stream") {options.max_expert_cache=64;options.model_path=argv[1];}
    else if (flag=="--mtp") {options.draft=true;options.drafts=3;}
    else return failure("unknown option");
  }
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(a,Qwen4Ze::create(file,engram,argv[3],options));
  std::unique_ptr<Qwen4Ze> b;
  for (double temperature:{0.0,0.7}) {
    std::vector<uint32_t> input(321);
    for (size_t i=0;i<input.size();++i) input[i]=uint32_t(50+i*7%2000)+(temperature?1u:0u);
    const auto prefix=std::span(input).first(320);
    a->reset();
    ZERO_CHECK(a->prefill(prefix,1));
    ZERO_CHECK(a->checkpoint(true));
    ZERO_CHECK(a->set_sampling(temperature,0.9,42));
    ZERO_CHECK(a->forward(input.back()));
    // Cover a lazy checkpoint taken before attaching a sibling, then a live multi-slot capture.
    if (!b) {
      ZERO_ASSIGN(peer,a->new_sequence());
      b=std::move(peer);
    } else b->reset();
    ZERO_ASSIGN(n,b->restore_checkpoint(input));
    if (n!=prefix.size()) return failure("sibling did not restore 320 RAM tokens");
    if (a->checkpoint_bytes()>options.checkpoints.bytes || b->checkpoint_bytes()>options.checkpoints.bytes)
      return failure("slot exceeded its checkpoint budget");
    ZERO_CHECK(b->set_sampling(temperature,0.9,42));
    ZERO_CHECK(b->forward(input.back()));
    std::vector<uint32_t> tokens;
    std::vector<float> expected;
    expected.reserve(size_t(config.vocab)*9);
    for (unsigned i=0;i<8;++i) {
      ZERO_ASSIGN(x,a->selected());ZERO_ASSIGN(y,b->selected());
      if (x!=y) return failure("restoring a sibling changed a token");
      ZERO_ASSIGN(left,a->logits());ZERO_ASSIGN(right,b->logits());
      if (left.size()!=config.vocab || right.size()!=left.size() ||
          std::memcmp(left.data(),right.data(),left.size_bytes()))
        return failure("restoring a sibling changed logits");
      tokens.push_back(uint32_t(x));
      expected.insert(expected.end(),left.begin(),left.end());
      ZERO_CHECK(a->forward(uint32_t(x)));ZERO_CHECK(b->forward(uint32_t(y)));
    }
    ZERO_ASSIGN(left,a->logits());ZERO_ASSIGN(right,b->logits());
    if (left.size()!=config.vocab || right.size()!=left.size() ||
        std::memcmp(left.data(),right.data(),left.size_bytes())) return failure("continuation logits differ");
    expected.insert(expected.end(),left.begin(),left.end());
    a->reset();
    ZERO_ASSIGN(local,a->restore_checkpoint(input));
    if (local!=prefix.size()) return failure("original slot did not restore 320 RAM tokens");
    ZERO_CHECK(a->set_sampling(temperature,0.9,42));
    ZERO_CHECK(a->forward(input.back()));
    for (size_t i=0;i<=tokens.size();++i) {
      ZERO_ASSIGN(actual,a->logits());
      if (actual.size()!=config.vocab ||
          std::memcmp(actual.data(),expected.data()+i*config.vocab,actual.size_bytes()))
        return failure("same-slot restore changed logits");
      if (i==tokens.size()) break;
      ZERO_ASSIGN(token,a->selected());
      if (uint32_t(token)!=tokens[i]) return failure("same-slot restore changed a token");
      ZERO_CHECK(a->forward(tokens[i]));
    }
    std::cout<<"temperature "<<temperature<<": cold, same-slot and cross-slot 8 tokens and 9 logit vectors bit-identical\n";
  }
  const auto& metrics=*options.checkpoint_metrics;
  if (metrics.shared.count!=2 || !metrics.shared.bytes || !metrics.shared.nanoseconds ||
      metrics.local.count!=2 || metrics.disk.count || metrics.pending.count)
    return failure("wrong checkpoint restore source or cost");
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=check(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
  return 0;
}
