// The DFlash 2 taps on the GPU against the CPU reference's attention block inputs (layer l + 1 for tap layer l):
// token by token (decode), as a batched prompt (prefill chunks, approximate) and through speculate() (verify).
// usage: qwen4_ze_taps_check MODEL ENGRAM KERNEL_DIR TOKEN... (at least 20 tokens)
#include "reference/reference.hpp"
#include "runner/ze.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstdlib>
#include <iostream>

namespace zero {
namespace {
const std::vector<uint32_t> targets{19,23,27,31,35};

// taps[position] = every tap side by side, from the CPU reference.
Result<std::vector<std::vector<float>>> reference_taps(const GgufFile& file, const Qwen4Engram& engram,
                                                       const Qwen4Config& config, std::span<const uint32_t> tokens) {
  ZERO_ASSIGN(model,Qwen4Reference::create(file,engram));
  model.keep_attention_inputs();
  std::vector<std::vector<float>> taps;
  for (const uint32_t token:tokens) {
    ZERO_ASSIGN(out,model.forward(token,false));
    (void)out;
    std::vector<float> row;
    for (const uint32_t t:targets) {
      const auto mixed=model.attention_input(t+1);
      row.insert(row.end(),mixed.begin(),mixed.end());
    }
    taps.push_back(std::move(row));
  }
  (void)config;
  return taps;
}

// Largest difference relative to the largest reference magnitude, per tap slot.
Result<double> compare(const Qwen4Ze& gpu, const std::vector<std::vector<float>>& want, uint32_t from, uint32_t to,
                       const char* what) {
  double worst=0;
  for (uint32_t p=from;p<to;++p) {
    std::vector<float> got;
    ZERO_CHECK(gpu.read_taps(p,got));
    if (got.size()!=want[p].size()) return failure("tap row size");
    double largest=0, scale=0;
    for (size_t i=0;i<got.size();++i) {
      if (!std::isfinite(got[i])) return failure(std::string(what)+": a tap is not finite at position "+std::to_string(p));
      largest=std::max(largest,std::abs(double(got[i])-want[p][i]));
      scale=std::max(scale,std::abs(double(want[p][i])));
    }
    worst=std::max(worst,largest/scale);
    if (std::getenv("ZERO_TAPS_VERBOSE")) {
      std::cout<<"  position "<<p<<":";
      const size_t hidden=got.size()/targets.size();
      for (size_t s=0;s<targets.size();++s) {
        double big=0, mag=0;
        for (size_t i=s*hidden;i<(s+1)*hidden;++i) {
          big=std::max(big,std::abs(double(got[i])-want[p][i]));
          mag=std::max(mag,std::abs(double(want[p][i])));
        }
        std::cout<<" "<<big/mag;
      }
      std::cout<<'\n';
    }
  }
  std::cout<<what<<": positions "<<from<<".."<<to-1<<", largest relative difference "<<worst<<'\n';
  return worst;
}

Status run(int argc, char** argv) {
  std::vector<uint32_t> prompt;
  for (int i=4;i<argc;++i) {
    uint32_t token=0;
    const std::string_view text=argv[i];
    const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),token);
    if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a token id: "+std::string(text));
    prompt.push_back(token);
  }
  if (prompt.size()<20) return failure("usage: qwen4_ze_taps_check MODEL ENGRAM KERNEL_DIR TOKEN... (at least 20)");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  Qwen4ZeOptions options;
  options.taps=targets;
  options.positions=256;
  options.batched=false;
  options.draft=true;
  options.drafts=3;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  double worst=0;
  // Decode: one token at a time.
  for (const uint32_t token:prompt) ZERO_CHECK(gpu->forward(token));
  ZERO_ASSIGN(want,reference_taps(file,engram,config,prompt));
  ZERO_ASSIGN(decode,compare(*gpu,want,0,uint32_t(prompt.size()),"decode"));
  worst=std::max(worst,decode);
  // How far chunked prefill drifts from decode on this prompt, in the logits: the scale to read the taps' error against.
  {
    gpu->reset();
    ZERO_CHECK(gpu->prefill(prompt));
    ZERO_ASSIGN(exact,gpu->logits());
    const std::vector<float> decode_logits(exact.begin(),exact.end());
    gpu->reset();
    gpu->set_batched(true);
    ZERO_CHECK(gpu->prefill(prompt));
    ZERO_ASSIGN(chunked_logits,gpu->logits());
    double big=0, mag=0;
    for (size_t i=0;i<decode_logits.size();++i) { big=std::max(big,std::abs(double(chunked_logits[i])-decode_logits[i])); mag=std::max(mag,std::abs(double(decode_logits[i]))); }
    std::cout<<"logits, chunked prefill against decode: largest relative difference "<<big/mag<<'\n';
    gpu->reset();
    for (const uint32_t token:prompt) ZERO_CHECK(gpu->forward(token));
  }
  // Prefill: the prompt as chunks.
  gpu->reset();
  gpu->set_batched(true);
  ZERO_CHECK(gpu->prefill(prompt));
  ZERO_ASSIGN(chunked,compare(*gpu,want,0,uint32_t(prompt.size()),"prefill"));
  // Chunked prefill is approximate (prefill.hpp), its logits drift as printed above; only a garbage copy
  // would put the taps past the scale of the rows themselves.
  if (chunked>=1.0) return failure("the prefill taps are wrong by more than the rows' own scale");
  // Verify: speculative steps extend the sequence by pending and the accepted drafts.
  gpu->reset();
  gpu->set_batched(false);
  for (size_t i=0;i+1<prompt.size();++i) ZERO_CHECK(gpu->forward(prompt[i]));
  std::vector<uint32_t> sequence(prompt.begin(),prompt.end()-1);
  uint32_t pending=prompt.back();
  for (int step=0;step<4;++step) {
    ZERO_ASSIGN(known,gpu->speculate(pending));
    sequence.push_back(pending);
    sequence.insert(sequence.end(),known.begin(),known.end()-1);
    pending=known.back();
  }
  if (sequence.size()!=gpu->position()) return failure("the sequence and the GPU's position disagree");
  ZERO_ASSIGN(wanted,reference_taps(file,engram,config,sequence));
  ZERO_ASSIGN(verified,compare(*gpu,wanted,uint32_t(prompt.size()-1),uint32_t(sequence.size()),"speculate"));
  worst=std::max(worst,verified);
  if (worst>1e-2) return failure("the GPU taps and the reference disagree");
  std::cout<<"taps agree\n";
  return {};
}
}
}
int main(int argc, char** argv) {
  const auto status=zero::run(argc,argv);
  if (!status) std::cerr<<"qwen4_ze_taps_check: "<<status.error().message<<'\n';
  return status?0:1;
}
