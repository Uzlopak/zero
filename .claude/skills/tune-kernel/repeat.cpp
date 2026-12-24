// Build: compile with the flags of the target qwen4_ze_prefill_exact_check (build/CMakeFiles/<target>.dir/flags.make) and link with its
// link.txt, this object in place of its own.
// repeat MODEL ENGRAM KERNEL_DIR ROUNDS TOKENS OUT: the same prompt again and again; logits compared with the first round's. States of the
// first round and of any other result are kept in OUT.
#include "runner/ze.hpp"
#include <bit>
#include <cstdio>
#include <cstdlib>
#include <string>
#include <map>
using namespace zero;
static Status run(char** argv) {
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_ASSIGN(engram,Qwen4Engram::open(argv[2],config));
  const int rounds=std::atoi(argv[4]); const uint32_t n=std::atoi(argv[5]);
  std::vector<uint32_t> tokens(n);
  for (uint32_t i=0;i<n;++i) tokens[i]=uint32_t(100+i*31%10000);
  Qwen4ZeOptions options; options.positions=n+64; options.nvfp4_kv=true; options.checkpoints.count=0;
  ZERO_ASSIGN(gpu,Qwen4Ze::create(file,engram,argv[3],options));
  std::map<uint64_t,int> seen; uint64_t first=0;
  for (int r=0;r<rounds;++r) {
    gpu->reset(); ZERO_CHECK(gpu->set_sampling(0,1,42));
    ZERO_CHECK(gpu->prefill(tokens));
    ZERO_ASSIGN(logits,gpu->logits());
    uint64_t h=1469598103934665603ull; for (float v:logits) h=(h^std::bit_cast<uint32_t>(v))*1099511628211ull;
    if (!r) first=h;
    if (!seen[h]++) { if (r) std::printf("round %d differs: %016lx\n",r,h); ZERO_CHECK(gpu->save_state(std::string(argv[6])+(r?"/bad"+std::to_string(r):"/first")+".state")); }
    std::fflush(stdout);
  }
  std::printf("%d rounds of %u tokens:",rounds,n); for (auto& [h,k]:seen) std::printf(" %016lx x%d%s",h,k,h==first?" (first)":""); std::printf("\n");
  return {};
}
int main(int argc,char** argv) { if (argc!=7) return 2; const auto s=run(argv); if (!s) { std::fprintf(stderr,"%s\n",s.error().message.c_str()); return 1; } }
