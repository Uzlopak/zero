// Runs the Qwen4 CPU reference over token ids and prints the likeliest next
// tokens. With --logits FILE (raw FP32, e.g. from llama-debug --save-logits) it
// also compares the last position. With --qsa K sparse attention keeps K positions' worth of blocks instead of
// the model's indexer_top_k (llama.cpp: --override-kv qwen4exp.attention.indexer.top_k=int:K), so a short prompt
// selects. With --draft N it generates N tokens greedily and counts how often the
// MTP block guessed the next one.
#include "qwen4/reference/qwen4_reference.hpp"

#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstring>
#include <fstream>
#include <iostream>
#include <numeric>
#include <string_view>

namespace {
std::vector<uint32_t> best(std::span<const float> logits, size_t count) {
  std::vector<uint32_t> order(logits.size());
  std::iota(order.begin(),order.end(),0u);
  std::ranges::partial_sort(order,order.begin()+ptrdiff_t(count),
      [&](uint32_t a, uint32_t b) { return logits[a]>logits[b]; });
  order.resize(count);
  return order;
}
zero::Status run(int argc, char** argv) {
  using namespace zero;
  std::string expected;
  uint32_t drafts=0, budget=0;
  std::vector<uint32_t> tokens;
  for (int i=3;i<argc;++i) {
    const std::string_view text=argv[i];
    if (text=="--logits" && i+1<argc) { expected=argv[++i]; continue; }
    if (text=="--draft" && i+1<argc) {
      const std::string_view count=argv[++i];
      const auto [end,error]=std::from_chars(count.data(),count.data()+count.size(),drafts);
      if (error!=std::errc{} || end!=count.data()+count.size()) return failure("not a draft count: "+std::string(count));
      continue;
    }
    if (text=="--qsa" && i+1<argc) {
      const std::string_view count=argv[++i];
      const auto [end,error]=std::from_chars(count.data(),count.data()+count.size(),budget);
      if (error!=std::errc{} || end!=count.data()+count.size()) return failure("not a QSA budget: "+std::string(count));
      continue;
    }
    uint32_t token=0;
    const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),token);
    if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a token id: "+std::string(text));
    tokens.push_back(token);
  }
  if (argc<4 || tokens.empty()) return failure("usage: qwen4_check MODEL ENGRAM TOKEN... [--logits FILE] [--qsa K] [--draft N]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(model,Qwen4Reference::create(file,engram));
  if (budget) ZERO_CHECK(model.limit_qsa(budget));
  std::span<const float> logits;
  if (drafts) {
    // Greedy generation after the prompt with the MTP block alongside: draft position i pairs token i with
    // the trunk's residual after position i - 1, and its guess for token i + 1 is accepted when it equals
    // the trunk's own argmax. The block runs over the prompt too, to fill its cache.
    std::vector<float> previous;
    uint32_t token=tokens[0], accepted=0, checked=0;
    for (size_t i=0;i<tokens.size()+drafts;++i) {
      if (i<tokens.size()) token=tokens[i];
      uint32_t guess=0;
      if (i) {
        ZERO_ASSIGN(guessed,model.draft(token,previous));
        guess=best(guessed,1)[0];
      }
      ZERO_ASSIGN(out,model.forward(token,i+1>=tokens.size()));
      const auto residual=model.residual(model.config().layers-1);
      previous.assign(residual.begin(),residual.end());
      if (i+1<tokens.size()) continue;
      const uint32_t next=best(out,1)[0];
      if (i) { ++checked; accepted+=guess==next; }
      std::cout<<"position "<<i<<": next "<<next<<", draft "<<guess<<(i && guess==next?" accepted":"")<<'\n';
      token=next;
    }
    std::cout<<"accepted "<<accepted<<" of "<<checked<<'\n';
    return {};
  }
  for (size_t i=0;i<tokens.size();++i) {
    ZERO_ASSIGN(out,model.forward(tokens[i],i+1==tokens.size()));
    logits=out;
    std::cerr<<"position "<<i<<" done\n";
  }
  for (uint32_t id:best(logits,5)) std::cout<<id<<' '<<logits[id]<<'\n';
  if (expected.empty()) return {};
  std::vector<float> other(logits.size());
  std::ifstream input(expected,std::ios::binary);
  if (!input.read(reinterpret_cast<char*>(other.data()),std::streamsize(other.size()*sizeof(float))))
    return failure("cannot read a full row of logits from "+expected);
  double largest=0, square=0;
  for (size_t i=0;i<other.size();++i) {
    const double d=std::abs(double(logits[i])-other[i]);
    largest=std::max(largest,d);
    square+=d*d;
  }
  std::cout<<"difference: max "<<largest<<", rms "<<std::sqrt(square/double(other.size()))<<'\n';
  for (uint32_t id:best(other,5)) std::cout<<"expected "<<id<<' '<<other[id]<<'\n';
  return {};
}
}

int main(int argc, char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<"qwen4_check: "<<status.error().message<<'\n';
  return status?0:1;
}
