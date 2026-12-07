// Runs the Qwen4 CPU reference over token ids and prints the likeliest next
// tokens. With --logits FILE (raw FP32, e.g. from llama-debug --save-logits) it
// also compares the last position.
#include "qwen4_reference.hpp"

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
  std::vector<uint32_t> tokens;
  for (int i=3;i<argc;++i) {
    const std::string_view text=argv[i];
    if (text=="--logits" && i+1<argc) { expected=argv[++i]; continue; }
    uint32_t token=0;
    const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),token);
    if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a token id: "+std::string(text));
    tokens.push_back(token);
  }
  if (argc<4 || tokens.empty()) return failure("usage: qwen4_check MODEL ENGRAM TOKEN... [--logits FILE]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  ZERO_ASSIGN(model,Qwen4Reference::create(file,engram));
  std::span<const float> logits;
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
