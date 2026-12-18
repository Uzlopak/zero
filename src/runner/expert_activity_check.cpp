// Opt-in real-model oracle. Compare every logit bit and selected token, including
// the continuation after a speculative pass and a mixed two-sequence pass.
#include "runner/ze.hpp"
#include <bit>
#include <iostream>
#include <numeric>

namespace {
using namespace zero;
using Bits=std::vector<uint32_t>;

Status append(Qwen4Ze& gpu,Bits& output) {
  ZERO_ASSIGN(logits,gpu.logits());
  for (float value:logits) output.push_back(std::bit_cast<uint32_t>(value));
  ZERO_ASSIGN(token,gpu.selected());
  output.push_back(uint32_t(token));
  return {};
}

Status totals(const ExpertActivity::Snapshot& snapshot,uint64_t prompt,uint64_t decode) {
  if (snapshot.prefill.rows!=prompt || snapshot.decode.rows!=decode)
    return failure("target row count differs",ErrorCode::validation);
  for (const auto* phase:{&snapshot.prefill,&snapshot.decode}) {
    for (size_t layer=0;layer<snapshot.layers;++layer) {
      const auto counts=std::span(phase->counts).subspan(layer*snapshot.experts,snapshot.experts);
      if (std::accumulate(counts.begin(),counts.end(),uint64_t{0})!=phase->rows*snapshot.used)
        return failure("layer routing total differs",ErrorCode::validation);
    }
  }
  return {};
}

Result<Bits> run(const GgufFile& file,const Qwen4Engram& engram,const std::string& directory,bool draft,bool enabled) {
  Qwen4ZeOptions options;
  options.positions=640;
  options.expert_activity=enabled;
  options.draft=draft;
  options.drafts=3;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,directory,options));
  const auto activity=gpu->expert_activity();
  if (bool(activity)!=enabled) return failure("expert activity option ignored");
  std::vector<uint32_t> input(523);
  for (size_t i=0;i<input.size();++i) input[i]=uint32_t(100+i*31%10000);
  Bits output;
  uint64_t prompt=0,decode=0;
  for (uint32_t rows:{1u,13u,24u,512u,523u}) {
    gpu->reset();
    ZERO_CHECK(gpu->set_sampling(rows%2?0.7:0.0,0.9,42));
    ZERO_CHECK(gpu->prefill(std::span(input).first(rows)));
    prompt+=rows;
    ZERO_CHECK(append(*gpu,output));
    if (draft) {
      const auto before=gpu->drafted();
      ZERO_ASSIGN(known,gpu->speculate(output.back()));
      decode+=1+gpu->drafted()-before;
      output.insert(output.end(),known.begin(),known.end());
    }
    ZERO_CHECK(gpu->forward(output.back()));
    ++decode;
    ZERO_CHECK(append(*gpu,output));
    if (activity) ZERO_CHECK(totals(activity->snapshot(),prompt,decode));
  }
  ZERO_ASSIGN(peer,gpu->new_sequence());
  ZERO_CHECK(peer->prefill(std::span(input).first(16)));
  const Qwen4Ze::BatchStep steps[]{{gpu.get(),output.back(),0,false},{peer.get(),123,0,true}};
  ZERO_ASSIGN(batch,Qwen4Ze::speculate_batch(steps));
  const auto& known=batch.tokens;
  if (known.size()!=2 || known[0].size()!=1 || known[1].size()!=1) return failure("missing joint result");
  for (size_t i=0;i<known.size();++i) {
    auto& seq=i?*peer:*gpu;
    output.push_back(known[i].front());
    ZERO_CHECK(seq.forward(output.back()));
    ZERO_CHECK(append(seq,output));
  }
  if (activity) ZERO_CHECK(totals(activity->snapshot(),prompt+17,decode+3));
  return output;
}

Status check(int argc,char** argv) {
  if (argc!=4) return failure("usage: qwen4_expert_activity_check MODEL ENGRAM KERNEL_DIR");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  for (bool draft:{false,true}) {
    ZERO_ASSIGN(off,run(file,engram,argv[3],draft,false));
    ZERO_ASSIGN(on,run(file,engram,argv[3],draft,true));
    if (off!=on) return failure("expert capture changed logits or token IDs",ErrorCode::validation);
    std::cout<<(draft?"MTP":"Plain")<<" logits and tokens bit-identical ("<<on.size()<<" words)"<<std::endl;
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=check(argc,argv);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
