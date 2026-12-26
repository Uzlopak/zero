// Opt-in real-model oracle. Reproduce the scalar prefix, power-of-two chunks and scalar DFlash 2 tail.
#include "runner/ze.hpp"
#include <algorithm>
#include <bit>
#include <cerrno>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sys/wait.h>
#include <unistd.h>

namespace {
using namespace zero;
[[nodiscard]] Status original(Qwen4Ze& gpu,std::span<const uint32_t> input,size_t tail,size_t following) {
  const auto exact=input.last(std::min(input.size(),tail>following?tail-following:0));
  input=input.first(input.size()-exact.size());
  while (input.size()%8) {
    ZERO_CHECK(gpu.forward(input.front()));
    input=input.subspan(1);
  }
  for (uint32_t width:Qwen4ZePrefill::widths) while (input.size()>=width) {
    ZERO_CHECK(gpu.prefill(input.first(width),tail));
    input=input.subspan(width);
  }
  for (const uint32_t token:exact) ZERO_CHECK(gpu.forward(token));
  return {};
}
struct Snapshot {
  char path[64]="/tmp/zero-prefill-XXXXXX";
  bool created=false;
  ~Snapshot() { if (created) std::remove(path); }
};
[[nodiscard]] Result<std::vector<uint32_t>> inspect(Qwen4Ze& gpu,std::span<const uint32_t> input,
                                                   bool reference,Snapshot& state,size_t tail,bool nvfp4,size_t start,
                                                   bool scalar) {
  gpu.reset();
  ZERO_CHECK(gpu.set_sampling(0,1,42));
  // End on a complete QSA pool. The cache file also stores unused bytes of a partial pool.
  for (size_t i=0;i<(4-input.size()%4)%4;++i) ZERO_CHECK(gpu.forward(103));
  const bool adjacent=input.size()>=adjacent_width;
  if (start) ZERO_CHECK(gpu.prefill_only(input.first(start),1));
  input=input.subspan(start);
  if (!adjacent) {
    if (reference && (tail || nvfp4)) {
      for (const uint32_t token:input.first(8)) ZERO_CHECK(gpu.forward(token));
    } else ZERO_CHECK(gpu.prefill(input.first(8)));
    input=input.subspan(8);
  }
  const bool select=adjacent || input.size()==11 || input.size()==14 || (tail && input.size()==40) ||
                    input.size()==520 || input.size()==1023;
  // Exercise a full exact tail without selection, both within dense attention and across the QSA switch.
  const bool complete_tail=tail && (input.size()==72 || input.size()==264);
  const size_t following=select || complete_tail?0:1;
  if (start) while (!input.empty()) {
    // As the server feeds the rest of a prompt, against single pieces.
    const auto count=reference?std::min(input.size(),Qwen4Ze::prefill_piece):gpu.prompt_piece(input.size());
    if (count==input.size()) ZERO_CHECK(gpu.prefill(input));
    else ZERO_CHECK(gpu.prefill_only(input.first(count),input.size()-count));
    input=input.subspan(count);
  }
  else if (reference && scalar) { for (const uint32_t token:input) ZERO_CHECK(gpu.forward(token)); }
  else if (reference) ZERO_CHECK(original(gpu,input,tail,following));
  else if (select) ZERO_CHECK(gpu.prefill(input));
  else {
    ZERO_CHECK(gpu.prefill_only(input,following));
    if (gpu.selected() || gpu.logits()) return failure("prefix exposed stale selection");
  }
  if (adjacent && !reference && !gpu.has_adjacent_prefill())
    return failure("adjacent graph unavailable, check model shape and memory reserve");
  const int fd=mkstemp(state.path);
  if (fd<0) return failure("cannot create temporary state file");
  state.created=true;
  if (close(fd)!=0) return failure("cannot close temporary state file");
  ZERO_CHECK(gpu.save_state(state.path));
  ZERO_CHECK(gpu.set_sampling(0.7,0.95,42));
  std::vector<uint32_t> bits;
  uint32_t token=456;
  for (unsigned i=select?0:1;i<=3;++i) {
    if (i) ZERO_CHECK(gpu.forward(token));
    ZERO_ASSIGN(logits,gpu.logits());
    for (float value:logits) bits.push_back(std::bit_cast<uint32_t>(value));
    ZERO_ASSIGN(next,gpu.selected());
    token=uint32_t(next);
    bits.push_back(token);
  }
  return bits;
}
[[nodiscard]] Status check_mode(char** argv,const char* drafter,bool nvfp4,bool exact_tail,bool adjacent=false,bool served=false) {
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  std::vector<uint32_t> tokens(adjacent?8200:1040);
  for (size_t i=0;i<tokens.size();++i) tokens[i]=uint32_t(100+i*31%10000);
  Qwen4ZeOptions options;
  options.positions=adjacent?8448:1100; options.nvfp4_kv=nvfp4; options.checkpoints.count=0;
  if (drafter) {
    options.dflash2=drafter;
    if (exact_tail) options.dflash2_exact_tail=32;
    options.qsa=64;  // Exercise the attention switch inside short exact runs.
  }
  const size_t tail=options.dflash2.empty()?0:options.dflash2_exact_tail;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  // With an NVFP4 cache a prompt gives the bits of generation, so there the plain mode compares it with one token at a time.
  // With FP32 the two differ, and a prompt is compared with the same prompt in other pieces.
  const bool scalar=nvfp4 && !drafter && !adjacent;
  // Change the input when revisiting a cached width, including after eviction.
  size_t offset=0;
  constexpr int plain[]{1,8,9,10,11,12,13,14,15,24,40,120,523,530,516,523,530,520,536,1023,523,29,530,632};
  constexpr int draft[]{1,8,11,14,31,32,39,40,43,62,70,72,264,520,632};
  // The first two cross into sparse attention within the second chunk. Later pairs are sparse throughout.
  // From 2664 on: tails that join once they are past the switch (2664, 2456), wholly sparse ones, a recorded width (5840) and one too
  // short to join (3112).
  constexpr int paired[]{2053,2055,2048,2304,4096,5131,8192,2664,5845,3176,2456,5840,3112};
  // Starts: a pair that turns sparse in its first chunk, one in its second, and one after a long read.
  constexpr int resumed[]{3080,3013,5128};
  constexpr size_t starts[]{1032,13,3077};
  const auto lengths=served?std::span<const int>(resumed):adjacent?std::span<const int>(paired):drafter?std::span<const int>(draft):std::span<const int>(plain);
  for (int count:lengths) {
    const auto input=std::span(tokens).subspan(offset%8,size_t(count)+(adjacent?0:8));
    const size_t start=served?starts[offset]:0;
    ++offset;
    Snapshot a,b;
    // Run the candidate first so a missing tap write cannot reuse the reference's rows.
    ZERO_ASSIGN(after,inspect(*gpu,input,false,b,tail,nvfp4,start,scalar));
    ZERO_ASSIGN(before,inspect(*gpu,input,true,a,tail,nvfp4,start,scalar));
    std::ifstream left(a.path,std::ios::binary),right(b.path,std::ios::binary);
    if (!left || !right) return failure("cannot open saved states");
    char x[8192],y[8192];
    do {
      left.read(x,sizeof x); right.read(y,sizeof y);
      if (left.gcount()!=right.gcount() || !std::equal(x,x+left.gcount(),y)) {
        std::cerr << "state mismatch for " << count << " logits equal " << (before==after) << '\n';
        return failure("prompt state changed");
      }
    } while (left && right);
    if (!left.eof() || !right.eof() || before!=after) return failure("state read or continuation mismatch");
    std::cout << (nvfp4?"nvfp4 ":"f32 ") << "tail " << tail << " count " << count << " identical"
              << (scalar?" to one token at a time":"") << std::endl;
  }
  return {};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=4 && argc!=5) return failure("usage: prefill_exact_check MODEL ENGRAM KERNEL_DIR [DFLASH2_DIR|--adjacent|--served]");
  const bool served=argc==5 && std::string_view(argv[4])=="--served";
  const bool adjacent=served || (argc==5 && std::string_view(argv[4])=="--adjacent");
  // Release the driver's allocation pool before loading the next full model.
  for (bool nvfp4:{false,true}) for (bool exact_tail:{false,true}) {
    if (exact_tail && (argc!=5 || adjacent)) continue;
    const auto child=fork();
    if (child<0) return failure("cannot start prefill check");
    if (child==0) return check_mode(argv,argc==5 && !adjacent?argv[4]:nullptr,nvfp4,exact_tail,adjacent,served);
    int status=0;
    while (waitpid(child,&status,0)<0)
      if (errno!=EINTR) return failure("cannot wait for prefill check");
    if (!WIFEXITED(status) || WEXITSTATUS(status)) return failure("prefill check failed");
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) { std::cerr << status.error().message << '\n';return 1; }
}
